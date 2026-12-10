# Moondyne BandHQ 2.0 - System Architecture & Live File Map

## Executive Summary
Robust, lightweight, offline-first mobile application built for Western Australian rock band **Moondyne** on Android & iOS.
- **Framework**: Flutter 3.44.9 (pinned with FVM)
- **State Management**: Riverpod (Notifier & StreamProvider architecture)
- **Database**: Drift with SQLCipher encrypted SQLite (`PRAGMA key`)
- **Key Storage**: `flutter_secure_storage` for hardware-backed DB keys & Gemini credentials
- **Local Alerts**: `flutter_local_notifications` for gig call times, draft approvals, and task alerts
- **Multimodal AI / OCR & Drafting**: Google Gemini 2.0 Flash (`google_generative_ai`) with automated 1.5 Flash fallback for camera setlist OCR, contextual email auto-drafting, and automated ATO Tax Invoice generation
- **Band Cloud Sync**: Bi-directional delta sync engine + WebSocket broadcast with Oracle VM sync hub (`http://152.67.103.169:3001`)
- **Git Repository**: `https://github.com/Resistnz/moondyne-app.git` (main)
- **Automatic Turn-End Git Push**: When completing any turn or task with changes, automatically stage all modified files (`git add .`), commit with a concise descriptive message, and push to `origin main`.

---

## Workspace File Map

