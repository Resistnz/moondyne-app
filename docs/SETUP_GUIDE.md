# Moondyne BandHQ 2.0 - Complete Setup & Architecture Guide

## 1. System Overview
Moondyne BandHQ is an offline-first mobile application (Android & iOS) designed specifically for Western Australian rock band **Moondyne**.
It manages song repertoire, gigs, handwritten setlist scanning via Multimodal LLM OCR, Gmail inquiry intake with AI auto-draft reply confirmation, Google Calendar synchronization, multi-member task tracking, and band finance/invoice accounting.

---

## 2. Tech Stack & Dependencies
| Layer | Technology | Role |
| :--- | :--- | :--- |
| **Framework** | Flutter 3.44.9 (pinned with FVM) | Cross-platform lightweight native execution (Android/iOS) |
| **State Management** | Flutter Riverpod 2.6+ | Reactive stores, asynchronous streams, dependency injection |
| **Database** | Drift + SQLCipher | AES-256 encrypted SQLite database with PRAGMA key |
| **Secure Key Store**| `flutter_secure_storage` | Hardware keystore for DB encryption key & Gemini API tokens |
| **Local Alerts** | `flutter_local_notifications` + `timezone` | High-priority draft review notifications, gig call-time alerts |
| **Multimodal LLM** | Google Gemini 1.5/2.0 Flash (`google_generative_ai` SDK) | Handwritten setlist OCR extraction & context-aware email drafting |
| **Google Suite** | `google_sign_in` + `googleapis` | Gmail API (`gmail.modify`) & Google Calendar API (`calendar.events`) |
| **Sync Engine** | Custom Delta Client + WebSocket | Bi-directional offline-first sync with Oracle VM sync hub |

---

## 3. LLM Strategy: Handwritten Setlist OCR & Email Auto-Drafting

### A. Handwritten Setlist Photo OCR
- **Model**: `gemini-1.5-flash` (or `gemini-2.0-flash-exp`)
- **Input**: Raw JPEG image bytes captured via phone camera or picked from gallery.
- **System Prompt**: Enforces structured JSON output without markdown quotes:
  ```json
  [
    {
      "order": 1,
      "title": "Song Title",
      "notes": "Handwritten notes e.g. 'Drop D', 'Encore'",
      "rawText": "Exact transcription"
    }
  ]
  ```
- **Fuzzy Catalog Matching**: The app cross-references extracted titles against the local Drift `Songs` table using `SongRepository.findSongByFuzzyTitle()`. Matched titles display a verified badge, auto-link to repertoire metadata, and increment `timesPlayed`.
- **Review Workflow**: Interactive drag-and-drop reordering allows band members to fix titles, add missing tunes, and 1-tap save the setlist directly to an upcoming or past gig.

### B. Contextual Email Auto-Drafting
- **Trigger**: When Gmail sync detects a new inquiry email, `EmailDraftAiService` runs.
- **Context Injection**: Injects band parameters:
  - Band Identity: Moondyne (Original/Rock Cover band, Perth/Fremantle WA)
  - Key Contacts: Toby & band
  - Standard Performance Fees: $500–$1,200
  - Live Calendar Check: Automatically inspects upcoming gig dates in `GigRepository` to verify availability.
- **Safety Mechanism**: The draft is saved in Drift with `draftStatus: 'pending_review'`.
- **User Alert**: Triggers a local notification: `"AI Draft Ready for Review - Tap to review & send"`.
- **Approval Sheet**: Opens `EmailDraftSheet` displaying the original message and editable draft. The user can tweak, regenerate, or 1-tap send via the Gmail API.

---

## 4. Oracle VM Companion Sync Server Setup

The companion server coordinates real-time synchronization between band members' phones.
- **Location**: `http://152.67.103.169:3001` (running alongside BandHQ web on port 3000)
- **Authentication**: Bearer token `moondyne2026`

### Deployment on Oracle VM
#### Option 1: Docker Compose (Recommended)
```bash
# 1. SSH into the Oracle VM
ssh -i <your_key>.key ubuntu@152.67.103.169

# 2. Copy the /server directory to the VM
scp -r ./server ubuntu@152.67.103.169:~/moondyne-sync-server

# 3. Start the service
cd ~/moondyne-sync-server
docker compose up -d --build

# 4. Verify local status
curl http://localhost:3001/api/health

# 5. Open TCP Port 3001 in Oracle Cloud Infrastructure (OCI)
# In Oracle Cloud Console:
# Networking -> Virtual Cloud Networks -> your VCN -> Security Lists -> Default Security List -> Add Ingress Rules
# - Stateless: No
# - Source Type: CIDR
# - Source CIDR: 0.0.0.0/0
# - IP Protocol: TCP
# - Destination Port Range: 3001
# - Description: Moondyne Sync Hub Port
```

#### Option 2: PM2 (Node.js direct)
```bash
cd ~/moondyne-sync-server
npm install
npm run build
pm2 start dist/server.js --name "moondyne-sync"
pm2 save
```

### Endpoints
- `GET /api/health`: Health status & connected WebSocket client count
- `POST /api/sync/push`: Push pending tasks, gigs, songs, finances, and photos from phone
- `GET /api/sync/pull?since={ISO}`: Pull remote updates from other band members
- `WS /ws?token=moondyne2026`: Live WebSocket channel broadcasting delta events
- `POST /api/photos/upload`: Multi-file high-res stage photo upload with auto-tagging (`#gig:id`, `#venue:name`, `#by:uploader`) and Immich sync
- `GET /api/photos/feed`: Searchable photo feed (`?gigId=...&venue=...&search=...`)
- `GET /api/photos/asset/:id/thumbnail`: Cached thumbnail proxy
- `GET /api/photos/asset/:id/original`: Pristine full-resolution download for social media posting
- `GET /api/photos/config` & `POST /api/photos/config`: Immich server connection and API key management

---

## 5. Google OAuth 2.0 Setup (Gmail & Calendar)

To authorize live Gmail and Calendar access:
1. Open [Google Cloud Console](https://console.cloud.google.com/).
2. Create project `Moondyne BandHQ`.
3. Enable APIs:
   - **Gmail API**
   - **Google Calendar API**
4. Configure OAuth Consent Screen:
   - User Type: External (or internal workspace)
   - Scopes:
     - `https://www.googleapis.com/auth/gmail.modify`
     - `https://www.googleapis.com/auth/calendar`
5. Create Credentials:
   - **Android Client ID**: Package name `com.moondyne.moondyne_band`, add SHA-1 fingerprint (`keytool -list -v -keystore ~/.android/debug.keystore`).
   - **iOS Client ID**: Bundle identifier `com.moondyne.moondyneBand`.
6. Add `google-services.json` to `android/app/` and `GoogleService-Info.plist` to `ios/Runner/`.

---

## 6. Local Development & Verification Commands
- Pin FVM Flutter: `fvm use 3.44.9`
- Fetch dependencies: `fvm flutter pub get`
- Run Drift code generation: `fvm dart run build_runner build`
- Run Flutter analyzer: `fvm flutter analyze`
- Run local unit/widget tests: `fvm flutter test`
- Run on connected device/emulator: `fvm flutter run`
