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
interface SyncStore {
  tasks: Map<string, any>;
  gigs: Map<string, any>;
  songs: Map<string, any>;
  finances: Map<string, any>;
  tombstones: Map<string, { id: string; table: string; deletedAt: string }>;
}

const store: SyncStore = {
  tasks: new Map(),
  gigs: new Map(),
  songs: new Map(),
  finances: new Map(),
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
      if (parsed.tombstones) store.tombstones = new Map(parsed.tombstones);
      console.log(`[Moondyne Sync Server] Loaded persisted data: ${store.songs.size} songs, ${store.gigs.size} gigs, ${store.finances.size} finances, ${store.tasks.size} tasks, ${store.tombstones.size} tombstones`);
    }
  } catch (err) {
    console.error('[Moondyne Sync Server] Error loading store:', err);
  }
}

loadStore();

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
    const broadcastPayload = JSON.stringify({
      event: 'INCOMING_EMAIL_SYNC',
      data: decoded,
      timestamp: new Date().toISOString(),
    });

    for (const client of wss.clients) {
      if (client.readyState === WebSocket.OPEN) {
        client.send(broadcastPayload);
      }
    }

    res.status(200).send('OK');
  } catch (err) {
    console.error('[Moondyne Sync Server] Error processing Gmail webhook:', err);
    res.status(200).send('OK');
  }
});

// Push endpoint: Mobile phone sends new, updated, or deleted records
app.post('/api/sync/push', authMiddleware, (req: Request, res: Response) => {
  const { tasks, gigs, songs, finances, deletedTasks, deletedGigs, deletedSongs, deletedFinances } = req.body;
  const nowIso = new Date().toISOString();
  let updatedCount = 0;

  // Process upserts
  if (Array.isArray(tasks)) {
    for (const t of tasks) {
      if (t.id) {
        store.tasks.set(t.id, { ...t, serverUpdatedAt: nowIso });
        updatedCount++;
      }
    }
  }

  if (Array.isArray(gigs)) {
    for (const g of gigs) {
      if (g.id) {
        store.gigs.set(g.id, { ...g, serverUpdatedAt: nowIso });
        updatedCount++;
      }
    }
  }

  if (Array.isArray(songs)) {
    for (const s of songs) {
      if (s.id) {
        store.songs.set(s.id, { ...s, serverUpdatedAt: nowIso });
        updatedCount++;
      }
    }
  }

  if (Array.isArray(finances)) {
    for (const f of finances) {
      if (f.id) {
        store.finances.set(f.id, { ...f, serverUpdatedAt: nowIso });
        updatedCount++;
      }
    }
  }

  // Process deletions (tombstones)
  if (Array.isArray(deletedTasks)) {
    for (const id of deletedTasks) {
      if (id) {
        store.tasks.delete(id);
        store.tombstones.set(`task_${id}`, { id, table: 'tasks', deletedAt: nowIso });
        updatedCount++;
      }
    }
  }

  if (Array.isArray(deletedGigs)) {
    for (const id of deletedGigs) {
      if (id) {
        store.gigs.delete(id);
        store.tombstones.set(`gig_${id}`, { id, table: 'gigs', deletedAt: nowIso });
        updatedCount++;
      }
    }
  }

  if (Array.isArray(deletedSongs)) {
    for (const id of deletedSongs) {
      if (id) {
        store.songs.delete(id);
        store.tombstones.set(`song_${id}`, { id, table: 'songs', deletedAt: nowIso });
        updatedCount++;
      }
    }
  }

  if (Array.isArray(deletedFinances)) {
    for (const id of deletedFinances) {
      if (id) {
        store.finances.delete(id);
        store.tombstones.set(`finance_${id}`, { id, table: 'finances', deletedAt: nowIso });
        updatedCount++;
      }
    }
  }

  // Broadcast delta alert to all connected band members' phones via WebSocket
  const broadcastPayload = JSON.stringify({
    event: 'DELTA_UPDATE',
    updatedCount,
    timestamp: nowIso,
  });

  for (const client of wss.clients) {
    if (client.readyState === WebSocket.OPEN) {
      client.send(broadcastPayload);
    }
  }

  saveStore();

  res.json({ success: true, recordsProcessed: updatedCount });
});

// Pull endpoint: Mobile phone requests records changed or deleted since a timestamp
app.get('/api/sync/pull', authMiddleware, (req: Request, res: Response) => {
  const sinceStr = req.query.since as string;
  const sinceDate = sinceStr ? new Date(sinceStr).getTime() : 0;

  function filterRecent(map: Map<string, any>) {
    return Array.from(map.values()).filter((item) => {
      const itemTime = new Date(item.serverUpdatedAt || item.updatedAt || 0).getTime();
      return itemTime > sinceDate;
    });
  }

  const tombstonesSince = Array.from(store.tombstones.values()).filter(
    (t) => new Date(t.deletedAt).getTime() > sinceDate
  );

  res.json({
    tasks: filterRecent(store.tasks),
    gigs: filterRecent(store.gigs),
    songs: filterRecent(store.songs),
    finances: filterRecent(store.finances),
    deleted: {
      tasks: tombstonesSince.filter((t) => t.table === 'tasks').map((t) => t.id),
      gigs: tombstonesSince.filter((t) => t.table === 'gigs').map((t) => t.id),
      songs: tombstonesSince.filter((t) => t.table === 'songs').map((t) => t.id),
      finances: tombstonesSince.filter((t) => t.table === 'finances').map((t) => t.id),
    },
    timestamp: new Date().toISOString(),
  });
});

// WebSocket Connection handling
wss.on('connection', (ws: WebSocket, req) => {
  const url = new URL(req.url || '', `http://${req.headers.host}`);
  const token = url.searchParams.get('token');

  if (token !== BAND_AUTH_TOKEN) {
    ws.close(4003, 'Unauthorized Band Token');
    return;
  }

  ws.send(JSON.stringify({ event: 'CONNECTED', message: 'Welcome to Moondyne Sync Hub' }));

  ws.on('message', (message: string) => {
    try {
      const data = JSON.parse(message.toString());
      if (data.event === 'PING') {
        ws.send(JSON.stringify({ event: 'PONG', timestamp: new Date().toISOString() }));
      }
    } catch (_) {}
  });
});

server.listen(PORT, () => {
  console.log(`[Moondyne Sync Server] Running on http://0.0.0.0:${PORT}`);
  console.log(`[Moondyne Sync Server] WebSocket available at ws://0.0.0.0:${PORT}/ws`);
});
