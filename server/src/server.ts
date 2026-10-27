import express, { Request, Response, NextFunction } from 'express';
import http from 'http';
import { WebSocketServer, WebSocket } from 'ws';
import cors from 'cors';
import fs from 'fs';
import path from 'path';

const app = express();
const server = http.createServer(app);
const wss = new WebSocketServer({ server, path: '/ws' });

const PORT = process.env.PORT || 3001;
const BAND_AUTH_TOKEN = process.env.BAND_AUTH_TOKEN || 'moondyne2026';
const DATA_DIR = path.join(process.cwd(), 'data');
const DATA_FILE = path.join(DATA_DIR, 'sync_store.json');

app.use(cors());
app.use(express.json({ limit: '10mb' }));

// In-memory delta sync store with disk persistence
interface Tombstone {
  id: string;
  table: string;
  deletedAt: string;
}

interface SyncStore {
  tasks: Map<string, any>;
  gigs: Map<string, any>;
  songs: Map<string, any>;
  finances: Map<string, any>;
  setlists: Map<string, any>;
  members: Map<string, any>;
  tombstones: Map<string, Tombstone>;
}

const store: SyncStore = {
  tasks: new Map(),
  gigs: new Map(),
  songs: new Map(),
  finances: new Map(),
  setlists: new Map(),
  members: new Map(),
  tombstones: new Map(),
};

function saveStore() {
  try {
    if (!fs.existsSync(DATA_DIR)) {
      fs.mkdirSync(DATA_DIR, { recursive: true });
    }
    const payload = {
      tasks: Array.from(store.tasks.entries()),
      gigs: Array.from(store.gigs.entries()),
      songs: Array.from(store.songs.entries()),
      finances: Array.from(store.finances.entries()),
      setlists: Array.from(store.setlists.entries()),
      members: Array.from(store.members.entries()),
      tombstones: Array.from(store.tombstones.entries()),
    };
    fs.writeFileSync(DATA_FILE, JSON.stringify(payload, null, 2), 'utf-8');
  } catch (err) {
    console.error('[Moondyne Sync Server] Error saving store:', err);
  }
}

function loadStore() {
  try {
    if (fs.existsSync(DATA_FILE)) {
      const raw = fs.readFileSync(DATA_FILE, 'utf-8');
      const parsed = JSON.parse(raw);
      if (parsed.tasks) store.tasks = new Map(parsed.tasks);
      if (parsed.gigs) store.gigs = new Map(parsed.gigs);
      if (parsed.songs) store.songs = new Map(parsed.songs);
      if (parsed.finances) store.finances = new Map(parsed.finances);
      if (parsed.setlists) store.setlists = new Map(parsed.setlists);
      if (parsed.members) store.members = new Map(parsed.members);
      if (parsed.tombstones) store.tombstones = new Map(parsed.tombstones);
      console.log(
        `[Moondyne Sync Server] Loaded persisted data: ${store.songs.size} songs, ${store.gigs.size} gigs, ${store.finances.size} finances, ${store.tasks.size} tasks, ${store.setlists.size} setlists, ${store.members.size} members, ${store.tombstones.size} tombstones`
      );
    }
  } catch (err) {
    console.error('[Moondyne Sync Server] Error loading store:', err);
  }
}

loadStore();

// Check if a record has been deleted and cannot be resurrected by older updates
function isTombstoned(table: string, id: string, itemUpdatedAt?: string): boolean {
  const tombstone = store.tombstones.get(`${table}_${id}`);
  if (!tombstone) return false;
  if (!itemUpdatedAt) return true;

  const tombTime = new Date(tombstone.deletedAt).getTime();
  const itemTime = new Date(itemUpdatedAt).getTime();
  if (tombTime >= itemTime) {
    return true; // Still deleted
  }
  // Record was re-created or restored with a newer timestamp
  store.tombstones.delete(`${table}_${id}`);
  return false;
}

// Delete a record and persist a tombstone
function deleteRecord(table: string, id: string, deletedAt: string) {
  if (!id) return;

  if (table === 'tasks') store.tasks.delete(id);
  else if (table === 'gigs') {
    store.gigs.delete(id);
    // Cascade delete setlist items for this gig
    for (const [sId, s] of store.setlists) {
      if (s.gigId === id) {
        store.setlists.delete(sId);
        store.tombstones.set(`setlists_${sId}`, { id: sId, table: 'setlists', deletedAt });
      }
    }
  } else if (table === 'songs') store.songs.delete(id);
  else if (table === 'finances') store.finances.delete(id);
  else if (table === 'setlists') store.setlists.delete(id);
  else if (table === 'members') store.members.delete(id);

  store.tombstones.set(`${table}_${id}`, { id, table, deletedAt });
}

// Broadcast message to all active WebSocket clients
function broadcast(payload: any) {
  const messageStr = JSON.stringify(payload);
  for (const client of wss.clients) {
    if (client.readyState === WebSocket.OPEN) {
      try {
        client.send(messageStr);
      } catch (e) {
        console.error('[Moondyne Sync Server] WS send error:', e);
      }
    }
  }
}

