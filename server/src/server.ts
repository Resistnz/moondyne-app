import express, { Request, Response, NextFunction } from 'express';
import http from 'http';
import { WebSocketServer, WebSocket } from 'ws';
import cors from 'cors';
import fs from 'fs';
import path from 'path';
import multer from 'multer';

const app = express();
const server = http.createServer(app);
const wss = new WebSocketServer({ server, path: '/ws' });

const PORT = process.env.PORT || 3001;
const BAND_AUTH_TOKEN = process.env.BAND_AUTH_TOKEN || 'moondyne2026';
const DATA_DIR = path.join(process.cwd(), 'data');
const DATA_FILE = path.join(DATA_DIR, 'sync_store.json');
const IMMICH_CONFIG_FILE = path.join(DATA_DIR, 'immich_config.json');
const PHOTOS_DIR = path.join(DATA_DIR, 'photos');

if (!fs.existsSync(PHOTOS_DIR)) {
  fs.mkdirSync(PHOTOS_DIR, { recursive: true });
}

app.use(cors());
app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ extended: true, limit: '50mb' }));

// Disk storage for high-resolution band photos
const photoStorage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, PHOTOS_DIR);
  },
  filename: (req, file, cb) => {
    const ext = path.extname(file.originalname) || '.jpg';
    const cleanExt = ext.startsWith('.') ? ext : `.${ext}`;
    const uniqueSuffix = `${Date.now()}_${Math.random().toString(36).substring(2, 8)}`;
    cb(null, `photo_${uniqueSuffix}${cleanExt}`);
  },
});

const upload = multer({
  storage: photoStorage,
  limits: { fileSize: 100 * 1024 * 1024 }, // 100MB per file
});

// Immich Configuration
interface ImmichConfig {
  immichUrl: string;
  apiKey: string;
  userEmail?: string;
}

let immichConfig: ImmichConfig = {
  immichUrl: process.env.IMMICH_URL || 'http://152.67.103.169:2283',
  apiKey: process.env.IMMICH_API_KEY || '',
  userEmail: '',
};

function loadImmichConfig() {
  try {
    if (fs.existsSync(IMMICH_CONFIG_FILE)) {
      const raw = fs.readFileSync(IMMICH_CONFIG_FILE, 'utf-8');
      const parsed = JSON.parse(raw);
      immichConfig = { ...immichConfig, ...parsed };
      console.log(
        `[Moondyne Sync Server] Immich config loaded: Target ${immichConfig.immichUrl}, User: ${immichConfig.userEmail || 'none'}, KeyConfigured: ${Boolean(immichConfig.apiKey)}`
      );
    }
  } catch (err) {
    console.error('[Moondyne Sync Server] Error loading Immich config:', err);
  }
}

function saveImmichConfig() {
  try {
    if (!fs.existsSync(DATA_DIR)) {
      fs.mkdirSync(DATA_DIR, { recursive: true });
    }
    fs.writeFileSync(IMMICH_CONFIG_FILE, JSON.stringify(immichConfig, null, 2), 'utf-8');
  } catch (err) {
    console.error('[Moondyne Sync Server] Error saving Immich config:', err);
  }
}

loadImmichConfig();

// In-memory delta sync store with disk persistence
interface Tombstone {
  id: string;
  table: string;
  deletedAt: string;
}

interface BandPhoto {
  id: string;
  gigId?: string | null;
  venue?: string | null;
  gigDate?: string | null;
  fileName: string;
  originalName: string;
  fileSize: number;
  mimeType: string;
  type?: 'IMAGE' | 'VIDEO';
  duration?: string | null;
  uploadedBy: string;
  uploadedAt: string;
  tags: string[];
  immichAssetId?: string | null;
  thumbnailUrl?: string | null;
  previewUrl?: string | null;
  downloadUrl?: string | null;
  serverUpdatedAt: string;
}

interface SyncStore {
  tasks: Map<string, any>;
  gigs: Map<string, any>;
  songs: Map<string, any>;
  finances: Map<string, any>;
  setlists: Map<string, any>;
  members: Map<string, any>;
  photos: Map<string, BandPhoto>;
  demos: Map<string, any>;
  demoFeedback: Map<string, any>;
  demoRankings: Map<string, any>;
  tombstones: Map<string, Tombstone>;
}

const store: SyncStore = {
  tasks: new Map(),
  gigs: new Map(),
  songs: new Map(),
  finances: new Map(),
  setlists: new Map(),
  members: new Map(),
  photos: new Map(),
  demos: new Map(),
  demoFeedback: new Map(),
  demoRankings: new Map(),
  tombstones: new Map(),
};

// In-memory indexed cache of Immich assets (lightweight metadata only - never bloats devices)
let immichAssetsCache: BandPhoto[] = [];
let lastImmichSyncTimestamp = 0;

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
      photos: Array.from(store.photos.entries()),
      demos: Array.from(store.demos.entries()),
      demoFeedback: Array.from(store.demoFeedback.entries()),
      demoRankings: Array.from(store.demoRankings.entries()),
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
      if (parsed.photos) store.photos = new Map(parsed.photos);
      if (parsed.demos) store.demos = new Map(parsed.demos);
      if (parsed.demoFeedback) store.demoFeedback = new Map(parsed.demoFeedback);
      if (parsed.demoRankings) store.demoRankings = new Map(parsed.demoRankings);
      if (parsed.tombstones) store.tombstones = new Map(parsed.tombstones);
      console.log(
        `[Moondyne Sync Server] Loaded persisted data: ${store.songs.size} songs, ${store.gigs.size} gigs, ${store.finances.size} finances, ${store.tasks.size} tasks, ${store.setlists.size} setlists, ${store.members.size} members, ${store.photos.size} photos, ${store.tombstones.size} tombstones`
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
  store.tombstones.delete(`${table}_${id}`);
  return false;
}

