# Moondyne BandHQ 2.0 - Antigravity Agent Context

See [AGENTS.md](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/.agents/AGENTS.md) for the complete file map and architecture.
See [docs/SETUP_GUIDE.md](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/docs/SETUP_GUIDE.md) for Oracle VM server deployment and Google OAuth / Gemini configuration.

## Core Directives
- **Band**: Moondyne (Rock original & cover band, Western Australia)
- **App Name**: Moondyne BandHQ
- **Framework**: Flutter 3.44.9 (pinned with FVM)
- **State**: Flutter Riverpod
- **Database**: Drift + SQLCipher (encrypted SQLite with AES-256 PRAGMA key)
- **Key Storage**: `flutter_secure_storage`
- **Notifications**: `flutter_local_notifications`
- **Multimodal AI**: Google Gemini 1.5/2.0 Flash (`google_generative_ai`) for setlist OCR & contextual email auto-invoicing
- **Photo Vault**: Immich server (`http://152.67.103.169:2283` v2.7.5) with Google Drive mount, multi-engine parallel search (CLIP AI for items, facial recognition for band members, venue tags), and zero-bloat 1440p preview streaming
- **Invoicing**: ATO-compliant Tax Invoice PDF generation with persistent settings & autoincrementing numbering
- **Central Sync Server**: Node.js & TypeScript sync hub in `/server` on port 3001 (`http://152.67.103.169:3001`)
- **Repository**: `https://github.com/Resistnz/moondyne-app.git`
- **Automatic Git Push**: Upon completing any turn or task with changes, automatically stage all modified files, create a descriptive commit, and push up to `origin main`.