// Simple Bearer / Token Authentication Middleware
function authMiddleware(req: Request, res: Response, next: NextFunction) {
  const authHeader = req.headers.authorization;
  if (!authHeader) {
    return res.status(401).json({ error: 'Missing Authorization header' });
  }

  const token = authHeader.replace(/^Bearer\s+/i, '').trim();
  if (token !== BAND_AUTH_TOKEN) {
    return res.status(403).json({ error: 'Invalid Band Token' });
  }

  next();
}

// Health Check
app.get('/api/health', (req: Request, res: Response) => {
  res.json({
    status: 'online',
    band: 'Moondyne',
    connectedClients: wss.clients.size,
    storedRecords: {
      tasks: store.tasks.size,
      gigs: store.gigs.size,
      songs: store.songs.size,
      finances: store.finances.size,
      setlists: store.setlists.size,
      members: store.members.size,
      tombstones: store.tombstones.size,
    },
    timestamp: new Date().toISOString(),
  });
});

// Google Cloud Pub/Sub Webhook: Fires immediately upon incoming email to band Gmail
app.post('/api/webhooks/gmail', (req: Request, res: Response) => {
  try {
    const pubsubMessage = req.body?.message;
    let decoded = {};
    if (pubsubMessage?.data) {
      const raw = Buffer.from(pubsubMessage.data, 'base64').toString('utf-8');
      decoded = JSON.parse(raw);
    }

    console.log('[Moondyne Sync Server] Incoming Gmail Pub/Sub Notification:', decoded);

    // Broadcast instant sync signal to all band members' phones via WebSocket
    broadcast({
      event: 'INCOMING_EMAIL_SYNC',
      data: decoded,
      timestamp: new Date().toISOString(),
    });

    res.status(200).send('OK');
  } catch (err) {
    console.error('[Moondyne Sync Server] Error processing Gmail webhook:', err);
    res.status(200).send('OK');
  }
});

// Push endpoint: Mobile phone sends new, updated, or deleted records
app.post('/api/sync/push', authMiddleware, (req: Request, res: Response) => {
  const {
    tasks,
    gigs,
    songs,
    finances,
    setlists,
    members,
    deletedTasks,
    deletedGigs,
    deletedSongs,
    deletedFinances,
    deletedSetlists,
    deletedMembers,
    deletions,
  } = req.body;
  const nowIso = new Date().toISOString();
  let updatedCount = 0;

  // 1. Process deletions FIRST so tombstones are active before upserts are evaluated
  if (Array.isArray(deletedTasks)) {
    for (const id of deletedTasks) {
      deleteRecord('tasks', id, nowIso);
      updatedCount++;
    }
  }
  if (Array.isArray(deletedGigs)) {
    for (const id of deletedGigs) {
      deleteRecord('gigs', id, nowIso);
      updatedCount++;
    }
  }
  if (Array.isArray(deletedSongs)) {
    for (const id of deletedSongs) {
      deleteRecord('songs', id, nowIso);
      updatedCount++;
    }
  }
  if (Array.isArray(deletedFinances)) {
    for (const id of deletedFinances) {
      deleteRecord('finances', id, nowIso);
      updatedCount++;
    }
  }
  if (Array.isArray(deletedSetlists)) {
    for (const id of deletedSetlists) {
      deleteRecord('setlists', id, nowIso);
      updatedCount++;
    }
  }
  if (Array.isArray(deletedMembers)) {
    for (const id of deletedMembers) {
      deleteRecord('members', id, nowIso);
      updatedCount++;
    }
  }
  if (Array.isArray(deletions)) {
    for (const d of deletions) {
      if (d && d.table && d.id) {
        deleteRecord(d.table, d.id, nowIso);
        updatedCount++;
      }
    }
  }

  // 2. Process upserts (only if not tombstoned)
  if (Array.isArray(tasks)) {
    for (const t of tasks) {
      if (t.id && !isTombstoned('tasks', t.id, t.updatedAt)) {
        store.tasks.set(t.id, { ...t, serverUpdatedAt: nowIso });
        updatedCount++;
      }
    }
  }

  if (Array.isArray(gigs)) {
    for (const g of gigs) {
      if (g.id && !isTombstoned('gigs', g.id, g.updatedAt)) {
        store.gigs.set(g.id, { ...g, serverUpdatedAt: nowIso });
        updatedCount++;
      }
    }
  }

  if (Array.isArray(songs)) {
    for (const s of songs) {
      if (s.id && !isTombstoned('songs', s.id, s.updatedAt)) {
        store.songs.set(s.id, { ...s, serverUpdatedAt: nowIso });
        updatedCount++;
      }
    }
  }

  if (Array.isArray(finances)) {
    for (const f of finances) {
      if (f.id && !isTombstoned('finances', f.id, f.updatedAt)) {
        store.finances.set(f.id, { ...f, serverUpdatedAt: nowIso });
        updatedCount++;
      }
    }
  }

  if (Array.isArray(setlists)) {
    for (const sl of setlists) {
      if (sl.id && !isTombstoned('setlists', sl.id, sl.updatedAt)) {
        store.setlists.set(sl.id, { ...sl, serverUpdatedAt: nowIso });
        updatedCount++;
      }
    }
  }

  if (Array.isArray(members)) {
    for (const m of members) {
      if (m.id && !isTombstoned('members', m.id, m.updatedAt)) {
        store.members.set(m.id, { ...m, serverUpdatedAt: nowIso });
        updatedCount++;
      }
    }
  }

  // 3. Immediately broadcast delta alert to all connected band members' phones via WebSocket
  broadcast({
    event: 'DELTA_UPDATE',
    updatedCount,
    timestamp: nowIso,
  });

  saveStore();

  res.json({ success: true, recordsProcessed: updatedCount });
});