// Delete a record and persist a tombstone
function deleteRecord(table: string, id: string, deletedAt: string) {
  if (!id) return;

  if (table === 'tasks') store.tasks.delete(id);
  else if (table === 'gigs') {
    store.gigs.delete(id);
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
  else if (table === 'demos') {
    store.demos.delete(id);
    for (const [fId, f] of store.demoFeedback) {
      if (f.demoId === id) {
        store.demoFeedback.delete(fId);
        store.tombstones.set(`demo_feedback_${fId}`, { id: fId, table: 'demo_feedback', deletedAt });
      }
    }
  } else if (table === 'demo_feedback') store.demoFeedback.delete(id);
  else if (table === 'demo_rankings') store.demoRankings.delete(id);
  else if (table === 'photos') {
    const photo = store.photos.get(id);
    if (photo && photo.fileName) {
      const pPath = path.join(PHOTOS_DIR, photo.fileName);
      if (fs.existsSync(pPath)) {
        try {
          fs.unlinkSync(pPath);
        } catch (_) {}
      }
    }
    store.photos.delete(id);
    immichAssetsCache = immichAssetsCache.filter((a) => a.id !== id && a.immichAssetId !== id);
  }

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

// Bearer / Token Authentication Middleware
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

// Helper: Get headers for Immich API calls
function getImmichHeaders(): Record<string, string> {
  const headers: Record<string, string> = {};
  if (immichConfig.apiKey) {
    headers['x-api-key'] = immichConfig.apiKey;
    headers['Authorization'] = `Bearer ${immichConfig.apiKey}`;
  }
  return headers;
}

// Forward newly uploaded photo to Immich server
async function forwardToImmich(
  filePath: string,
  originalName: string,
  mimeType: string,
  tags: string[] = []
): Promise<string | null> {
  if (!immichConfig.apiKey) {
    return null;
  }
  try {
    const fileBuffer = fs.readFileSync(filePath);
    const form = new FormData();
    form.append('assetData', new Blob([fileBuffer], { type: mimeType }), originalName);
    form.append('deviceAssetId', `moondyne-${path.basename(filePath)}`);
    form.append('deviceId', 'moondyne-bandhq-server');
    form.append('fileCreatedAt', new Date().toISOString());
    form.append('fileModifiedAt', new Date().toISOString());

    const immichEndpoint = `${immichConfig.immichUrl.replace(/\/+$/, '')}/api/assets`;
    const res = await fetch(immichEndpoint, {
      method: 'POST',
      headers: getImmichHeaders(),
      body: form,
    });

    if (res.ok) {
      const data: any = await res.json();
      const assetId = data.id;
      console.log(`[Moondyne Sync Server] Uploaded asset to Immich: ${assetId}`);

      if (assetId && tags.length > 0) {
        try {
          await fetch(`${immichConfig.immichUrl.replace(/\/+$/, '')}/api/assets/${assetId}`, {
            method: 'PUT',
            headers: {
              'Content-Type': 'application/json',
              ...getImmichHeaders(),
            },
            body: JSON.stringify({
              description: tags.join(' '),
            }),
          });
        } catch (_) {}
      }
      return assetId;
    } else {
      const errText = await res.text();
      console.warn(`[Moondyne Sync Server] Immich upload returned ${res.status}: ${errText}`);
      return null;
    }
  } catch (err) {
    console.error('[Moondyne Sync Server] Error forwarding photo to Immich:', err);
    return null;
  }
}

// Helper: Get candidate base URLs for Immich
function getImmichCandidateUrls(): string[] {
  const configured = immichConfig.immichUrl.replace(/\/+$/, '');
  const candidates: string[] = [configured];

  // If pointing to the VM host or loopback, test internal ports and docker network gateways
  if (
    configured.includes('152.67.103.169') ||
    configured.includes('localhost') ||
    configured.includes('127.0.0.1')
  ) {
    candidates.push('http://127.0.0.1:2283');
    candidates.push('http://localhost:2283');
    candidates.push('http://172.17.0.1:2283');
    candidates.push('http://host.docker.internal:2283');
  }

  return [...new Set(candidates)];
}

// Helper to extract assets from any Immich search response (SearchAssetResponseDto items, assets.items, or arrays)
function extractImmichAssetList(data: any): any[] {
  if (!data) return [];
  if (Array.isArray(data)) return data;
  if (typeof data === 'object') {
    if (Array.isArray(data.items)) return data.items;
    if (Array.isArray(data.assets)) return data.assets;
    if (data.assets && Array.isArray(data.assets.items)) return data.assets.items;
    if (Array.isArray(data.results)) return data.results;
  }
  return [];
}

// Fetch and index all existing assets from Immich
async function syncImmichLibrary(): Promise<number> {
  if (!immichConfig.apiKey) {
    console.warn('[Moondyne Sync Server] Cannot sync Immich: No API key configured');
    return 0;
  }

  try {
    const candidateUrls = getImmichCandidateUrls();
    let rawAssets: any[] = [];
    let successfulBaseUrl = '';
    const tagVenueMap = new Map<string, string>();

    for (const baseUrl of candidateUrls) {
      try {
        console.log(`[Moondyne Sync Server] Attempting Immich sync at ${baseUrl}...`);

        // Index Immich venue tags and asset mappings
        try {
          const tagsRes = await fetch(`${baseUrl}/api/tags`, { headers: getImmichHeaders() });
          if (tagsRes.ok) {
            const tagsData: any = await tagsRes.json();
            const tagList = Array.isArray(tagsData) ? tagsData : (tagsData.tags || []);
            for (const tag of tagList) {
              if (tag && tag.id && tag.name) {
                const tSearchRes = await fetch(`${baseUrl}/api/search/metadata`, {
                  method: 'POST',
                  headers: { 'Content-Type': 'application/json', ...getImmichHeaders() },
                  body: JSON.stringify({ tagIds: [tag.id], size: 1000, withExif: true }),
                });
                if (tSearchRes.ok) {
                  const tData: any = await tSearchRes.json();
                  const tAssets = extractImmichAssetList(tData);
                  for (const a of tAssets) {
                    if (a && a.id) tagVenueMap.set(a.id, tag.name);
                  }
                }
              }
            }
          }
        } catch (_) {}

        // Method 1: Search metadata endpoint
        try {
          const searchRes = await fetch(`${baseUrl}/api/search/metadata`, {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              ...getImmichHeaders(),
            },
            body: JSON.stringify({
              size: 1000,
              order: 'desc',
              withExif: true,
            }),
          });

          if (searchRes.ok) {
            const data: any = await searchRes.json();
            rawAssets = extractImmichAssetList(data);
          }
        } catch (_) {}

        // Method 2: Direct /api/asset endpoint
        if (rawAssets.length === 0) {
          try {
            const assetRes = await fetch(`${baseUrl}/api/asset`, {
              headers: getImmichHeaders(),
            });
            if (assetRes.ok) {
              const data: any = await assetRes.json();
              rawAssets = extractImmichAssetList(data);
            }
          } catch (_) {}
        }

        // Method 3: Direct /api/assets endpoint
        if (rawAssets.length === 0) {
          try {
            const assetsRes = await fetch(`${baseUrl}/api/assets`, {
              headers: getImmichHeaders(),
            });
            if (assetsRes.ok) {
              const data: any = await assetsRes.json();
              rawAssets = extractImmichAssetList(data);
            }
          } catch (_) {}
        }

        if (rawAssets.length > 0) {
          successfulBaseUrl = baseUrl;
          console.log(`[Moondyne Sync Server] Found ${rawAssets.length} assets via Immich at ${baseUrl}`);
          break;
        }
      } catch (err) {
        console.warn(`[Moondyne Sync Server] Candidate Immich URL failed (${baseUrl}):`, err);
      }
    }

    if (successfulBaseUrl && successfulBaseUrl !== immichConfig.immichUrl) {
      immichConfig.immichUrl = successfulBaseUrl;
      saveImmichConfig();
    }

    if (rawAssets.length > 0) {
      const mapped: BandPhoto[] = [];

      for (const item of rawAssets) {
        if (!item || !item.id) continue;

        // Parse venue, gigId, and tags
        const desc = (item.exifInfo?.description || item.description || '') as string;
        const tags: string[] = [];

        // 1. Tags array (handles both string[] and Tag object[])
        if (Array.isArray(item.tags)) {
          for (const t of item.tags) {
            if (typeof t === 'string' && t.trim()) {
              const cleaned = t.trim().toLowerCase();
              tags.push(cleaned);
              if (!cleaned.startsWith('#')) tags.push(`#${cleaned}`);
            } else if (t && typeof t === 'object') {
              if (t.name) {
                const cleaned = t.name.trim().toLowerCase();
                tags.push(cleaned);
                if (!cleaned.startsWith('#')) tags.push(`#${cleaned}`);
              }
              if (t.value && typeof t.value === 'string') {
                tags.push(t.value.trim().toLowerCase());
              }
            }
          }
        }

        // 2. People / Facial recognition (e.g. Toby/Tobias, Zeke, Taya, Ewen, Rhys/Ryan)
        if (Array.isArray(item.people)) {
          for (const p of item.people) {
            if (p && p.name) {
              const pName = p.name.trim().toLowerCase();
              tags.push(pName);
              tags.push(`#${pName}`);
              tags.push(`#person:${pName}`);

              if (pName === 'tobias' || pName === 'toby') {
                tags.push('toby', 'tobias', '#toby', '#person:toby', '#tobias', '#person:tobias');
              }
            }
          }
        }

        // 3. Immich Smart Albums / Named Collections
        if (Array.isArray(item.albums)) {
          for (const a of item.albums) {
            const aName = (a.albumName || a.title || a.name || '').toString().trim().toLowerCase();
            if (aName) {
              tags.push(aName);
              tags.push(`#album:${aName}`);
            }
          }
        }

        // 4. Folder token only (do NOT use as venue label or broad word match)
        const origPath = (item.originalPath || item.path || '') as string;
        if (origPath) {
          const parts = origPath.split(/[/\\]/).filter(Boolean);
          if (parts.length > 1) {
            const parentDir = parts[parts.length - 2].trim().toLowerCase();
            if (parentDir.length > 2 && !['photos', 'images', 'uploads', 'drive', 'google drive'].includes(parentDir)) {
              tags.push(`#folder:${parentDir}`);
            }
          }
        }

        // 5. Extract hashtag tokens from description
        const hashtagMatches = desc.match(/#\w+(:[\w-]+)?/g) || [];
        for (const m of hashtagMatches) {
          if (!tags.includes(m.toLowerCase())) tags.push(m.toLowerCase());
        }

        // 6. Immich Smart Info (CLIP AI visual detection)
        if (item.smartInfo) {
          if (Array.isArray(item.smartInfo.tags)) {
            for (const st of item.smartInfo.tags) {
              if (typeof st === 'string' && st.trim()) {
                const sCleaned = st.trim().toLowerCase();
                tags.push(sCleaned);
                if (!sCleaned.startsWith('#')) tags.push(`#${sCleaned}`);
              }
            }
          }
          if (Array.isArray(item.smartInfo.objects)) {
            for (const obj of item.smartInfo.objects) {
              if (typeof obj === 'string' && obj.trim()) {
                const oCleaned = obj.trim().toLowerCase();
                tags.push(oCleaned);
                if (!oCleaned.startsWith('#')) tags.push(`#${oCleaned}`);
              }
            }
          }
        }

        // Extract gigId
        let gigId: string | null = null;
        const gigTag = tags.find((t) => t.startsWith('#gig:'));
        if (gigTag) {
          gigId = gigTag.replace('#gig:', '');
        }

        // Extract venue strictly from Immich tags (NEVER from Google Drive parent folders)
        let venue: string | null = tagVenueMap.get(item.id) || null;
        if (!venue && Array.isArray(item.tags)) {
          for (const t of item.tags) {
            const tName = typeof t === 'string' ? t.trim() : (t.name || t.value || '').trim();
            if (tName && !tName.startsWith('#gig:') && !tName.startsWith('#by:') && !tName.startsWith('#person:')) {
              venue = tName.startsWith('#venue:') ? tName.substring(7).replace(/_/g, ' ') : tName;
              break;
            }
          }
        }
        if (!venue) {
          const venueTag = tags.find((t) => t.startsWith('#venue:'));
          if (venueTag) {
            venue = venueTag.replace('#venue:', '').replace(/_/g, ' ');
          }
        }

        // Extract uploader
        let uploader = 'Band';
        const byTag = tags.find((t) => t.startsWith('#by:'));
        if (byTag) {
          uploader = byTag.replace('#by:', '');
        } else if (item.owner?.name) {
          uploader = item.owner.name;
        }

        const cleanBase = (successfulBaseUrl || immichConfig.immichUrl).replace(/\/+$/, '');

        mapped.push({
          id: `immich_${item.id}`,
          immichAssetId: item.id,
          fileName: item.originalFileName || `asset_${item.id}.jpg`,
          originalName: item.originalFileName || `photo_${item.id.substring(0, 8)}`,
          fileSize: (item.exifInfo?.fileSizeInByte as number) || 0,
          mimeType: item.type === 'VIDEO' ? 'video/mp4' : 'image/jpeg',
          type: item.type === 'VIDEO' ? 'VIDEO' : 'IMAGE',
          duration: item.duration,
          uploadedBy: uploader,
          uploadedAt: item.fileCreatedAt || item.createdAt || new Date().toISOString(),
          tags,
          gigId,
          venue,
          thumbnailUrl: `${cleanBase}/api/assets/${item.id}/thumbnail?size=thumbnail`,
          previewUrl: `${cleanBase}/api/assets/${item.id}/thumbnail?size=preview`,
          downloadUrl: `${cleanBase}/api/assets/${item.id}/original`,
          serverUpdatedAt: new Date().toISOString(),
        });
      }

      immichAssetsCache = mapped;
      lastImmichSyncTimestamp = Date.now();
      console.log(`[Moondyne Sync Server] Successfully indexed ${mapped.length} assets from Immich!`);
      return mapped.length;
    }
  } catch (err) {
    console.error('[Moondyne Sync Server] Error syncing Immich library:', err);
  }

  return 0;
}

// Initial Immich library sync on server boot if key is configured
if (immichConfig.apiKey) {
  syncImmichLibrary();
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
      photos: store.photos.size,
      immichAssets: immichAssetsCache.length,
      tombstones: store.tombstones.size,
    },
    immich: {
      url: immichConfig.immichUrl,
      userEmail: immichConfig.userEmail || null,
      hasApiKey: Boolean(immichConfig.apiKey),
      indexedCount: immichAssetsCache.length,
    },
    timestamp: new Date().toISOString(),
  });
});