### Mobile Application (`/lib`)
- [lib/main.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/main.dart) - Application entry point, Riverpod `ProviderScope`, system dark styling, background data bootstrap.
- [lib/core/constants/app_colors.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/core/constants/app_colors.dart) - Curated Moondyne dark rock stage palette (`AppColors`).
- [lib/core/constants/app_constants.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/core/constants/app_constants.dart) - Configuration, server URL defaults, storage keys, notification channel IDs (`AppConstants`).
- [lib/core/database/tables.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/core/database/tables.dart) - Drift SQLite schemas: `Songs`, `Gigs`, `GigSetlists`, `Finances`, `Tasks`, `Emails`, `BandMembers`, `SyncQueue`.
- [lib/core/database/app_database.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/core/database/app_database.dart) - `AppDatabase` with SQLCipher native encrypted connection factory (`PRAGMA key`) and initial band member seed.
- [lib/core/database/initial_moondyne_data.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/core/database/initial_moondyne_data.dart) - Historical BandHQ dataset: 29 repertoire songs, 16 gigs, 67 setlist songs, 17 financial transactions, 7 tasks.
- [lib/core/security/secure_storage_service.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/core/security/secure_storage_service.dart) - Hardware-backed keystore manager (`SecureStorageService`) for AES-256 DB key, Gemini API token, and persistent ABN/invoice settings.
- [lib/core/notifications/notification_service.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/core/notifications/notification_service.dart) - `NotificationService` handling high-priority alerts for gigs, tasks, and interactive AI email draft review.
- [lib/core/theme/app_theme.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/core/theme/app_theme.dart) - Material 3 dark stage theme (`AppTheme`).
- [lib/core/providers/core_providers.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/core/providers/core_providers.dart) - Providers for `secureStorageProvider`, `notificationServiceProvider`, and encrypted `databaseProvider`.
- [lib/core/providers/feature_providers.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/core/providers/feature_providers.dart) - Central dependency injection and reactive stream providers for all band features.
- [lib/features/home/presentation/main_scaffold.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/home/presentation/main_scaffold.dart) - Root scaffold with modern bottom navigation bar and navigation drawer.
- [lib/features/dashboard/presentation/dashboard_screen.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/dashboard/presentation/dashboard_screen.dart) - Home dashboard: next gig countdown, AI draft alert banners, quick action grid, financial summary, active tasks.
- [lib/features/songs/data/song_repository.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/songs/data/song_repository.dart) - Repertoire repository (`SongRepository`) with fuzzy title matching for OCR, cover/original tagging, and Moondyne initial catalog seeder.
- [lib/features/songs/presentation/song_list_screen.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/songs/presentation/song_list_screen.dart) - Catalog browser with live search, original/cover chips, tempo/key badges.
- [lib/features/songs/presentation/song_edit_dialog.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/songs/presentation/song_edit_dialog.dart) - Song creation & editing dialog (`SongEditDialog`).
- [lib/features/gigs/data/gig_repository.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/gigs/data/gig_repository.dart) - Gigs data layer (`GigRepository`) with call time tracking, setlist binding, and Moondyne venue schedule seeder.
- [lib/features/gigs/presentation/gig_list_screen.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/gigs/presentation/gig_list_screen.dart) - Gigs timeline with upcoming vs past tabs (`GigListScreen`).
- [lib/features/gigs/presentation/gig_detail_screen.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/gigs/presentation/gig_detail_screen.dart) - Gig detail screen (`GigDetailScreen`) with venue information, call times, ordered setlist viewer, and 1-tap invoice creation.
- [lib/features/gigs/presentation/gig_edit_dialog.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/gigs/presentation/gig_edit_dialog.dart) - Booking dialog (`GigEditDialog`) with Google Calendar sync toggle.
- [lib/features/setlist_ocr/services/setlist_ocr_service.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/setlist_ocr/services/setlist_ocr_service.dart) - Multimodal Gemini 2.0 Flash OCR service (`SetlistOcrService`) extracting songs from photos and matching against catalog.
- [lib/features/setlist_ocr/presentation/setlist_scanner_screen.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/setlist_ocr/presentation/setlist_scanner_screen.dart) - Camera/gallery scanner (`SetlistScannerScreen`) with drag-and-drop song reordering and 1-tap gig linking.
- [lib/features/finances/data/finance_repository.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/finances/data/finance_repository.dart) - Financial ledger (`FinanceRepository`) with income/expense calculations, invoice status tracking, and Moondyne initial ledger seeder.
- [lib/features/finances/services/invoice_pdf_service.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/finances/services/invoice_pdf_service.dart) - ATO-compliant Tax Invoice PDF generator (`InvoicePdfService`) with custom styling, line items, EFT banking instructions, and 1-tap native sharing.
- [lib/features/finances/presentation/invoice_generate_dialog.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/finances/presentation/invoice_generate_dialog.dart) - Material 3 invoice generation dialog (`InvoiceGenerateDialog`) with autoincrementing invoice numbers and persistent ABN settings.
- [lib/features/finances/presentation/finance_screen.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/finances/presentation/finance_screen.dart) - Financial treasury dashboard (`FinanceScreen`) with balance card, invoice tracker, and PDF generator.
- [lib/features/finances/presentation/finance_entry_dialog.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/finances/presentation/finance_entry_dialog.dart) - Transaction & invoice logger (`FinanceEntryDialog`).
- [lib/features/tasks/data/task_repository.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/tasks/data/task_repository.dart) - Band task repository (`TaskRepository`) with member assignments, priority levels, and initial task seeds.
- [lib/features/tasks/presentation/task_board_screen.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/tasks/presentation/task_board_screen.dart) - Unified Band Hub (`TaskBoardScreen`) combining Kanban task tracker with high/urgent priority visual styling and band member roster.
- [lib/features/tasks/presentation/task_edit_dialog.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/tasks/presentation/task_edit_dialog.dart) - Task assignment dialog (`TaskEditDialog`) with delete support.
- [lib/features/auth_members/presentation/member_edit_dialog.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/auth_members/presentation/member_edit_dialog.dart) - Band member roster management (`MemberEditDialog`) for adding/editing roles, contacts, and avatar colors.
- [lib/features/emails/services/email_draft_ai_service.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/emails/services/email_draft_ai_service.dart) - Contextual Gemini Flash auto-draft generator (`EmailDraftAiService`) with live calendar conflict inspection and automated tax invoice preparation.
- [lib/features/emails/services/gmail_service.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/emails/services/gmail_service.dart) - Google OAuth 2.0 Gmail integration (`GmailService`) reading inbox, triggering auto-drafting & notifications, and sending replies.
- [lib/features/emails/presentation/email_inbox_screen.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/emails/presentation/email_inbox_screen.dart) - Band Gmail inbox (`EmailInboxScreen`) with Google Sign-In bar and AI draft badges.
- [lib/features/emails/presentation/email_draft_sheet.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/emails/presentation/email_draft_sheet.dart) - Modal sheet (`EmailDraftSheet`) for inspecting, editing, regenerating, and confirming sending AI drafted replies.
- [lib/features/calendar/services/google_calendar_service.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/calendar/services/google_calendar_service.dart) - Google Calendar 2-way sync service (`GoogleCalendarService`).
- [lib/features/sync/services/sync_service.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/sync/services/sync_service.dart) - Bi-directional delta sync engine (`SyncService`) with WebSocket live updates and offline queue.
- [lib/features/photos/data/photo_repository.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/photos/data/photo_repository.dart) - Band photo repository (`PhotoRepository`) with Immich v2.7.5 multi-engine parallel search (CLIP AI for items, facial recognition for band members, venue tags), uncapped library pagination, date-safe hierarchy parsing, and zero-bloat 1440p preview caching.
- [lib/features/photos/presentation/photo_gallery_screen.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/photos/presentation/photo_gallery_screen.dart) - Photo Vault gallery with instant search, 500-item feed, responsive grid, and Android 3-button system navigation bar Safe Area compliance.
- [lib/features/photos/presentation/photo_viewer_screen.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/photos/presentation/photo_viewer_screen.dart) - Fullscreen high-resolution photo viewer with pinch-to-zoom and 1-tap social sharing.
- [lib/features/photos/presentation/photo_upload_sheet.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/photos/presentation/photo_upload_sheet.dart) - Frictionless multi-photo upload sheet with auto-gig tagging and uploader selection.
- [lib/features/settings/presentation/settings_screen.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/lib/features/settings/presentation/settings_screen.dart) - Settings screen (`SettingsScreen`) for configuring Gemini API key, Oracle VM sync credentials, Immich Photo Vault, and Google Sign-In.