// Direct DELETE REST endpoint for single record
app.delete('/api/sync/:table/:id', authMiddleware, (req: Request, res: Response) => {
  const { table, id } = req.params;
  const nowIso = new Date().toISOString();

  deleteRecord(table, id, nowIso);
  saveStore();

  broadcast({
    event: 'DELTA_UPDATE',
    deletedTable: table,
    deletedId: id,
    timestamp: nowIso,
  });

  res.json({ success: true, table, id });
});

// Pull endpoint: Mobile phone requests records changed or deleted since a timestamp
app.get('/api/sync/pull', authMiddleware, (req: Request, res: Response) => {
  const sinceStr = req.query.since as string;
  const sinceDate = sinceStr ? new Date(sinceStr).getTime() : 0;

  function filterRecent(map: Map<string, any>) {
    return Array.from(map.values()).filter((item) => {
      if (sinceDate === 0) return true;
      const itemTime = new Date(item.serverUpdatedAt || item.updatedAt || 0).getTime();
      return itemTime > sinceDate;
    });
  }

  // If sinceDate === 0 (initial/fresh sync), return all tombstones so client purges any stale records
  const tombstonesSince = Array.from(store.tombstones.values()).filter((t) => {
    if (sinceDate === 0) return true;
    return new Date(t.deletedAt).getTime() > sinceDate;
  });

  res.json({
    tasks: filterRecent(store.tasks),
    gigs: filterRecent(store.gigs),
    songs: filterRecent(store.songs),
    finances: filterRecent(store.finances),
    setlists: filterRecent(store.setlists),
    members: filterRecent(store.members),
    deleted: {
      tasks: tombstonesSince.filter((t) => t.table === 'tasks').map((t) => t.id),
      gigs: tombstonesSince.filter((t) => t.table === 'gigs').map((t) => t.id),
      songs: tombstonesSince.filter((t) => t.table === 'songs').map((t) => t.id),
      finances: tombstonesSince.filter((t) => t.table === 'finances').map((t) => t.id),
      setlists: tombstonesSince.filter((t) => t.table === 'setlists').map((t) => t.id),
      members: tombstonesSince.filter((t) => t.table === 'members').map((t) => t.id),
    },
    timestamp: new Date().toISOString(),
  });
});

// WebSocket Connection handling with keep-alive heartbeats
interface ExtWebSocket extends WebSocket {
  isAlive?: boolean;
}

wss.on('connection', (ws: ExtWebSocket, req) => {
  const url = new URL(req.url || '', `http://${req.headers.host}`);
  const token = url.searchParams.get('token');

  if (token !== BAND_AUTH_TOKEN) {
    ws.close(4003, 'Unauthorized Band Token');
    return;
  }

  ws.isAlive = true;
  ws.on('pong', () => {
    ws.isAlive = true;
  });

  ws.send(JSON.stringify({ event: 'CONNECTED', message: 'Connected to Moondyne Sync Hub' }));

  ws.on('message', (message: string) => {
    try {
      const data = JSON.parse(message.toString());
      if (data.event === 'PING') {
        ws.isAlive = true;
        ws.send(JSON.stringify({ event: 'PONG', timestamp: new Date().toISOString() }));
      }
    } catch (_) {}
  });

  ws.on('close', () => {
    ws.isAlive = false;
  });
});

// Periodic ping to keep WebSocket connections alive through NAT timeouts
const pingInterval = setInterval(() => {
  wss.clients.forEach((client) => {
    const extWs = client as ExtWebSocket;
    if (extWs.isAlive === false) {
      return extWs.terminate();
    }
    extWs.isAlive = false;
    extWs.ping();
  });
}, 25000);

wss.on('close', () => {
  clearInterval(pingInterval);
});

server.listen(PORT, () => {
  console.log(`[Moondyne Sync Server] Running on http://0.0.0.0:${PORT}`);
  console.log(`[Moondyne Sync Server] WebSocket available at ws://0.0.0.0:${PORT}/ws`);
});
