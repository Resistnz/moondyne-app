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

## 3. LLM Strategy: Gemini 2.0 Flash OCR, Email Drafting & Auto-Invoicing

### Where LLM Keys & Credentials Live
- **Mobile Devices**: Google Gemini API key is stored in the device's hardware-backed keystore using `flutter_secure_storage` (Android Keystore / iOS Keychain) under the key `moondyne_gemini_api_key`.
- **Management UI**: Enter or update the API key anytime inside the app under **Settings -> Google Gemini AI (OCR & Email Invoices)**.
- **Security**: The key is stored encrypted with AES-256 and never transmitted to third parties or saved to git.
- **Model Selection**: Defaults to the newest **`gemini-2.0-flash`** (Google's flagship ultra-fast multimodal model). If quota or regional restrictions are ever encountered, the app automatically falls back to `gemini-1.5-flash`. Because requests are infrequent (~once a week for gig invoices and setlists), usage stays well within Google's free tier.

### A. Handwritten Setlist Photo OCR
- **Model**: `gemini-2.0-flash` (with automated fallback to `gemini-1.5-flash`)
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

### B. Automated Incoming Email Tax Invoice Generation
When venue managers or clients email requesting an invoice:
1. **Intake & Intent Detection**: `GmailService` scans incoming emails and `EmailDraftAiService` classifies the intent (`EmailActionType.invoiceRequest`), extracting venue name and fee amounts.
2. **Headless PDF Compilation**: `InvoicePdfService` automatically prepares the ATO-compliant Tax Invoice data using persistent band settings (Band Name, ABN, Bank Account, BSB, Payment Terms) and compiles the official A4 PDF Tax Invoice.
3. **Autoincrementing Counter**: `incrementInvoiceNextNumber()` automatically increments the invoice counter (e.g. `INV-0042`) so numbers are always consecutive.
4. **Financial Treasury Logging**: Automatically records the pending invoice in the Drift `finances` table with the invoice number and file path, syncing to all band members.
5. **AI Email Draft Generation**: Updates the email draft reply with the official Tax Invoice header, line items, EFT banking transfer instructions, and notes that the PDF has been generated.
6. **One-Tap Review & Send**: A local notification alerts band members. Opening `EmailDraftSheet` displays the green "Tax Invoice Ready" badge, enabling instant PDF sharing or 1-tap email sending via Gmail API.

### C. Contextual Email Auto-Drafting & Stage Plots
- **Stage Plot Requests**: Automatically drafts a reply with Moondyne's 4-piece rock setup, channel patch list, monitor mix requests, and links to the high-res stage plot PDF.
- **Booking Inquiries**: Creates an urgent task on the band task board and generates a personalized acknowledgment without canned commitments.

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

#### Updating the Server on Oracle VM
To pull and apply the latest companion server changes on the live Oracle VM:
```bash
ssh -i <your_key>.key ubuntu@152.67.103.169
cd ~/moondyne-sync-server
git pull origin main
npm run build
pm2 restart moondyne-sync
```

### Endpoints
- `GET /api/health`: Health status & connected WebSocket client count
- `POST /api/sync/push`: Push pending tasks, gigs, songs, finances, and photos from phone
- `GET /api/sync/pull?since={ISO}`: Pull remote updates from other band members
- `WS /ws?token=moondyne2026`: Live WebSocket channel broadcasting delta events
- `POST /api/photos/upload`: Multi-file high-res stage photo upload with auto-tagging (`#gig:id`, `#venue:name`, `#by:uploader`) and Immich sync
- `GET /api/photos/feed`: Searchable photo feed (`?gigId=...&venue=...&search=...`) with direct streaming URLs
- `GET /api/photos/asset/:id/thumbnail`: Cached thumbnail proxy
- `GET /api/photos/asset/:id/original`: Pristine full-resolution download for social media posting

### Immich Photo Vault & Google Drive Architecture
- **Primary Catalog**: The Immich server (`http://152.67.103.169:2283`) is the single source of truth for the Moondyne photo vault, running Immich v2.7.5 (NestJS).
- **Google Drive Ingestion**: The Immich server mounts and ingests the band's master Google Drive archive directly on the host server.
- **Key Capabilities**: Immich provides:
  - **AI Facial Recognition**: Automatic clustering of band members across hundreds of gig photos.
  - **CLIP Smart Search**: Neural visual recognition for instruments and items (e.g., "drum", "guitar", "bass", "microphone", "stage", "crowd").
  - **Metadata & Smart Tagging**: Tagging by venue (`#venue:mojo`), gig ID (`#gig:123`), date, and uploader.
  - **Optimized Previews**: Immich generates lightweight 1440p previews (`size=preview`) that allow instant crisp viewing on mobile devices without pulling 20MB raw files.
- **Multi-Engine Search Implementation (`PhotoRepository`)**:
  - Resolves queries across 4 Immich endpoints in parallel:
    1. **CLIP Smart Search** (`POST /api/search/smart` with `{ query: q, size: 500, withExif: true }`): Searches visual content for objects and instruments.
    2. **People / Facial Recognition** (`GET /api/people?withHidden=true` -> `POST /api/search/metadata` with `{ personIds: [...] }`): Matches names (e.g. "Taya", "Toby", "Zeke", "Rhys", "Ewen").
    3. **Immich Tags** (`GET /api/tags` -> `POST /api/search/metadata` with `{ tagIds: [...] }`): Matches custom tag labels.
    4. **Metadata Search** (`POST /api/search/metadata` with `originalFileName`, `description`, `city` using `size: 1000`): Searches file and location metadata. *Note: Immich 2.7.5 rejects `take`, requiring `size`.*
  - **Direct Match Bypass (`explicitSearchMatchIds`)**: AI and facial recognition hits often have generic filenames (e.g., `IMG_0412.jpg`). The repository tracks matches from dedicated engines and attaches the search tokens to `extraTags` so client-side filters never discard them.
  - **Uncapped Pagination**: Full library sync uses a multi-page loop (`page: 1..10`, `size: 1000`) pulling the complete library instead of being capped at default limits.
  - **Date-Safe Venue Hierarchy**: When Google Drive folders are organized as `Venue Name/YYYY-MM-DD/photo.jpg`, the parser detects the date pattern and climbs to the parent folder name for the venue label.
- **Zero-Bloat Mobile Cache**: Mobile devices stream thumbnails for the grid and 1440p previews for viewing, stored in an OS-reclaimable volatile temp directory (`moondyne_temp_photos`) bounded to a maximum of 150MB with automatic FIFO pruning.
- **Fallback Chain**: The mobile app queries:
  1. Companion Server (`http://152.67.103.169:3001/api/photos/feed`)
  2. Direct Immich Server (`http://152.67.103.169:2283`)
  3. Offline SQLite Cache (Drift database)
  This ensures the app functions seamlessly regardless of whether the companion server has received the latest build.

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

---

## 7. Internal iOS Installation (No App Store / Free Apple ID)

Each release on GitHub publishes `moondyne-band-ios-unsigned.ipa` alongside `app-release.apk`. Band members can install the `.ipa` on an iPhone/iPad using a **free Apple ID** (no \$99/year Apple Developer account required):

- **SideStore** (recommended — refreshes on-device over Wi-Fi without needing a PC after setup)
- **AltStore** (via AltServer on Windows/macOS)
- **Sideloadly** (direct install from Windows/macOS using a free Apple ID)

> Note: Apps signed with a free Apple ID expire after 7 days and are refreshed automatically by SideStore/AltStore (or re-installed via Sideloadly) without losing app data.