// Gmail Pub/Sub Webhook
app.post('/api/webhooks/gmail', (req: Request, res: Response) => {
  try {
    const pubsubMessage = req.body?.message;
    let decoded = {};
    if (pubsubMessage?.data) {
      const raw = Buffer.from(pubsubMessage.data, 'base64').toString('utf-8');
      decoded = JSON.parse(raw);
    }

    console.log('[Moondyne Sync Server] Incoming Gmail Pub/Sub Notification:', decoded);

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

// Push endpoint
app.post('/api/sync/push', authMiddleware, (req: Request, res: Response) => {
  const {
    tasks,
    gigs,
    songs,
    finances,
    setlists,
    members,
    photos,
    demos,
    demoFeedback,
    demoRankings,
    deletedTasks,
    deletedGigs,
    deletedSongs,
    deletedFinances,
    deletedSetlists,
    deletedMembers,
    deletedPhotos,
    deletedDemos,
    deletedDemoFeedback,
    deletions,
  } = req.body;
  const nowIso = new Date().toISOString();
  let updatedCount = 0;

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
  if (Array.isArray(deletedPhotos)) {
    for (const id of deletedPhotos) {
      deleteRecord('photos', id, nowIso);
      updatedCount++;
    }
  }
  if (Array.isArray(deletedDemos)) {
    for (const id of deletedDemos) {
      deleteRecord('demos', id, nowIso);
      updatedCount++;
    }
  }
  if (Array.isArray(deletedDemoFeedback)) {
    for (const id of deletedDemoFeedback) {
      deleteRecord('demo_feedback', id, nowIso);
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

  if (Array.isArray(photos)) {
    for (const p of photos) {
      if (p.id && !isTombstoned('photos', p.id, p.updatedAt)) {
        store.photos.set(p.id, { ...p, serverUpdatedAt: nowIso });
        updatedCount++;
      }
    }
  }

  if (Array.isArray(demos)) {
    for (const d of demos) {
      if (d.id && !isTombstoned('demos', d.id, d.updatedAt)) {
        store.demos.set(d.id, { ...d, serverUpdatedAt: nowIso });
        updatedCount++;
      }
    }
  }

  if (Array.isArray(demoFeedback)) {
    for (const f of demoFeedback) {
      if (f.id && !isTombstoned('demo_feedback', f.id, f.updatedAt)) {
        store.demoFeedback.set(f.id, { ...f, serverUpdatedAt: nowIso });
        updatedCount++;
      }
    }
  }

  if (Array.isArray(demoRankings)) {
    for (const r of demoRankings) {
      if (r.id && !isTombstoned('demo_rankings', r.id, r.updatedAt)) {
        store.demoRankings.set(r.id, { ...r, serverUpdatedAt: nowIso });
        updatedCount++;
      }
    }
  }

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

// Pull endpoint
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
    demos: filterRecent(store.demos),
    demoFeedback: filterRecent(store.demoFeedback),
    demoRankings: filterRecent(store.demoRankings),
    deleted: {
      tasks: tombstonesSince.filter((t) => t.table === 'tasks').map((t) => t.id),
      gigs: tombstonesSince.filter((t) => t.table === 'gigs').map((t) => t.id),
      songs: tombstonesSince.filter((t) => t.table === 'songs').map((t) => t.id),
      finances: tombstonesSince.filter((t) => t.table === 'finances').map((t) => t.id),
      setlists: tombstonesSince.filter((t) => t.table === 'setlists').map((t) => t.id),
      members: tombstonesSince.filter((t) => t.table === 'members').map((t) => t.id),
      photos: tombstonesSince.filter((t) => t.table === 'photos').map((t) => t.id),
      demos: tombstonesSince.filter((t) => t.table === 'demos').map((t) => t.id),
      demo_feedback: tombstonesSince.filter((t) => t.table === 'demo_feedback').map((t) => t.id),
      demo_rankings: tombstonesSince.filter((t) => t.table === 'demo_rankings').map((t) => t.id),
    },
    timestamp: new Date().toISOString(),
  });
});

// ==================== PHOTO & VIDEO MANAGEMENT ENDPOINTS ====================

// Immich Account Authentication (Email & Password Login)
app.post('/api/photos/immich-login', authMiddleware, async (req: Request, res: Response) => {
  const { email, password, immichUrl } = req.body;

  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password required' });
  }

  const targetUrl = (immichUrl || immichConfig.immichUrl || 'http://152.67.103.169:2283').replace(/\/+$/, '');

  try {
    console.log(`[Moondyne Sync Server] Attempting Immich login for ${email} at ${targetUrl}...`);

    const loginRes = await fetch(`${targetUrl}/api/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: email.trim(), password }),
    });

    if (!loginRes.ok) {
      const err = await loginRes.json().catch(() => ({ message: 'Invalid credentials' }));
      return res.status(loginRes.status).json({
        error: err.message || 'Immich login failed. Check email & password.',
      });
    }

    const loginData: any = await loginRes.json();
    const token = loginData.accessToken;

    if (!token) {
      return res.status(500).json({ error: 'No access token received from Immich' });
    }

    let finalApiKey = token;

    // Try creating a dedicated permanent API key for BandHQ
    try {
      const keyRes = await fetch(`${targetUrl}/api/api-keys`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({ name: 'Moondyne BandHQ Sync' }),
      });

      if (keyRes.ok) {
        const keyData: any = await keyRes.json();
        if (keyData.secret) {
          finalApiKey = keyData.secret;
          console.log('[Moondyne Sync Server] Created dedicated Immich API Key!');
        }
      }
    } catch (_) {}

    immichConfig.immichUrl = targetUrl;
    immichConfig.apiKey = finalApiKey;
    immichConfig.userEmail = email.trim();
    saveImmichConfig();

    // Trigger library sync in background
    const indexedCount = await syncImmichLibrary();

    broadcast({
      event: 'PHOTO_UPDATE',
      action: 'LOGIN_SUCCESS',
      userEmail: email,
      count: indexedCount,
      timestamp: new Date().toISOString(),
    });

    res.json({
      success: true,
      message: `Connected to Immich as ${email}`,
      userEmail: email,
      immichUrl: targetUrl,
      totalAssets: indexedCount,
    });
  } catch (err: any) {
    console.error('[Moondyne Sync Server] Immich login exception:', err);
    res.status(500).json({ error: `Connection error: ${err.message || String(err)}` });
  }
});

// Force library re-sync (can accept credentials from client if server has none)
app.post('/api/photos/sync-immich', authMiddleware, async (req: Request, res: Response) => {
  const { apiKey, immichUrl, userEmail } = req.body || {};
  if (apiKey && typeof apiKey === 'string' && apiKey.trim().length > 0) {
    immichConfig.apiKey = apiKey.trim();
  }
  if (immichUrl && typeof immichUrl === 'string' && immichUrl.trim().length > 0) {
    immichConfig.immichUrl = immichUrl.trim();
  }
  if (userEmail && typeof userEmail === 'string' && userEmail.trim().length > 0) {
    immichConfig.userEmail = userEmail.trim();
  }
  if (apiKey || immichUrl || userEmail) {
    saveImmichConfig();
  }

  const count = await syncImmichLibrary();
  res.json({
    success: true,
    totalAssets: count,
    timestamp: new Date().toISOString(),
  });
});

// Multi-file photo upload with automatic gig tagging and Immich background sync
app.post('/api/photos/upload', authMiddleware, upload.array('photos', 50), async (req: Request, res: Response) => {
  try {
    const files = req.files as Express.Multer.File[];
    if (!files || files.length === 0) {
      return res.status(400).json({ error: 'No photos provided' });
    }

    const gigId = (req.body.gigId as string) || '';
    const venue = (req.body.venue as string) || '';
    const gigDate = (req.body.gigDate as string) || '';
    const uploadedBy = (req.body.uploadedBy as string) || 'Moondyne Member';
    const rawTags = req.body.tags;

    let parsedTags: string[] = [];
    if (Array.isArray(rawTags)) {
      parsedTags = rawTags;
    } else if (typeof rawTags === 'string') {
      try {
        parsedTags = JSON.parse(rawTags);
      } catch (_) {
        parsedTags = rawTags.split(',').map((s) => s.trim()).filter(Boolean);
      }
    }

    if (gigId && !parsedTags.some((t) => t.startsWith('#gig:'))) {
      parsedTags.push(`#gig:${gigId}`);
    }
    if (venue && !parsedTags.some((t) => t.startsWith('#venue:'))) {
      parsedTags.push(`#venue:${venue}`);
    }
    if (uploadedBy && !parsedTags.some((t) => t.startsWith('#by:'))) {
      parsedTags.push(`#by:${uploadedBy}`);
    }

    const nowIso = new Date().toISOString();
    const createdPhotos: BandPhoto[] = [];

    for (const file of files) {
      const photoId = `photo_${Date.now()}_${Math.random().toString(36).substring(2, 9)}`;

      let immichAssetId: string | null = null;
      try {
        immichAssetId = await forwardToImmich(file.path, file.originalname, file.mimetype, parsedTags);
      } catch (err) {
        console.error('[Moondyne Sync Server] Immich sync error:', err);
      }

      const isVideo = file.mimetype.startsWith('video/');

      const photoRecord: BandPhoto = {
        id: photoId,
        gigId: gigId || null,
        venue: venue || null,
        gigDate: gigDate || null,
        fileName: file.filename,
        originalName: file.originalname,
        fileSize: file.size,
        mimeType: file.mimetype,
        type: isVideo ? 'VIDEO' : 'IMAGE',
        uploadedBy,
        uploadedAt: nowIso,
        tags: parsedTags,
        immichAssetId: immichAssetId || null,
        serverUpdatedAt: nowIso,
      };

      store.photos.set(photoId, photoRecord);
      createdPhotos.push(photoRecord);
    }

    saveStore();

    // Trigger quick background index so Immich cache reflects new assets
    if (immichConfig.apiKey) {
      setTimeout(() => syncImmichLibrary(), 2000);
    }

    broadcast({
      event: 'PHOTO_UPDATE',
      action: 'UPLOAD',
      gigId,
      photos: createdPhotos,
      timestamp: nowIso,
    });

    res.json({
      success: true,
      count: createdPhotos.length,
      photos: createdPhotos,
    });
  } catch (err) {
    console.error('[Moondyne Sync Server] Upload error:', err);
    res.status(500).json({ error: 'Failed to upload photos', details: String(err) });
  }
});

// Paginated on-demand photo feed (ZERO storage on phone - lightweight JSON only)
app.get('/api/photos/feed', authMiddleware, async (req: Request, res: Response) => {
  const { gigId, venue, search, tag, page = '1', limit = '30', type } = req.query as {
    gigId?: string;
    venue?: string;
    search?: string;
    tag?: string;
    page?: string;
    limit?: string;
    type?: string;
  };

  // Adopt client Immich key if server doesn't have one configured yet
  const clientApiKey = (req.headers['x-immich-api-key'] as string) || '';
  const clientImmichUrl = (req.headers['x-immich-url'] as string) || '';
  if (clientApiKey && !immichConfig.apiKey) {
    immichConfig.apiKey = clientApiKey.trim();
    if (clientImmichUrl) immichConfig.immichUrl = clientImmichUrl.trim();
    saveImmichConfig();
  }

  // Auto-sync Immich library if empty or if 5 minutes have passed
  if (immichConfig.apiKey && (immichAssetsCache.length === 0 || Date.now() - lastImmichSyncTimestamp > 300000)) {
    await syncImmichLibrary();
  }

  // Combine Immich assets and local uploads
  const combinedMap = new Map<string, BandPhoto>();

  for (const asset of immichAssetsCache) {
    combinedMap.set(asset.id, asset);
  }

  for (const [id, photo] of store.photos) {
    if (!isTombstoned('photos', id, photo.serverUpdatedAt)) {
      // Don't duplicate if already in Immich cache with matching asset ID
      if (photo.immichAssetId && combinedMap.has(`immich_${photo.immichAssetId}`)) {
        continue;
      }
      combinedMap.set(id, photo);
    }
  }

  let list = Array.from(combinedMap.values());

  if (type) {
    list = list.filter((p) => p.type === type);
  }

  if (gigId) {
    list = list.filter((p) => p.gigId === gigId || (Array.isArray(p.tags) && p.tags.includes(`#gig:${gigId}`)));
  }

  if (venue) {
    const vLower = venue.toLowerCase();
    list = list.filter(
      (p) =>
        (p.venue && p.venue.toLowerCase().includes(vLower)) ||
        (Array.isArray(p.tags) && p.tags.some((t) => t.toLowerCase().includes(vLower)))
    );
  }

  if (tag) {
    list = list.filter((p) => Array.isArray(p.tags) && p.tags.includes(tag));
  }

  if (search) {
    const q = search.toLowerCase().trim();
    const qPersonKey = q.replace(/['’]s$/, '');
    const qWords = q.split(/\s+/).filter(Boolean);

    const BAND_MEMBER_ALIASES: Record<string, string[]> = {
      toby: ['tobias', 'toby'],
      tobias: ['tobias', 'toby'],
      taya: ['taya'],
      zeke: ['zeke'],
      rhys: ['rhys'],
      ryan: ['ryan'],
      ewen: ['ewen'],
    };

    const KNOWN_VENUE_TAGS = [
      'indi bar',
      'milk bar',
      'photoshoot',
      'promo',
      'sea shepherd',
      'south street',
      'swa party',
      'the bird',
    ];

    const isPersonQuery = Boolean(BAND_MEMBER_ALIASES[qPersonKey]);
    const targetPersonAliases = BAND_MEMBER_ALIASES[qPersonKey] || [q];

    // 1. Text match across venue, originalName, fileName, and tags
    let filteredList = list.filter((p) => {
      // If searching a person, check if any alias is present in their tags
      if (isPersonQuery) {
        if (
          Array.isArray(p.tags) &&
          p.tags.some((t) => {
            const tClean = t.toLowerCase().replace(/^#/, '').replace(/^person:/, '');
            return targetPersonAliases.includes(tClean);
          })
        ) {
          return true;
        }
      }

      const searchTarget = [
        p.venue || '',
        p.uploadedBy || '',
        p.originalName || '',
        p.fileName || '',
        ...(Array.isArray(p.tags) ? p.tags : []),
      ]
        .join(' ')
        .toLowerCase();

      if (searchTarget.includes(q)) return true;
      if (qWords.length > 1 && qWords.every((w) => searchTarget.includes(w))) return true;
      if (Array.isArray(p.tags) && p.tags.some((t) => t.toLowerCase().replace(/^#/, '') === q || t.toLowerCase().replace(/^#/, '').includes(q))) return true;
      return false;
    });

    // 2. Query Immich search engines based on query classification
    if (immichConfig.apiKey) {
      const cleanImmich = immichConfig.immichUrl.replace(/\/+$/, '');
      const existingIds = new Set(filteredList.map((p) => p.id));

      const addMatchedAsset = (item: any, venueName?: string, extraTags?: string[]) => {
        if (!item || !item.id) return;
        const immichId = `immich_${item.id}`;
        if (!existingIds.has(immichId)) {
          const cached = combinedMap.get(immichId);
          if (cached) {
            if (venueName && !cached.venue) cached.venue = venueName;
            filteredList.push(cached);
            existingIds.add(immichId);
          } else {
            const newPhoto: BandPhoto = {
              id: immichId,
              immichAssetId: item.id,
              fileName: item.originalFileName || `asset_${item.id}.jpg`,
              originalName: item.originalFileName || `photo_${item.id.substring(0, 8)}`,
              fileSize: (item.exifInfo?.fileSizeInByte as number) || 0,
              mimeType: item.type === 'VIDEO' ? 'video/mp4' : 'image/jpeg',
              type: item.type === 'VIDEO' ? 'VIDEO' : 'IMAGE',
              duration: item.duration,
              uploadedBy: 'Immich',
              uploadedAt: item.fileCreatedAt || item.createdAt || new Date().toISOString(),
              tags: [search, q, ...(extraTags || [])],
              gigId: null,
              venue: venueName || null,
              thumbnailUrl: `${cleanImmich}/api/assets/${item.id}/thumbnail?size=thumbnail`,
              previewUrl: `${cleanImmich}/api/assets/${item.id}/thumbnail?size=preview`,
              downloadUrl: `${cleanImmich}/api/assets/${item.id}/original`,
              serverUpdatedAt: new Date().toISOString(),
            };
            filteredList.push(newPhoto);
            existingIds.add(immichId);
          }
        }
      };

      // Check if query is recognized person
      let recognizedPersonIds: string[] = [];
      let isPersonMatched = isPersonQuery;
      try {
        const peopleRes = await fetch(`${cleanImmich}/api/people?withHidden=true`, { headers: getImmichHeaders() });
        if (peopleRes.ok) {
          const pData: any = await peopleRes.json();
          const pList = Array.isArray(pData) ? pData : (pData.people || []);
          for (const p of pList) {
            if (p && p.id && p.name) {
              const pLower = p.name.trim().toLowerCase();
              const isMatch = targetPersonAliases.some(
                (alias) => pLower === alias || pLower.includes(alias) || alias.includes(pLower)
              );
              if (isMatch) {
                recognizedPersonIds.push(p.id);
                isPersonMatched = true;
              }
            }
          }
        }
      } catch (_) {}

      // Check if query is recognized tag
      let recognizedTagIds: string[] = [];
      let matchedTagName: string | undefined;
      let isTagMatched = KNOWN_VENUE_TAGS.some((t) => t === q || q.includes(t) || t.includes(q));
      try {
        const tagsRes = await fetch(`${cleanImmich}/api/tags`, { headers: getImmichHeaders() });
        if (tagsRes.ok) {
          const tData: any = await tagsRes.json();
          const tList = Array.isArray(tData) ? tData : (tData.tags || []);
          for (const t of tList) {
            if (t && t.id && t.name) {
              const tLower = t.name.trim().toLowerCase();
              if (tLower === q || tLower.includes(q) || q.includes(tLower) || tLower.replace('the ', '') === q) {
                recognizedTagIds.push(t.id);
                matchedTagName = t.name;
                isTagMatched = true;
              }
            }
          }
        }
      } catch (_) {}

      if (isPersonMatched && recognizedPersonIds.length > 0) {
        // A. Direct facial recognition search (NO generic CLIP search!)
        for (const personId of recognizedPersonIds) {
          try {
            const pSearchRes = await fetch(`${cleanImmich}/api/search/metadata`, {
              method: 'POST',
              headers: { 'Content-Type': 'application/json', ...getImmichHeaders() },
              body: JSON.stringify({ personIds: [personId], size: 1000, withExif: true }),
            });
            if (pSearchRes.ok) {
              const psData: any = await pSearchRes.json();
              const pItems = extractImmichAssetList(psData);
              for (const item of pItems) addMatchedAsset(item, undefined, targetPersonAliases);
            }
          } catch (_) {}
        }
      } else if (isTagMatched && recognizedTagIds.length > 0) {
        // B. Direct venue tag search (NO generic CLIP search!)
        for (const tagId of recognizedTagIds) {
          try {
            const tSearchRes = await fetch(`${cleanImmich}/api/search/metadata`, {
              method: 'POST',
              headers: { 'Content-Type': 'application/json', ...getImmichHeaders() },
              body: JSON.stringify({ tagIds: [tagId], size: 1000, withExif: true }),
            });
            if (tSearchRes.ok) {
              const tsData: any = await tSearchRes.json();
              const tItems = extractImmichAssetList(tsData);
              for (const item of tItems) addMatchedAsset(item, matchedTagName);
            }
          } catch (_) {}
        }
      } else {
        // C. Object Search via CLIP AI (e.g. "drums", "guitar", "crowd", "stage")
        try {
          const smartUrl = `${cleanImmich}/api/search/smart`;
          const smartRes = await fetch(smartUrl, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', ...getImmichHeaders() },
            body: JSON.stringify({ query: search, size: 500, withExif: true }),
          });
          if (smartRes.ok) {
            const smartData: any = await smartRes.json();
            const smartItems = extractImmichAssetList(smartData);
            for (const item of smartItems) addMatchedAsset(item);
          }
        } catch (err) {
          console.warn('[Moondyne Sync Server] Immich smart search error:', err);
        }

        // D. Metadata originalFileName search
        try {
          const metaRes = await fetch(`${cleanImmich}/api/search/metadata`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', ...getImmichHeaders() },
            body: JSON.stringify({ originalFileName: search, size: 500, withExif: true }),
          });
          if (metaRes.ok) {
            const mData: any = await metaRes.json();
            const mItems = extractImmichAssetList(mData);
            for (const item of mItems) addMatchedAsset(item);
          }
        } catch (_) {}
      }
    }

    list = filteredList;
  }

  // Sort descending by creation date
  list.sort((a, b) => new Date(b.uploadedAt || 0).getTime() - new Date(a.uploadedAt || 0).getTime());

  const pageNum = Math.max(1, parseInt(page, 10) || 1);
  const pageSize = Math.max(1, Math.min(1000, parseInt(limit, 10) || 100));
  const startIndex = (pageNum - 1) * pageSize;
  const paginated = list.slice(startIndex, startIndex + pageSize);

  res.json({
    success: true,
    total: list.length,
    page: pageNum,
    limit: pageSize,
    totalPages: Math.ceil(list.length / pageSize),
    hasImmichConnected: Boolean(immichConfig.apiKey),
    userEmail: immichConfig.userEmail || null,
    photos: paginated,
  });
});

// Stream high-resolution photo/video preview on-demand (e.g. 1440p / 1600px optimized for screens)
app.get('/api/photos/asset/:id/preview', authMiddleware, async (req: Request, res: Response) => {
  const { id } = req.params;

  let immichAssetId: string | null = null;
  if (id.startsWith('immich_')) {
    immichAssetId = id.replace('immich_', '');
  }

  const localPhoto = store.photos.get(id);
  if (localPhoto?.immichAssetId) {
    immichAssetId = localPhoto.immichAssetId;
  }

  // Serve from local disk if present
  if (localPhoto && localPhoto.fileName) {
    const localPath = path.join(PHOTOS_DIR, localPhoto.fileName);
    if (fs.existsSync(localPath)) {
      res.setHeader('Content-Type', localPhoto.mimeType || 'image/jpeg');
      res.setHeader('Cache-Control', 'public, max-age=604800');
      return fs.createReadStream(localPath).pipe(res);
    }
  }

  // Stream preview from Immich proxy (size=preview is 1440p / 1080p, fast and sharp)
  if (immichAssetId && immichConfig.apiKey) {
    try {
      const immichPreviewUrl = `${immichConfig.immichUrl.replace(/\/+$/, '')}/api/assets/${immichAssetId}/thumbnail?size=preview`;
      const immichRes = await fetch(immichPreviewUrl, {
        headers: getImmichHeaders(),
      });
      if (immichRes.ok && immichRes.body) {
        res.setHeader('Content-Type', immichRes.headers.get('content-type') || 'image/jpeg');
        res.setHeader('Cache-Control', 'public, max-age=604800');
        const arrayBuffer = await immichRes.arrayBuffer();
        return res.send(Buffer.from(arrayBuffer));
      }
    } catch (err) {
      console.error('[Moondyne Sync Server] Immich preview proxy error:', err);
    }
  }

  res.status(404).json({ error: 'Preview asset not found' });
});

// Stream photo/video thumbnail on-demand
app.get('/api/photos/asset/:id/thumbnail', authMiddleware, async (req: Request, res: Response) => {
  const { id } = req.params;

  // Check if it's an Immich-prefixed ID
  let immichAssetId: string | null = null;
  if (id.startsWith('immich_')) {
    immichAssetId = id.replace('immich_', '');
  }

  const localPhoto = store.photos.get(id);
  if (localPhoto?.immichAssetId) {
    immichAssetId = localPhoto.immichAssetId;
  }

  // Serve from local disk if available
  if (localPhoto && localPhoto.fileName) {
    const localPath = path.join(PHOTOS_DIR, localPhoto.fileName);
    if (fs.existsSync(localPath)) {
      res.setHeader('Content-Type', localPhoto.mimeType || 'image/jpeg');
      res.setHeader('Cache-Control', 'public, max-age=604800');
      return fs.createReadStream(localPath).pipe(res);
    }
  }

  // Stream from Immich proxy
  if (immichAssetId && immichConfig.apiKey) {
    try {
      const immichThumbnailUrl = `${immichConfig.immichUrl.replace(/\/+$/, '')}/api/assets/${immichAssetId}/thumbnail?size=thumbnail`;
      const immichRes = await fetch(immichThumbnailUrl, {
        headers: getImmichHeaders(),
      });
      if (immichRes.ok && immichRes.body) {
        res.setHeader('Content-Type', immichRes.headers.get('content-type') || 'image/jpeg');
        res.setHeader('Cache-Control', 'public, max-age=604800');
        const arrayBuffer = await immichRes.arrayBuffer();
        return res.send(Buffer.from(arrayBuffer));
      }
    } catch (err) {
      console.error('[Moondyne Sync Server] Immich thumbnail proxy error:', err);
    }
  }

  res.status(404).json({ error: 'Thumbnail not found' });
});

// Stream full-resolution original on-demand (only when user taps "Share to Socials" or "Download")
app.get('/api/photos/asset/:id/original', authMiddleware, async (req: Request, res: Response) => {
  const { id } = req.params;

  let immichAssetId: string | null = null;
  if (id.startsWith('immich_')) {
    immichAssetId = id.replace('immich_', '');
  }

  const localPhoto = store.photos.get(id);
  if (localPhoto?.immichAssetId) {
    immichAssetId = localPhoto.immichAssetId;
  }

  // Serve from local disk if present
  if (localPhoto && localPhoto.fileName) {
    const localPath = path.join(PHOTOS_DIR, localPhoto.fileName);
    if (fs.existsSync(localPath)) {
      res.setHeader('Content-Type', localPhoto.mimeType || 'image/jpeg');
      res.setHeader('Content-Disposition', `inline; filename="${localPhoto.originalName || localPhoto.fileName}"`);
      return fs.createReadStream(localPath).pipe(res);
    }
  }

  // Stream full-res original from Immich proxy
  if (immichAssetId && immichConfig.apiKey) {
    try {
      const immichOriginalUrl = `${immichConfig.immichUrl.replace(/\/+$/, '')}/api/assets/${immichAssetId}/original`;
      const immichRes = await fetch(immichOriginalUrl, {
        headers: getImmichHeaders(),
      });
      if (immichRes.ok && immichRes.body) {
        res.setHeader('Content-Type', immichRes.headers.get('content-type') || 'image/jpeg');
        res.setHeader('Content-Disposition', `inline; filename="photo_${immichAssetId}.jpg"`);
        const arrayBuffer = await immichRes.arrayBuffer();
        return res.send(Buffer.from(arrayBuffer));
      }
    } catch (err) {
      console.error('[Moondyne Sync Server] Immich original proxy error:', err);
    }
  }

  res.status(404).json({ error: 'Original asset not found' });
});

// Delete photo
app.delete('/api/photos/asset/:id', authMiddleware, async (req: Request, res: Response) => {
  const { id } = req.params;
  const nowIso = new Date().toISOString();

  let immichAssetId: string | null = null;
  if (id.startsWith('immich_')) {
    immichAssetId = id.replace('immich_', '');
  }
  const photo = store.photos.get(id);
  if (photo?.immichAssetId) {
    immichAssetId = photo.immichAssetId;
  }

  if (immichAssetId && immichConfig.apiKey) {
    try {
      await fetch(`${immichConfig.immichUrl.replace(/\/+$/, '')}/api/assets`, {
        method: 'DELETE',
        headers: {
          'Content-Type': 'application/json',
          ...getImmichHeaders(),
        },
        body: JSON.stringify({ ids: [immichAssetId] }),
      });
    } catch (_) {}
  }

  deleteRecord('photos', id, nowIso);
  saveStore();

  broadcast({
    event: 'DELTA_UPDATE',
    deletedTable: 'photos',
    deletedId: id,
    timestamp: nowIso,
  });

  res.json({ success: true, id });
});

// Immich Configuration Endpoint: View current status
app.get('/api/photos/config', authMiddleware, async (req: Request, res: Response) => {
  let connectionStatus = 'disconnected';
  let serverVersion = null;

  try {
    const vRes = await fetch(`${immichConfig.immichUrl.replace(/\/+$/, '')}/api/server/version`, {
      signal: AbortSignal.timeout(3000),
    });
    if (vRes.ok) {
      connectionStatus = 'connected';
      serverVersion = await vRes.json();
    }
  } catch (_) {
    connectionStatus = 'unreachable';
  }

  res.json({
    immichUrl: immichConfig.immichUrl,
    hasApiKey: Boolean(immichConfig.apiKey),
    userEmail: immichConfig.userEmail || null,
    connectionStatus,
    serverVersion,
    totalLocalPhotos: store.photos.size,
    totalImmichAssets: immichAssetsCache.length,
  });
});

// Set Immich config directly
app.post('/api/photos/config', authMiddleware, async (req: Request, res: Response) => {
  const { immichUrl, apiKey, userEmail } = req.body;
  if (immichUrl) {
    immichConfig.immichUrl = immichUrl.trim();
  }
  if (typeof apiKey === 'string') {
    immichConfig.apiKey = apiKey.trim();
  }
  if (typeof userEmail === 'string') {
    immichConfig.userEmail = userEmail.trim();
  }
  saveImmichConfig();

  if (immichConfig.apiKey) {
    syncImmichLibrary();
  }

  res.json({
    success: true,
    immichUrl: immichConfig.immichUrl,
    hasApiKey: Boolean(immichConfig.apiKey),
    userEmail: immichConfig.userEmail || null,
  });
});

// ==================== WEBSOCKET SERVER ====================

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
  console.log(`[Moondyne Sync Server] Photos directory: ${PHOTOS_DIR}`);
});