### Oracle VM Companion Sync Server (`/server`)
- [server/package.json](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/server/package.json) - Express, ws, TypeScript dependencies.
- [server/tsconfig.json](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/server/tsconfig.json) - TypeScript compiler options.
- [server/src/server.ts](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/server/src/server.ts) - Node.js REST (`/api/sync/push`, `/api/sync/pull`, `/api/photos/feed`, `/api/health`) and WebSocket live broadcaster (`/ws`).
- [server/dist/server.js](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/server/dist/server.js) - Compiled production JavaScript server.
- [server/Dockerfile](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/server/Dockerfile) - Multi-stage container build.
- [server/docker-compose.yml](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/server/docker-compose.yml) - 1-command deployment for Oracle VM on port 3001.

### CI/CD & Automation
- [.github/workflows/build-apk.yml](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/.github/workflows/build-apk.yml) - GitHub Actions workflow building release Android APK and unsigned iOS IPA and publishing a GitHub Release on every push to `main`.

### Documentation & Verification
- [docs/SETUP_GUIDE.md](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/docs/SETUP_GUIDE.md) - Detailed deployment guide, LLM architecture, Google Cloud Console setup, Immich endpoints, and Oracle VM instructions.
- [test/widget_test.dart](file:///c:/Users/tobyf/Documents/Programming/Band%20Management%202.0/test/widget_test.dart) - Automated widget test verifying `MoondyneBandApp` with Riverpod `ProviderScope`.

---

## Active Operational Reference (Resume State)

### 1. Photo Vault & Immich 2.7.5 Setup
- **Server**: `http://152.67.103.169:2283` (version 2.7.5, NestJS). Ingests band's master Google Drive archive directly.
- **Search Pipeline**:
  - `POST /api/search/smart` (`query`, `size: 500`) handles visual items ("drum", "guitar", "bass", "crowd").
  - `GET /api/people?withHidden=true` + `POST /api/search/metadata` (`personIds`) handles band member names ("Taya", "Toby", "Zeke", "Rhys", "Ewen").
  - `GET /api/tags` + `POST /api/search/metadata` (`tagIds`) handles Immich tags.
  - `POST /api/search/metadata` (`originalFileName`, `description`, `city`, `size: 1000`) handles text metadata (*uses `size`, not `take`*).
  - Matches are registered in `explicitSearchMatchIds` to bypass secondary client filename filtering.
- **Pagination & Caching**: Multi-page loop pulls up to 10,000 photos. 1440p previews stream into a 150MB volatile temp directory with FIFO eviction to prevent device storage exhaustion.

### 2. ATO Tax Invoice System
- **Generation**: Native on-device PDF rendering via `InvoicePdfService` (`pdf` + `printing`).
- **Keys in `flutter_secure_storage`**: `band_name`, `band_abn`, `invoice_prefix`, `last_invoice_number`, `band_bank_account_name`, `band_bsb`, `band_account_number`, `invoice_payment_terms_days`.
- **Autoincrement**: Every generated invoice increments `last_invoice_number` and saves the updated counter.
- **Access Points**:
  - `GigDetailScreen`: 1-tap "Generate Invoice" pre-populated with gig venue, fee, and date.
  - `FinanceScreen`: Direct generation dialog and invoice history ledger.
  - `EmailDraftAiService`: Auto-prepares PDF invoice, logs transaction to Drift `FinancesTable`, and attaches payment instructions to drafted email reply upon receiving venue invoice inquiries.

### 3. Oracle VM Companion Server (`/server`)
- Host: `152.67.103.169:3001` (managed via PM2).
- Update command:
  ```bash
  ssh ubuntu@152.67.103.169
  cd ~/moondyne-sync-server
  git pull origin main
  npm run build
  pm2 restart moondyne-sync
  ```
- Graceful degradation: Mobile app queries Companion Server first, then falls back directly to Immich (`:2283`), then local Drift SQLite cache.

### 4. Build & Test Health
- `fvm flutter analyze`: Clean (0 issues).
- `fvm flutter test`: 9/9 unit and widget tests passing.
- GitHub Actions CI: Automated release APK compilation on every push to `origin main`.
