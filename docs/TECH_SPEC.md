# Tech Spec: FieldQuote (`fieldquote_pro_mvp`)

**Product:** FieldQuote — Commercial Service Pro CRM, Field Schedule & Instant PDF Quote MVP  
**Architecture:** Feature-First Clean Architecture + 100% `flutter_bloc` + Dart 3 (`^3.14.0`)  
**Theme:** Daylight Architectural Paper (Light Theme)  
**Companion SRS:** [docs/SRS.md](SRS.md)  
**Author:** Tobías Gutiérrez — Mobile Software Engineer  
- GitHub: https://github.com/TobiShakur  
- LinkedIn: https://www.linkedin.com/in/tobias-gutierrez-reboredo-991084279/  
- Email: tobigutierrez26@gmail.com  

---

## 0. Summary & Mini-SRS

### 0.1 Problem Solved
Commercial and residential service contractors need one cohesive, daylight-legible workspace to manage clients, maintain a reusable pricebook, draft itemized estimates with live gross margin visibility, export real client-ready binary `%PDF-` quotes, copy WhatsApp/Email summaries, and run today's dispatch schedule with interactive checklists—without switching between spreadsheets, notes, and desktop document editors.

### 0.2 Actors & Permissions
| Actor | Access Level | Allowed Operations |
|---|---|---|
| Service Contractor (Primary) | Full local read/write | View KPIs, progress jobs & checklists, CRUD clients, CRUD catalog items, edit business profile, draft/edit/send/approve/decline quotes, schedule jobs from approved quotes, generate/preview/download PDFs, copy customer summary. |
| End Client (Recipient) | Indirect / external | Receives exported `.pdf` file and plain-text WhatsApp/Email summary (strictly excluded from internal unit costs, total cost, gross profit, and gross margin %). |
| Evaluator / Demo User | Interactive Showcase | Same interactive capabilities as Service Contractor over dynamically seeded relative data. |

### 0.3 Consolidated Functional Requirements Traceability
| Feature | SRS RFs | Primary Use Cases |
|---|---|---|
| `schedule` | RF-01..RF-06, RF-23, RF-24 | CU-01, CU-02 |
| `quotes` | RF-01, RF-07..RF-16, RF-21, RF-23, RF-24 | CU-03, CU-04, CU-05, CU-06, CU-07 |
| `clients` | RF-01, RF-17..RF-19, RF-23, RF-24 | CU-08, CU-09 |
| `catalog` | RF-01, RF-20..RF-24 | CU-10, CU-11 |

### 0.4 Key Flows & Edge Cases
- **Happy Paths:**
  1. Launch → land on `Today` with live KPIs (`Open pipeline`, `Win rate`, `Jobs today`) and 3 same-day jobs (`Scheduled`, `In progress`, `Completed`). Advance `Scheduled` → `In progress`, expand site notes, toggle checklist item.
  2. Switch to `Quotes` → filter by `Sent` / `Approved` → open `New Quote` → pick client, insert Pricebook item, adjust discount/tax → watch live margin update → `Save Draft` → `Send` → `Preview PDF` → `Download PDF` (`.pdf` Blob download on Web) → `Copy Summary`.
  3. On an `Approved` quote (`FQ-2043`), tap `Schedule Job` → linked job immediately appears on `Today` and increments `Jobs Today` / upcoming count.
  4. Switch to `Clients` → search/filter `Commercial` → add validated client → inspect lifetime billed updates immediately when a quote for that client is approved.
  5. Switch to `Catalog` → add unique SKU item → update `Business Profile` license & tax rate → immediately reflected inside new drafts, preview sheets, summaries, and newly generated PDFs.
- **Edge Cases:**
  - Empty quote items, discount outside `0–100`, tax outside `0–50`, quantity `<= 0`, negative price/cost, missing client.
  - Illegal quote transitions (`Draft` → `Approved`, `Declined` → `Approved`, editing non-`Draft` quote, double-scheduling already scheduled quote).
  - Illegal job transitions (`Completed` → `InProgress`, `Scheduled` → `Completed`).
  - Win rate with zero decided quotes (`0%`, no `NaN`/division by zero).
  - Duplicate client email (case-insensitive) or malformed email.
  - Duplicate catalog SKU (case-insensitive) or deleting a catalog item referenced by past quotes (snapshots protect historical quotes).
  - Non-Web PDF download target (graceful `PdfDownloadUnsupported` snackbar, preview stays intact).
  - Narrow mobile (`< 900px`) vs wide desktop showcase (`>= 900px`) overlay containment.

### 0.5 Out of Scope
Cloud backend/auth, live payment capture, outbound SMS/email API sending, GPS routing, digital canvas signatures, multi-currency, multi-language localization, recurring contracts.

---

## 1. Exact File Map & Package Configuration

### 1.1 Required `pubspec.yaml` Changes (Implementation Phase)
```yaml
dependencies:
  flutter:
    sdk: flutter
  material_ui: ^1.1.0
  cupertino_icons: ^1.0.8
  flutter_bloc: ^9.1.0        # Or latest compatible ^9.x / ^8.x for Dart 3.14
  equatable: ^2.0.7
  intl: ^0.20.2
  pdf: ^3.11.3
  meta: ^1.16.0
  web: ^1.1.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  bloc_test: ^10.0.0
  mocktail: ^1.0.4

flutter:
  uses-material-design: true
  fonts:
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Regular.ttf
          weight: 400
        - asset: assets/fonts/Inter-Medium.ttf
          weight: 500
        - asset: assets/fonts/Inter-SemiBold.ttf
          weight: 600
    - family: JetBrainsMono
      fonts:
        - asset: assets/fonts/JetBrainsMono-Regular.ttf
          weight: 400
        - asset: assets/fonts/JetBrainsMono-Medium.ttf
          weight: 500
```
*(Note: The 5 TTF font files already exist under `assets/fonts/` in the repository. Verify `bloc` direct import vs transitive export from `flutter_bloc`; add `bloc: ^9.0.0` explicitly if `depend_on_referenced_packages` is enabled.)*

### 1.2 Exact Folder & File Tree (`lib/` and `test/`)
```text
lib/
├── main.dart                                           # Entrypoint, ensureSemantics() on web, DI bootstrap, post-frame app-ready event
├── app.dart                                            # MaterialApp, FieldQuoteTheme, DesktopShowcaseWrapper, MultiRepositoryProvider + MultiBlocProvider
├── core/
│   ├── theme/
│   │   ├── app_colors.dart                             # Daylight Architectural Paper hex constants + contrast-verified status pairs
│   │   ├── app_typography.dart                         # Inter & JetBrains Mono TextTheme + tabularFigures helpers
│   │   └── app_theme.dart                              # Light ThemeData (Material 3, flat hairlines, 0 elevation sheets/cards)
│   ├── errors/
│   │   └── fieldquote_error.dart                       # abstract interface class FieldQuoteError (dialogTitle, dialogText)
│   ├── utils/
│   │   ├── currency_formatter.dart                     # intl USD formatting helpers + integer-cent rounding helpers
│   │   ├── date_formatter.dart                         # Relative labels (Today, Tomorrow, MMM d), time formatting, same-day check
│   │   └── filename_sanitizer.dart                     # Safe .pdf filename generator
│   ├── data/
│   │   ├── data_change_event.dart                      # enum DataChangeEvent (quotes, jobs, clients, catalog, profile)
│   │   ├── fieldquote_store.dart                       # Shared singleton reactive in-memory store w/ broadcast Stream<DataChangeEvent>
│   │   └── fieldquote_seed_data.dart                   # Dynamic relative seed generator using injected DateTime Function() clock
│   ├── platform/
│   │   ├── app_ready_notifier.dart                     # Conditional export
│   │   ├── app_ready_notifier_stub.dart                # No-op for VM/mobile/tests
│   │   ├── app_ready_notifier_web.dart                 # package:web CustomEvent('app-ready') + #initial-loader fadeout
│   │   ├── pdf_downloader.dart                         # Conditional export + PdfDownloadResult sealed/enum result
│   │   ├── pdf_downloader_stub.dart                    # Returns unsupported on VM/mobile/tests
│   │   └── pdf_downloader_web.dart                     # package:web Blob + URL.createObjectURL + anchor download + revokeObjectURL
│   └── widgets/
│       ├── desktop_showcase_wrapper.dart               # >=900px sidebar (390-410px) + 390x844 bezel (r=44) + LayoutBuilder overlay containment
│       ├── app_shell_screen.dart                       # IndexedStack (4 tabs) + flat architectural bottom NavigationBar
│       ├── status_badge.dart                           # Semantic hairline drafting tag (Scheduled/In progress/Completed/Draft/Sent/Approved/Declined)
│       ├── section_header.dart                         # Clean typographic section label + count + optional trailing action
│       ├── architectural_card.dart                     # #FFFFFF card with 1px #E2DFD7 border, r=12, zero drop shadow blur
│       ├── error_dialog.dart                           # Reusable AlertDialog rendering FieldQuoteError(dialogTitle, dialogText)
│       ├── empty_state_view.dart                       # Quiet typographic empty state + primary/secondary action
│       └── primary_action_button.dart                  # Workshop Teal button with inline CircularProgressIndicator loading state
│
└── features/
    ├── schedule/
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   ├── job_status.dart                     # enum JobStatus { scheduled, inProgress, completed }
    │   │   │   ├── job_checklist_item_entity.dart      # Equatable checklist item
    │   │   │   ├── job_entity.dart                     # Equatable JobEntity + getters (completedChecklistCount, isToday)
    │   │   │   └── dashboard_kpis_entity.dart          # Equatable KPI snapshot (openPipeline, sentValue, draftValue, winRatePercent, jobsToday, ...)
    │   │   ├── errors/
    │   │   │   └── schedule_error.dart                 # sealed class ScheduleError implements FieldQuoteError
    │   │   ├── repositories/
    │   │   │   └── schedule_repository.dart            # Abstract contract (fetchJobs, fetchKpis, transitionStatus, toggleChecklistItem, watchChanges)
    │   │   └── usecases/
    │   │       ├── compute_dashboard_kpis_usecase.dart # Pure Dart KPI & Win Rate math (zero div-by-zero)
    │   │       └── transition_job_status_usecase.dart  # Enforces Scheduled -> InProgress -> Completed
    │   ├── data/
    │   │   ├── models/
    │   │   │   ├── job_checklist_item_dto.dart         # fromMap / toMap w/ null fallbacks
    │   │   │   └── job_dto.dart                        # fromMap / toMap w/ ISO date parsing fallback
    │   │   └── repositories/
    │   │       └── local_schedule_repository.dart      # Reads/writes FieldQuoteStore, computes KPIs from quotes+jobs
    │   └── presentation/
    │       ├── bloc/
    │       │   ├── schedule_actions.dart               # Pure Dart sealed actions
    │       │   ├── schedule_state.dart                 # Pure Dart Equatable state + sentinel copyWith
    │       │   └── schedule_bloc.dart                  # Pure Dart Bloc + StreamSubscription cleanup in close()
    │       ├── screens/
    │       │   └── schedule_screen.dart                # KPI strip + grouped chronological timeline (Today / Upcoming / Completed)
    │       └── widgets/
    │           ├── kpi_strip_widget.dart               # 3 crisp tabular-numeral KPI tiles (zero sparklines)
    │           ├── job_timeline_card.dart              # Expandable notes, checklist toggles, status CTA, linked quote pill
    │           └── job_checklist_tile.dart             # Interactive checkbox row
    │
    ├── quotes/
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   ├── quote_status.dart                   # enum QuoteStatus { draft, sent, approved, declined }
    │   │   │   ├── quote_line_item_category.dart       # enum QuoteLineItemCategory { labor, material, equipment }
    │   │   │   ├── quote_line_item_entity.dart         # Equatable line item (unitPrice + internal unitCost)
    │   │   │   ├── quote_totals_entity.dart            # Equatable computed totals + internal margin %
    │   │   │   ├── quote_entity.dart                   # Equatable QuoteEntity + getters (isEditable, canScheduleJob, nextQuoteNumber)
    │   │   │   └── pdf_document_result.dart            # Equatable (bytes, fileName, byteSize, pageCount)
    │   │   ├── errors/
    │   │   │   └── quotes_error.dart                   # sealed class QuotesError implements FieldQuoteError
    │   │   ├── repositories/
    │   │   │   └── quotes_repository.dart              # Abstract contract (fetchQuotes, saveDraft, transitionStatus, scheduleJobFromQuote, deleteDraft, watchChanges)
    │   │   └── usecases/
    │   │       ├── calculate_quote_totals_usecase.dart # Pure Dart integer-cent subtotal/discount/tax/profit/margin math
    │   │       ├── transition_quote_status_usecase.dart# Strict state machine validator
    │   │       ├── generate_quote_pdf_usecase.dart     # Pure Dart package:pdf generator (%PDF- bytes, PdfFontBundle via PdfFontLoader, maxPages: 20)
    │   │       └── format_quote_share_summary_usecase.dart # Customer-safe plain-text summary (no cost/margin)
    │   ├── data/
    │   │   ├── models/
    │   │   │   ├── quote_line_item_dto.dart            # fromMap / toMap w/ null fallbacks
    │   │   │   └── quote_dto.dart                      # fromMap / toMap w/ null fallbacks
    │   │   └── repositories/
    │   │       └── local_quotes_repository.dart        # Reads/writes FieldQuoteStore, sequential FQ-XXXX allocation, linked Job creation
    │   └── presentation/
    │       ├── bloc/
    │       │   ├── quotes_actions.dart                 # Pure Dart actions (Load, Filter, Transition, ScheduleJob, GeneratePdf, DownloadPdf, CopySummary)
    │       │   ├── quotes_state.dart                   # Pure Dart Equatable state
    │       │   ├── quotes_bloc.dart                    # Pure Dart Bloc for pipeline, transitions, PDF & clipboard
    │       │   ├── quote_builder_actions.dart          # Pure Dart actions for draft form mutations & catalog insert
    │       │   ├── quote_builder_state.dart            # Pure Dart Equatable draft state + live QuoteTotalsEntity
    │       │   └── quote_builder_bloc.dart             # Pure Dart Bloc isolating live builder edits from pipeline list
    │       ├── screens/
    │       │   ├── quotes_screen.dart                  # Filter rail + quote cards + New Quote FAB/header CTA
    │       │   └── quote_builder_screen.dart           # Full modal builder (client picker, line items, margin card, save/preview)
    │       └── widgets/
    │           ├── quote_filter_rail.dart              # Horizontal All/Draft/Sent/Approved/Declined chip rail w/ counts
    │           ├── quote_card.dart                     # FQ-XXXX card, client, total, validity, contextual actions
    │           ├── line_item_editor_row.dart           # Category pill, qty/unit/price/cost editors, line total, delete
    │           ├── quote_totals_margin_panel.dart      # Customer totals + subtle internal-only Cost/Profit/Margin bar
    │           ├── pricebook_picker_sheet.dart         # One-tap catalog item inserter inside Quote Builder
    │           └── quote_document_preview_sheet.dart   # Paper-layout preview (zero cost/margin) + Download PDF + Copy Summary
    │
    ├── clients/
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   ├── client_segment.dart                 # enum ClientSegment { residential, commercial }
    │   │   │   ├── client_entity.dart                  # Equatable ClientEntity
    │   │   │   └── client_summary_entity.dart          # Equatable (client, lifetimeBilled, linkedQuotesCount, linkedJobsCount)
    │   │   ├── errors/
    │   │   │   └── clients_error.dart                  # sealed class ClientsError implements FieldQuoteError
    │   │   ├── repositories/
    │   │   │   └── clients_repository.dart             # Abstract contract (fetchClients, saveClient, fetchClientHistory, watchChanges)
    │   │   └── usecases/
    │   │       └── validate_client_usecase.dart        # Required fields + email regex + duplicate email check
    │   ├── data/
    │   │   ├── models/
    │   │   │   └── client_dto.dart                     # fromMap / toMap w/ null fallbacks
    │   │   └── repositories/
    │   │       └── local_clients_repository.dart       # Computes lifetimeBilled & linked counts dynamically from store
    │   └── presentation/
    │       ├── bloc/
    │       │   ├── clients_actions.dart                # Pure Dart actions (Load, Search, FilterSegment, SaveClient, ClearError)
    │       │   ├── clients_state.dart                  # Pure Dart Equatable state + filteredClients getter
    │       │   └── clients_bloc.dart                   # Pure Dart Bloc + StreamSubscription cleanup
    │       ├── screens/
    │       │   └── clients_screen.dart                 # Search bar, segment rail, client directory cards
    │       └── widgets/
    │           ├── client_card.dart                    # Segment pill, contact, address, lifetime billed, quote/job counts
    │           ├── client_form_sheet.dart              # Validated Add/Edit bottom sheet (reusable inline from Quote Builder)
    │           └── client_detail_sheet.dart            # Full profile + linked quotes & jobs + New Quote CTA
    │
    └── catalog/
        ├── domain/
        │   ├── entities/
        │   │   ├── catalog_item_entity.dart            # Equatable pricebook item + unitMarginPercent getter
        │   │   └── business_profile_entity.dart        # Equatable company header, license, tax, validity, payment terms
        │   ├── errors/
        │   │   └── catalog_error.dart                  # sealed class CatalogError implements FieldQuoteError
        │   ├── repositories/
        │   │   └── catalog_repository.dart             # Abstract contract (fetchItems, saveItem, deleteItem, fetchProfile, saveProfile, watchChanges)
        │   └── usecases/
        │       ├── validate_catalog_item_usecase.dart  # SKU uniqueness + non-empty + non-negative pricing
        │       └── validate_business_profile_usecase.dart # Company name, email, tax 0..50, validUntilDays 1..365
        ├── data/
        │   ├── models/
        │   │   ├── catalog_item_dto.dart               # fromMap / toMap w/ null fallbacks
        │   │   └── business_profile_dto.dart           # fromMap / toMap w/ null fallbacks
        │   └── repositories/
        │       └── local_catalog_repository.dart       # Reads/writes FieldQuoteStore
        └── presentation/
            ├── bloc/
            │   ├── catalog_actions.dart                # Pure Dart actions (Load, FilterCategory, Search, SaveItem, DeleteItem, SaveProfile)
            │   ├── catalog_state.dart                  # Pure Dart Equatable state + filteredItems getter
            │   └── catalog_bloc.dart                   # Pure Dart Bloc + StreamSubscription cleanup
            ├── screens/
            │   └── catalog_screen.dart                 # Segmented Pricebook | Business Profile view
            └── widgets/
                ├── catalog_item_card.dart              # SKU mono badge, price/cost/margin, Edit/Delete/Use in Quote
                ├── catalog_item_form_sheet.dart        # Add/Edit pricebook item sheet w/ live unit margin preview
                └── business_profile_form.dart          # Editable settings card w/ Save Profile inline spinner

test/
├── core/
│   └── fieldquote_store_consistency_test.dart          # Cross-repo consistency tests (client/profile/quote/job -> KPIs)
├── features/
│   ├── schedule/
│   │   ├── schedule_usecases_test.dart                 # KPI math, zero-decision win rate, job transitions
│   │   ├── schedule_dto_test.dart                      # DTO round-trip & null-safe fallback tests
│   │   └── schedule_bloc_test.dart                     # bloc_test w/ mocktail
│   ├── quotes/
│   │   ├── calculate_quote_totals_usecase_test.dart    # Integer-cent math, discount, tax, zero revenue, margin %
│   │   ├── transition_quote_status_usecase_test.dart   # Every legal/illegal transition edge case
│   │   ├── generate_quote_pdf_usecase_test.dart        # Verifies REAL %PDF- magic header, %%EOF, byte size, text tokens, no cost leak, empty-item error
│   │   ├── format_quote_share_summary_usecase_test.dart# Formatting & zero internal cost/margin leak verification
│   │   ├── quote_dto_test.dart                         # DTO round-trip & null-safe fallback tests
│   │   ├── quotes_bloc_test.dart                       # bloc_test w/ mocktail (filter, transitions, schedule job, PDF preview/download, copy summary)
│   │   └── quote_builder_bloc_test.dart                # bloc_test (add/edit/remove rows, catalog snapshot insert, validation errors, live totals)
│   ├── clients/
│   │   ├── validate_client_usecase_test.dart           # Required fields, email format, duplicate email
│   │   ├── client_dto_test.dart                        # DTO round-trip & null fallbacks
│   │   └── clients_bloc_test.dart                      # bloc_test (search, segment filter, add/edit, duplicate error)
│   └── catalog/
│       ├── catalog_usecases_test.dart                  # SKU uniqueness, pricing bounds, profile validation
│       ├── catalog_dto_test.dart                       # DTO round-trip & null fallbacks
│       └── catalog_bloc_test.dart                      # bloc_test (CRUD, category filter, profile save)
└── widget/
    ├── app_shell_smoke_test.dart                       # Full app boot, 4-tab navigation, zero overflow at 390x844
    ├── desktop_showcase_wrapper_test.dart              # >=900px sidebar + 390x844 bezel vs <900px mobile full-bleed
    └── quote_preview_sheet_test.dart                   # Customer preview hides cost/margin, renders business profile & download button
```

---

## 2. Domain Layer (`domain/`)

All domain files are 100% pure Dart (`@immutable`, `Equatable`, zero Flutter imports).

### 2.1 Core Error Base Contract
```dart
// lib/core/errors/fieldquote_error.dart
abstract interface class FieldQuoteError implements Exception {
  String get dialogTitle;
  String get dialogText;
}
```
Each feature defines a single-file Dart 3 `sealed class` implementing `FieldQuoteError` (respecting Dart 3's single-library rule for `sealed`), enabling exhaustive `switch` handling across every BLoC and test.

### 2.2 `schedule` Entities, Errors, UseCases & Repository

#### Entities
| Class | Field | Dart Type | Nullable | Default / Notes |
|---|---|---|---|---|
| `JobChecklistItemEntity` | `id` | `String` | No | Unique ID |
| | `label` | `String` | No | Task label |
| | `isCompleted` | `bool` | No | `false` |
| `JobEntity` | `id` | `String` | No | e.g., `job-001` |
| | `quoteId` | `String?` | Yes | Linked quote ID (`FQ-XXXX` internal id) |
| | `quoteNumber` | `String?` | Yes | Display badge, e.g., `FQ-2041` |
| | `clientId` | `String` | No | Foreign key to `ClientEntity.id` |
| | `clientName` | `String` | No | Snapshot/display name |
| | `title` | `String` | No | Short scope headline |
| | `serviceAddress` | `String` | No | Street address |
| | `scheduledStart` | `DateTime` | No | Local scheduled start (relative to clock) |
| | `durationMinutes` | `int` | No | Estimated duration (e.g., `120`) |
| | `status` | `JobStatus` | No | `scheduled`, `inProgress`, `completed` |
| | `siteNotes` | `String` | No | Gate code, parking, mechanical room notes |
| | `checklist` | `List<JobChecklistItemEntity>` | No | Immutable checklist items |
| `DashboardKpisEntity` | `openPipeline` | `double` | No | Sum of `grandTotal` for `draft` + `sent` |
| | `sentPipeline` | `double` | No | Sum of `grandTotal` for `sent` |
| | `draftPipeline` | `double` | No | Sum of `grandTotal` for `draft` |
| | `sentCount` | `int` | No | Count of `sent` quotes |
| | `draftCount` | `int` | No | Count of `draft` quotes |
| | `winRatePercent` | `double` | No | `0.0..100.0`, `0.0` when decided = `0` |
| | `approvedCount` | `int` | No | Count of `approved` quotes |
| | `declinedCount` | `int` | No | Count of `declined` quotes |
| | `jobsTodayCount` | `int` | No | Jobs with `scheduledStart` matching clock's local date |
| | `jobsTodayCompletedCount` | `int` | No | Subset of today's jobs in `completed` status |

Computed getters on `JobEntity`:
- `int get completedChecklistCount` → `checklist.where((item) => item.isCompleted).length`
- `int get totalChecklistCount` → `checklist.length`
- `DateTime get scheduledEnd` → `scheduledStart.add(Duration(minutes: durationMinutes))`
- `JobStatus? get nextStatus` → `scheduled => inProgress`, `inProgress => completed`, `completed => null`
- `bool isSameDay(DateTime reference)` → matches `year`, `month`, `day`.

#### Sealed Errors (`lib/features/schedule/domain/errors/schedule_error.dart`)
- `ScheduleInvalidTransitionError(JobStatus from, JobStatus to)`:
  - `dialogTitle`: `'Invalid Job Status Change'`
  - `dialogText`: `'Jobs must progress sequentially from Scheduled to In progress to Completed.'`
- `ScheduleJobNotFoundError(String jobId)`:
  - `dialogTitle`: `'Job Not Found'`
  - `dialogText`: `'This scheduled job could no longer be found. Refresh the timeline and try again.'`
- `ScheduleUnexpectedError(String detail)`:
  - `dialogTitle`: `'Schedule Error'`
  - `dialogText`: `'Unable to update the schedule right now. Please try again.'`

#### UseCases
- `ComputeDashboardKpisUseCase`: `DashboardKpisEntity call({required List<QuoteEntity> quotes, required List<JobEntity> jobs, required DateTime now})`. Uses integer-cent summation for pipeline values; computes `winRatePercent = (approved + declined) == 0 ? 0.0 : round1((approved / (approved + declined)) * 100)`.
- `TransitionJobStatusUseCase`: `JobStatus call({required JobStatus current, required JobStatus target})`. Allows strictly `scheduled → inProgress` and `inProgress → completed`; throws `ScheduleInvalidTransitionError` otherwise.

#### Repository Contract
```dart
abstract interface class ScheduleRepository {
  Future<List<JobEntity>> fetchJobs();
  Future<DashboardKpisEntity> fetchKpis();
  Future<JobEntity> transitionJobStatus({required String jobId, required JobStatus nextStatus});
  Future<JobEntity> toggleChecklistItem({required String jobId, required String itemId});
  Stream<void> watchChanges();
}
```

---

### 2.3 `quotes` Entities, Errors, UseCases & Repository

#### Entities
| Class | Field | Dart Type | Nullable | Default / Notes |
|---|---|---|---|---|
| `QuoteLineItemEntity` | `id` | `String` | No | Unique row ID |
| | `category` | `QuoteLineItemCategory` | No | `labor`, `material`, `equipment` |
| | `sourceSku` | `String?` | Yes | Snapshot SKU if inserted from Pricebook |
| | `description` | `String` | No | Customer-facing line item description |
| | `quantity` | `double` | No | Strictly `> 0` |
| | `unit` | `String` | No | e.g., `hr`, `ea`, `kit`, `ft`, `lot` |
| | `unitPrice` | `double` | No | Customer price (`>= 0`) |
| | `unitCost` | `double` | No | Internal cost (`>= 0`) — **never exported to client** |
| `QuoteTotalsEntity` | `subtotal` | `double` | No | 2-decimal rounded sum of `quantity * unitPrice` |
| | `discountAmount` | `double` | No | 2-decimal rounded `subtotal * discountPercent / 100` |
| | `taxableAmount` | `double` | No | `subtotal - discountAmount` |
| | `taxAmount` | `double` | No | 2-decimal rounded `taxableAmount * taxPercent / 100` |
| | `grandTotal` | `double` | No | `taxableAmount + taxAmount` |
| | `internalCostTotal` | `double` | No | 2-decimal rounded sum of `quantity * unitCost` |
| | `grossProfit` | `double` | No | `taxableAmount - internalCostTotal` (pre-tax profit) |
| | `grossMarginPercent` | `double` | No | `taxableAmount > 0 ? round1((grossProfit / taxableAmount) * 100) : 0.0` |
| `QuoteEntity` | `id` | `String` | No | Unique ID (e.g., `q-2041`) |
| | `quoteNumber` | `String` | No | Formatted `FQ-2041` |
| | `clientId` | `String` | No | FK to `ClientEntity.id` |
| | `clientName` | `String` | No | Snapshot/display name |
| | `title` | `String` | No | Proposal scope title |
| | `siteAddress` | `String` | No | Job site address |
| | `status` | `QuoteStatus` | No | `draft`, `sent`, `approved`, `declined` |
| | `items` | `List<QuoteLineItemEntity>` | No | At least 1 row required to save/send |
| | `discountPercent` | `double` | No | `0.0..100.0` |
| | `taxPercent` | `double` | No | `0.0..50.0` |
| | `validUntilDays` | `int` | No | `1..365`, default from `BusinessProfile` |
| | `issuedAt` | `DateTime` | No | Relative timestamp |
| | `updatedAt` | `DateTime` | No | Last edit/transition timestamp |
| | `notes` | `String` | No | Scope exclusions & customer terms |
| | `scheduledJobId` | `String?` | Yes | Linked `JobEntity.id` once scheduled |
| | `totals` | `QuoteTotalsEntity` | No | Always synchronized via `CalculateQuoteTotalsUseCase` |
| `PdfDocumentResult` | `bytes` | `Uint8List` | No | Real binary `%PDF-` document bytes |
| | `fileName` | `String` | No | Sanitized `FieldQuote_FQ-XXXX_Client.pdf` |
| | `pageCount` | `int` | No | Rendered PDF page count |

Computed getters on `QuoteLineItemEntity`:
- `double get lineTotal` → integer-cent rounded `quantity * unitPrice`
- `double get lineCost` → integer-cent rounded `quantity * unitCost`

Computed getters on `QuoteEntity`:
- `DateTime get validUntilDate` → `issuedAt.add(Duration(days: validUntilDays))`
- `bool get isEditable` → `status == QuoteStatus.draft`
- `bool get canScheduleJob` → `status == QuoteStatus.approved && scheduledJobId == null`
- `bool isExpired(DateTime now)` → `(status == QuoteStatus.draft || status == QuoteStatus.sent) && now.isAfter(validUntilDate)`

*(Note on `PdfDocumentResult` Equatable: compare `fileName`, `pageCount`, and `bytes.length` — or byte equality — without risking slow deep comparison on huge byte arrays in UI rebuilds.)*

#### Sealed Errors (`lib/features/quotes/domain/errors/quotes_error.dart`)
- `QuoteClientRequiredError`: `'Client Required'` / `'Select or add a client before saving this quote.'`
- `QuoteEmptyItemsError`: `'No Line Items Added'` / `'Add at least one labor, material, or equipment item before saving or generating a PDF.'`
- `QuoteInvalidDiscountError`: `'Invalid Discount'` / `'Discount percentage must be between 0% and 100%.'`
- `QuoteInvalidTaxError`: `'Invalid Tax Rate'` / `'Tax percentage must be between 0% and 50%.'`
- `QuoteInvalidQuantityError`: `'Invalid Quantity'` / `'Every line item must have a quantity greater than zero.'`
- `QuoteInvalidPriceError`: `'Invalid Amount'` / `'Unit price and internal unit cost cannot be negative.'`
- `QuoteInvalidTransitionError(QuoteStatus from, QuoteStatus to)`: `'Action Not Allowed'` / `'Cannot move a ${from.label} quote to ${to.label}.'`
- `QuoteAlreadyScheduledError(String quoteNumber)`: `'Job Already Scheduled'` / `'$quoteNumber is already linked to a scheduled job on the timeline.'`
- `QuoteNotFoundError(String quoteId)`: `'Quote Not Found'` / `'This quote could not be found. Please refresh and try again.'`
- `PdfGenerationError(String detail)`: `'PDF Generation Failed'` / `'We could not build the PDF document for this quote. Please check line items and try again.'`
- `PdfDownloadError(String detail)`: `'Download Unavailable'` / `'Direct PDF download is supported in web browsers. Your in-app preview remains available.'`
- `QuotesUnexpectedError(String detail)`: `'Quote Error'` / `'An unexpected error occurred while processing the quote.'`

#### UseCases
1. **`CalculateQuoteTotalsUseCase`** (`lib/features/quotes/domain/usecases/calculate_quote_totals_usecase.dart`):
   - Validates `discountPercent` in `[0, 100]` (`QuoteInvalidDiscountError`), `taxPercent` in `[0, 50]` (`QuoteInvalidTaxError`), each row's `quantity > 0` (`QuoteInvalidQuantityError`), and `unitPrice >= 0 && unitCost >= 0` (`QuoteInvalidPriceError`).
   - Uses exact integer-cent arithmetic (`int toCents(double v) => (v * 100).round();`):
     - `subtotalCents = items.fold(0, (acc, i) => acc + (i.quantity * toCents(i.unitPrice)).round())`
     - `discountCents = (subtotalCents * discountPercent / 100).round()`
     - `taxableCents = subtotalCents - discountCents`
     - `taxCents = (taxableCents * taxPercent / 100).round()`
     - `grandTotalCents = taxableCents + taxCents`
     - `costCents = items.fold(0, (acc, i) => acc + (i.quantity * toCents(i.unitCost)).round())`
     - `profitCents = taxableCents - costCents`
     - `marginPercent = taxableCents <= 0 ? 0.0 : ((profitCents / taxableCents) * 1000).round() / 10`
   - Optional `bool allowEmptyItems = true` flag so live builder editing can display `$0.00` while `saveDraft` / `send` passes `allowEmptyItems: false` to enforce `QuoteEmptyItemsError`.
2. **`TransitionQuoteStatusUseCase`**:
   - Legal transitions map:
     - `draft` → `{sent}`
     - `sent` → `{approved, declined}`
     - `approved` → `{}`
     - `declined` → `{}`
   - Throws `QuoteInvalidTransitionError` for any other pair.
3. **`GenerateQuotePdfUseCase`**:
   - Pure Dart using `package:pdf/pdf.dart` and `package:pdf/widgets.dart as pw`.
   - Signature:
     ```dart
     class PdfFontBundle {
       const PdfFontBundle({required this.regular, required this.semiBold, required this.mono});
       final Uint8List regular;
       final Uint8List semiBold;
       final Uint8List mono;
     }

     class GenerateQuotePdfUseCase {
       const GenerateQuotePdfUseCase();

       Future<PdfDocumentResult> call({
         required QuoteEntity quote,
         required ClientEntity client,
         required BusinessProfileEntity profile,
         PdfFontBundle? fonts,
         bool compress = true, // False strictly in unit tests that assert plain-text PDF body tokens
       });
     }
     ```
   - Guards `quote.items.isEmpty` → throws `QuoteEmptyItemsError`.
   - Fallback font loading: if `fonts == null`, uses built-in `pw.Font.helvetica()`, `pw.Font.helveticaBold()`, `pw.Font.courier()`; if provided, uses `pw.Font.ttf(ByteData.sublistView(...))`. Zero `rootBundle` calls inside domain!
   - Page format: `PdfPageFormat.letter` (`8.5 × 11 in`), margin `36pt`, `pw.MultiPage` so long itemized tables flow cleanly onto page 2+.
   - PDF Aesthetic: Daylight Architectural Paper (`#0F766E` accent header rule & total highlight, `#16181D` ink, `#525866` secondary labels, `#EFECE6` table header/zebra rows, `#E2DFD7` hairlines).
   - Required sections (strictly **no** `unitCost`, `internalCostTotal`, `grossProfit`, or `grossMarginPercent`):
     1. Company Header: `profile.companyName`, `profile.tradeTagline`, `License: ${profile.licenseNumber}`, address, email, phone. Right column: `ESTIMATE / QUOTE`, `quote.quoteNumber`, status tag, `Issued`, `Valid Until`.
     2. Client & Site Block: `Prepared For` (`client.name`, `contactName`, `email`, `phone`, `propertyAddress`) + `Job Site` (`quote.siteAddress`, `quote.title`).
     3. Itemized Table: Columns `Category | Description | Qty | Unit | Unit Price | Line Total`.
     4. Summary Box (right-aligned): `Subtotal`, conditional `Discount (X%)`, `Tax (X%)`, bold `Total Due` in Workshop Teal.
     5. Terms & Notes: `quote.notes` (if non-empty) + `profile.paymentTerms` + validity expiration statement.
     6. Acceptance Footer: Horizontal signature line (`Client Signature`), `Printed Name`, `Date`.
     7. Page footer: `Generated by FieldQuote · Page X of Y`.
   - Wraps `pdf.save()` inside `try/catch` mapping any exception to `PdfGenerationError`.
   - File name built via `sanitizeQuotePdfFilename(quote.quoteNumber, client.name)` → e.g. `FieldQuote_FQ-2041_Harborview_Bistro_LLC.pdf`.
4. **`FormatQuoteShareSummaryUseCase`**:
   - Builds a crisp plain-text summary suitable for WhatsApp / Email:
     ```text
     Ridgeway Mechanical & Services (Lic: TX-TACLA-1048291)
     Quote FQ-2041 — Rooftop RTU Retrofit
     Prepared for: Harborview Bistro LLC
     Site: 410 Pier Rd, Austin, TX 78701

     Items:
     • [Equipment] 5-Ton Packaged RTU Unit (1 ea) — $4,850.00
     ...
     Subtotal: $6,420.00
     Discount (5%): -$321.00
     Tax (8.25%): $503.17
     Total: $6,602.17

     Valid until: <MMM d, yyyy>
     Terms: Net 15 upon completion...
     ```
   - Guards `quote.items.isEmpty` → `QuoteEmptyItemsError`. Zero cost or margin fields.

#### Repository Contract
```dart
abstract interface class QuotesRepository {
  Future<List<QuoteEntity>> fetchQuotes({QuoteStatus? status});
  Future<QuoteEntity> fetchQuoteById(String quoteId);
  Future<QuoteEntity> saveDraft({
    String? existingId,
    required String clientId,
    required String title,
    required String siteAddress,
    required List<QuoteLineItemEntity> items,
    required double discountPercent,
    required double taxPercent,
    required int validUntilDays,
    required String notes,
  });
  Future<QuoteEntity> transitionStatus({required String quoteId, required QuoteStatus target});
  Future<JobEntity> scheduleJobFromQuote({required String quoteId, DateTime? preferredStart});
  Future<void> deleteDraft(String quoteId);
  Stream<void> watchChanges();
}
```

---

### 2.4 `clients` Entities, Errors, UseCases & Repository

#### Entities
| Class | Field | Dart Type | Nullable | Default / Notes |
|---|---|---|---|---|
| `ClientEntity` | `id` | `String` | No | e.g., `cli-001` |
| | `name` | `String` | No | Full name or business name |
| | `segment` | `ClientSegment` | No | `residential` or `commercial` |
| | `contactName` | `String` | No | Primary contact (optional string `''`) |
| | `email` | `String` | No | Unique case-insensitive email |
| | `phone` | `String` | No | Display phone string |
| | `propertyAddress` | `String` | No | Default service address |
| | `notes` | `String` | No | Account preference/access notes |
| | `createdAt` | `DateTime` | No | Relative creation date |
| `ClientSummaryEntity` | `client` | `ClientEntity` | No | Underlying client |
| | `lifetimeBilled` | `double` | No | Sum of `grandTotal` of linked `approved` quotes |
| | `linkedQuotesCount` | `int` | No | Count of all quotes referencing `client.id` |
| | `linkedJobsCount` | `int` | No | Count of all jobs referencing `client.id` |

#### Sealed Errors (`lib/features/clients/domain/errors/clients_error.dart`)
- `ClientValidationError(String message)` (`dialogTitle`: `'Check Client Details'`, `dialogText`: `message`)
- `ClientDuplicateEmailError(String email)` (`dialogTitle`: `'Duplicate Email'`, `dialogText`: `'A client with $email already exists in your directory.'`)
- `ClientNotFoundError(String clientId)` (`dialogTitle`: `'Client Not Found'`, `dialogText`: `'This client record could not be located.'`)
- `ClientsUnexpectedError(String detail)` (`dialogTitle`: `'Directory Error'`, `dialogText`: `'Could not update client records. Please try again.'`)

#### UseCase & Repository Contract
- `ValidateClientUseCase`: verifies trimmed `name.isNotEmpty`, `phone.isNotEmpty`, `propertyAddress.isNotEmpty`, email matches `^[^@\s]+@[^@\s]+\.[^@\s]+$`, and email is unique against `existingClients` excluding `editingClientId`.
```dart
abstract interface class ClientsRepository {
  Future<List<ClientSummaryEntity>> fetchClientSummaries();
  Future<ClientEntity> saveClient(ClientEntity client);
  Future<({List<QuoteEntity> quotes, List<JobEntity> jobs})> fetchClientHistory(String clientId);
  Stream<void> watchChanges();
}
```

---

### 2.5 `catalog` Entities, Errors, UseCases & Repository

#### Entities
| Class | Field | Dart Type | Nullable | Default / Notes |
|---|---|---|---|---|
| `CatalogItemEntity` | `id` | `String` | No | e.g., `cat-001` |
| | `sku` | `String` | No | Unique case-insensitive code (`LAB-010`, `EQP-201`) |
| | `name` | `String` | No | Standardized description |
| | `category` | `QuoteLineItemCategory` | No | `labor`, `material`, `equipment` |
| | `unit` | `String` | No | `hr`, `ea`, `kit`, `lot`, `ft` |
| | `unitPrice` | `double` | No | `>= 0` |
| | `unitCost` | `double` | No | `>= 0` |
| `BusinessProfileEntity` | `companyName` | `String` | No | Required |
| | `tradeTagline` | `String` | No | e.g., `Commercial HVAC & Electrical` |
| | `licenseNumber` | `String` | No | e.g., `TX-TACLA-1048291` |
| | `email` | `String` | No | Valid email |
| | `phone` | `String` | No | Contact phone |
| | `address` | `String` | No | Mailing/office address |
| | `defaultTaxPercent` | `double` | No | `0.0..50.0` |
| | `defaultValidUntilDays` | `int` | No | `1..365` |
| | `paymentTerms` | `String` | No | Default terms printed on PDFs |

Computed getter on `CatalogItemEntity`:
- `double get unitMarginPercent` → `unitPrice <= 0 ? 0.0 : (((unitPrice - unitCost) / unitPrice) * 1000).round() / 10`.

#### Sealed Errors (`lib/features/catalog/domain/errors/catalog_error.dart`)
- `CatalogDuplicateSkuError(String sku)` (`dialogTitle`: `'Duplicate SKU'`, `dialogText`: `'SKU "$sku" is already assigned to another pricebook item.'`)
- `CatalogValidationError(String message)` (`dialogTitle`: `'Invalid Catalog Item'`, `dialogText`: `message`)
- `CatalogNotFoundError(String itemId)` (`dialogTitle`: `'Item Not Found'`, `dialogText`: `'This pricebook item could not be found.'`)
- `BusinessProfileValidationError(String message)` (`dialogTitle`: `'Invalid Business Profile'`, `dialogText`: `message`)
- `CatalogUnexpectedError(String detail)` (`dialogTitle`: `'Catalog Error'`, `dialogText`: `'Could not save catalog changes. Please try again.'`)

#### UseCases & Repository Contract
- `ValidateCatalogItemUseCase`: checks non-empty `sku`/`name`/`unit`, `unitPrice >= 0`, `unitCost >= 0`, and case-insensitive SKU uniqueness excluding `editingItemId`.
- `ValidateBusinessProfileUseCase`: checks non-empty `companyName`, valid `email`, `defaultTaxPercent` in `[0, 50]`, `defaultValidUntilDays` in `[1, 365]`.
```dart
abstract interface class CatalogRepository {
  Future<List<CatalogItemEntity>> fetchItems();
  Future<CatalogItemEntity> saveItem(CatalogItemEntity item);
  Future<void> deleteItem(String itemId);
  Future<BusinessProfileEntity> fetchProfile();
  Future<BusinessProfileEntity> saveProfile(BusinessProfileEntity profile);
  Stream<void> watchChanges();
}
```

---

## 3. Data Layer (`data/`)

### 3.1 DTO Null-Safe Mapping Convention
Every DTO implements static `fromMap(Map<String, dynamic> map)` with defensive null/type fallbacks and `toMap()` returning JSON-ready `Map<String, dynamic>`:
- `JobChecklistItemDto`: defaults `id: ''`, `label: ''`, `isCompleted: false`.
- `JobDto`: parses `DateTime.tryParse(...) ?? fallbackNow`, unknown status string falls back to `JobStatus.scheduled`, `durationMinutes` clamps `>= 15`.
- `QuoteLineItemDto`: parses numeric values via `(raw as num?)?.toDouble() ?? 0.0`, unknown category falls back to `QuoteLineItemCategory.labor`, `quantity` defaults to `1.0`.
- `QuoteDto`: unknown status defaults to `QuoteStatus.draft`, computes `totals` on entity hydration via `CalculateQuoteTotalsUseCase` so persisted/hydrated totals can never drift out of sync with line items.
- `ClientDto`: unknown segment defaults to `ClientSegment.residential`.
- `CatalogItemDto`: unknown category defaults to `QuoteLineItemCategory.labor`, prices default to `0.0`.
- `BusinessProfileDto`: defaults `defaultTaxPercent: 8.25`, `defaultValidUntilDays: 14`.

### 3.2 Shared Reactive Store (`FieldQuoteStore`)
Located at `lib/core/data/fieldquote_store.dart`:
- Holds normalized in-memory collections:
  - `BusinessProfileDto _profile`
  - `Map<String, ClientDto> _clients`
  - `Map<String, CatalogItemDto> _catalogItems`
  - `Map<String, QuoteDto> _quotes`
  - `Map<String, JobDto> _jobs`
  - `int _nextQuoteSequence` (initialized to `2049` after seeding `FQ-2041`–`FQ-2048`)
  - `int _nextIdCounter` for deterministic unique entity IDs.
- Accepts `DateTime Function()? clock` (defaults to `DateTime.now`).
- Exposes `StreamController<DataChangeEvent>.broadcast()` and helper `emitChange(DataChangeEvent event)`.
- All four `Local*Repository` implementations receive the **same `FieldQuoteStore` instance** via DI in `app.dart`.
- On any mutation (e.g., `quotesRepo.transitionStatus` → `approved`), the store updates `_quotes`, fires `DataChangeEvent.quotes`, which notifies `ScheduleBloc` (recomputing `Open Pipeline` and `Win Rate`) and `ClientsBloc` (recomputing `lifetimeBilled` and `linkedQuotesCount`) automatically without BLoC-to-BLoC coupling.
- Provides `void dispose()` closing the broadcast `StreamController` cleanly in tests/app teardown.

### 3.3 Dynamic Relative Seed Data (`FieldQuoteSeedData`)
**Zero fixed calendar dates.** Every date derives from:
```dart
final now = clock();
DateTime atDay(int dayOffset, int hour, int minute) =>
    DateTime(now.year, now.month, now.day + dayOffset, hour, minute);
```

- **Business Profile:**
  - `Ridgeway Mechanical & Services` · `Commercial HVAC, Electrical & Plumbing`
  - License: `TX-TACLA-1048291` · `estimates@ridgewaymech.com` · `(512) 555-0148`
  - Address: `840 Congress Ave, Suite 210, Austin, TX 78701`
  - Default Tax: `8.25%` · Default Valid Until: `14` days
  - Payment Terms: `Net 15 upon completion. 50% deposit required for equipment orders over $2,500.`
- **6 Clients (3 Commercial, 3 Residential):**
  1. `cli-001` `Harborview Bistro LLC` (Commercial, contact: `Marcus Bennett`)
  2. `cli-002` `Northgate Dental Group` (Commercial, contact: `Dr. Hannah Brooks`)
  3. `cli-003` `Redwood Fitness Studio` (Commercial, contact: `Devon Carter`)
  4. `cli-004` `Elena Morales` (Residential)
  5. `cli-005` `David Callahan` (Residential)
  6. `cli-006` `Priya Patel` (Residential)
- **12 Pricebook Catalog Items (4 Labor, 4 Material, 4 Equipment):**
  - `LAB-010` Diagnostic Service Call (`hr`, `$145.00` price / `$52.00` cost)
  - `LAB-012` Licensed Technician Labor (`hr`, `$165.00` / `$64.00`)
  - `LAB-015` Commercial Commissioning & Test (`lot`, `$480.00` / `$185.00`)
  - `LAB-018` Preventive Seasonal Tune-Up (`ea`, `$220.00` / `$78.00`)
  - `MAT-101` Copper Refrigerant Line Set 25ft (`ea`, `$285.00` / `$162.00`)
  - `MAT-104` 200A Sub-Panel Breaker Kit (`kit`, `$640.00` / `$395.00`)
  - `MAT-108` MERV-13 Commercial Filter Pack (`lot`, `$195.00` / `$98.00`)
  - `MAT-112` Surge Protection Module (`ea`, `$340.00` / `$178.00`)
  - `EQP-201` 5-Ton Packaged Rooftop Unit (`ea`, `$4,850.00` / `$3,280.00`)
  - `EQP-204` Variable-Speed Heat Pump 3-Ton (`ea`, `$3,920.00` / `$2,610.00`)
  - `EQP-208` Commercial Smart Thermostat Pro (`ea`, `$380.00` / `$215.00`)
  - `EQP-212` Tankless Water Heater 199K BTU (`ea`, `$2,450.00` / `$1,590.00`)
- **8 Numbered Quotes (`FQ-2041`–`FQ-2048`):**
  - `FQ-2041` — `Approved` (`cli-001` Harborview Bistro LLC, *Rooftop RTU Retrofit*, issued `atDay(-5, 9, 0)`, linked to `job-001`)
  - `FQ-2042` — `Approved` (`cli-002` Northgate Dental Group, *200A Panel Upgrade & Surge Protection*, issued `atDay(-4, 11, 30)`, linked to `job-002`)
  - `FQ-2043` — `Approved` (`cli-003` Redwood Fitness Studio, *Locker Room Tankless Heater Install*, issued `atDay(-2, 14, 0)`, `scheduledJobId: null` — **immediately demonstrates live `Schedule Job` button!**)
  - `FQ-2044` — `Sent` (`cli-004` Elena Morales, *Heat Pump Replacement & Smart Thermostat*, issued `atDay(-1, 10, 15)`)
  - `FQ-2045` — `Declined` (`cli-005` David Callahan, *Garage Sub-Panel Expansion*, issued `atDay(-9, 15, 0)`)
  - `FQ-2046` — `Draft` (`cli-006` Priya Patel, *Seasonal HVAC Tune-Up & Filter Pack*, issued `atDay(0, 8, 10)`)
  - `FQ-2047` — `Sent` (`cli-001` Harborview Bistro LLC, *Kitchen Exhaust Controls Service*, issued `atDay(-3, 13, 45)`)
  - `FQ-2048` — `Draft` (`cli-002` Northgate Dental Group, *Exam Room IAQ Filter Retrofit*, issued `atDay(0, 9, 30)`)
  - *(Initial Win Rate = `3 Approved / (3 Approved + 1 Declined)` = **`75.0%`**; all 5 filter states `All`, `Draft`, `Sent`, `Approved`, `Declined` populated!)*
- **5 Scheduled Jobs:**
  - `job-001` (`FQ-2041`, `cli-001`, `atDay(0, 8, 0)`, 180 min, **`completed`**, 4/4 checklist done)
  - `job-002` (`FQ-2042`, `cli-002`, `atDay(0, 11, 30)`, 150 min, **`inProgress`**, 2/4 checklist done)
  - `job-003` (standalone tune-up, `cli-004`, `atDay(0, 15, 0)`, 90 min, **`scheduled`**, 0/3 checklist done)
  - `job-004` (upcoming maintenance, `cli-003`, `atDay(1, 9, 0)`, 120 min, **`scheduled`**, 0/3 checklist done)
  - `job-005` (upcoming inspection, `cli-006`, `atDay(2, 10, 30)`, 90 min, **`scheduled`**, 0/3 checklist done)

---

## 4. State Layer (`presentation/bloc/`)

> **Strict Rule:** Every `*_actions.dart`, `*_state.dart`, and `*_bloc.dart` file MUST be pure Dart. Permitted imports ONLY: `package:bloc/bloc.dart`, `package:equatable/equatable.dart`, `package:meta/meta.dart`, Dart core libraries (`dart:async`, `dart:typed_data`), and domain layer files. **Zero `package:flutter/material.dart` or `package:flutter/widgets.dart` imports.**

All `copyWith` methods use a file-private sentinel (`const Object _unset = Object();`) so nullable fields (`error`, `activePdfPreview`, `selectedClientId`, `processingJobId`, etc.) can be explicitly reset to `null`.

### 4.1 `ScheduleBloc`
- **Actions (`sealed class ScheduleAction extends Equatable`):**
  - `LoadScheduleAction({bool isRefresh = false})`
  - `ToggleJobExpandedAction(String jobId)`
  - `ProgressJobStatusAction({required String jobId, required JobStatus nextStatus})`
  - `ToggleChecklistItemAction({required String jobId, required String itemId})`
  - `ClearScheduleErrorAction()`
  - `ScheduleExternalChangeAction()` *(internal action dispatched by `watchChanges()` stream)*
- **State (`ScheduleState extends Equatable`):**
  - `List<JobEntity> jobs`
  - `DashboardKpisEntity? kpis`
  - `Set<String> expandedJobIds` *(defaults to containing the active `inProgress` job ID on first load!)*
  - `bool isLoading`
  - `String? updatingJobId`
  - `ScheduleError? error`
  - Computed getters: `todayJobs(DateTime now)`, `upcomingJobs(DateTime now)`, `completedTodayJobs(DateTime now)` (keeps Today chronological and separates Upcoming clearly).
- **Flows:**
  - `LoadScheduleAction`: sets `isLoading = true` (only when `jobs.isEmpty`), awaits `Future.wait([repo.fetchJobs(), repo.fetchKpis()])`, seeds initial expanded ID for the first `inProgress` job if `expandedJobIds` is empty, emits loaded state. Catches `ScheduleError` or wraps unexpected errors into `ScheduleUnexpectedError`.
  - `ProgressJobStatusAction`: sets `updatingJobId = event.jobId`, calls `repo.transitionJobStatus`, replaces job in list and refreshes KPIs, clears `updatingJobId`.
  - `ToggleChecklistItemAction`: calls `repo.toggleChecklistItem`, updates job in list and KPIs.
  - Subscribes to `repo.watchChanges()` in constructor; cancels subscription cleanly in `close()`.

### 4.2 `QuotesBloc`
- **Actions (`sealed class QuotesAction extends Equatable`):**
  - `LoadQuotesAction()`
  - `SelectQuoteStatusFilterAction(QuoteStatus? status)` (`null` = `All`)
  - `TransitionQuoteStatusAction({required String quoteId, required QuoteStatus target})`
  - `ScheduleJobFromQuoteAction({required String quoteId, DateTime? preferredStart})`
  - `DeleteDraftQuoteAction(String quoteId)`
  - `OpenQuotePdfPreviewAction(String quoteId)`
  - `CloseQuotePdfPreviewAction()`
  - `DownloadActiveQuotePdfAction()`
  - `CopyQuoteSummaryAction(String quoteId)`
  - `ClearQuoteToastAction()`
  - `ClearQuotesErrorAction()`
  - `QuotesExternalChangeAction()`
- **State (`QuotesState extends Equatable`):**
  - `List<QuoteEntity> quotes`
  - `QuoteStatus? activeFilter`
  - `bool isLoading`
  - `String? processingQuoteId`
  - `bool isGeneratingPdf`
  - `bool isDownloadingPdf`
  - `QuoteEntity? previewQuote`
  - `ClientEntity? previewClient`
  - `BusinessProfileEntity? previewProfile`
  - `PdfDocumentResult? previewPdf`
  - `String? clipboardPayload` *(consumed once by `BlocListener` calling `Clipboard.setData` — keeps BLoC 100% pure Dart!)*
  - `String? feedbackMessage`
  - `QuotesError? error`
  - Computed getters: `filteredQuotes`, `Map<QuoteStatus?, int> statusCounts`.
- **Flows:**
  - `OpenQuotePdfPreviewAction`: loads quote + client + current `BusinessProfile`, sets `isGeneratingPdf = true`, calls `GenerateQuotePdfUseCase`, emits preview payload (`previewQuote`, `previewClient`, `previewProfile`, `previewPdf`). Catches `QuotesError` (`QuoteEmptyItemsError` / `PdfGenerationError`).
  - `DownloadActiveQuotePdfAction`: invokes injected `PdfDownloader` abstraction (`Future<PdfDownloadResult> download(PdfDocumentResult doc)`); maps `PdfDownloadResult.downloaded` → `feedbackMessage`, `PdfDownloadResult.unsupported` → `QuotesError` / informative snackbar, `PdfDownloadResult.failed` → `PdfDownloadError`.
  - `CopyQuoteSummaryAction`: resolves quote + client + profile, runs `FormatQuoteShareSummaryUseCase`, sets `clipboardPayload` + `feedbackMessage`. UI `BlocListener` performs `Clipboard.setData(ClipboardData(text: state.clipboardPayload!))` and dispatches `ClearQuoteToastAction()`.

### 4.3 `QuoteBuilderBloc`
Scoped per open Quote Builder modal so keystrokes and live margin calculations never trigger pipeline list rebuilds.
- **Actions:**
  - `InitQuoteBuilderAction({QuoteEntity? editingDraft, String? preselectedClientId})`
  - `SelectBuilderClientAction(String clientId)`
  - `UpdateBuilderMetaAction({String? title, String? siteAddress, String? notes, int? validUntilDays, double? discountPercent, double? taxPercent})`
  - `AddBlankLineItemAction(QuoteLineItemCategory category)`
  - `InsertCatalogItemAction(CatalogItemEntity item)` *(copies values into a new snapshot `QuoteLineItemEntity`)*
  - `UpdateLineItemAction(QuoteLineItemEntity updated)`
  - `RemoveLineItemAction(String itemId)`
  - `SubmitQuoteDraftAction()`
  - `ClearBuilderErrorAction()`
- **State (`QuoteBuilderState extends Equatable`):**
  - `String? editingQuoteId`
  - `String? selectedClientId`
  - `List<ClientSummaryEntity> availableClients`
  - `List<CatalogItemEntity> availableCatalogItems`
  - `String title`, `String siteAddress`, `String notes`
  - `int validUntilDays`, `double discountPercent`, `double taxPercent`
  - `List<QuoteLineItemEntity> items`
  - `QuoteTotalsEntity totals` *(recalculated synchronously via `CalculateQuoteTotalsUseCase(allowEmptyItems: true)` on every edit)*
  - `bool isSaving`, `bool isSavedSuccess`, `QuoteEntity? savedQuote`, `QuotesError? error`
- **Flows:**
  - Also subscribes to `clientsRepository.watchChanges()` so adding a client inline from the Quote Builder auto-refreshes `availableClients` and keeps the newly added client selectable.
  - `SubmitQuoteDraftAction` validates `selectedClientId != null`, non-empty `title`, `items.isNotEmpty`, and calls `quotesRepository.saveDraft(...)`. On success sets `isSavedSuccess = true, savedQuote = result`.

### 4.4 `ClientsBloc`
- **Actions:** `LoadClientsAction`, `UpdateClientSearchAction(String query)`, `SelectClientSegmentAction(ClientSegment? segment)`, `SaveClientAction(ClientEntity client)`, `LoadClientHistoryAction(String clientId)`, `ClearClientsErrorAction`, `ClearClientsToastAction`, `ClearLastSavedClientAction`, `ClientsExternalChangeAction`.
- **State:** `List<ClientSummaryEntity> clients`, `String searchQuery`, `ClientSegment? activeSegment`, `bool isLoading`, `bool isSaving`, `ClientEntity? lastSavedClient`, `({String clientId, List<QuoteEntity> quotes, List<JobEntity> jobs})? selectedHistory`, `String? feedbackMessage`, `ClientsError? error`.
- Computed getter: `filteredClients` (case-insensitive substring over `name`, `contactName`, `email`, `phone`, `propertyAddress` intersected with `activeSegment`).

### 4.5 `CatalogBloc`
- **Actions:** `LoadCatalogAction`, `SelectCatalogTabAction(CatalogTab tab)` (`pricebook`, `profile`), `SelectCatalogCategoryAction(QuoteLineItemCategory? category)`, `UpdateCatalogSearchAction(String query)`, `SaveCatalogItemAction(CatalogItemEntity item)`, `DeleteCatalogItemAction(String itemId)`, `SaveBusinessProfileAction(BusinessProfileEntity profile)`, `ClearCatalogErrorAction`, `ClearCatalogToastAction`, `CatalogExternalChangeAction`.
- **State:** `CatalogTab activeTab`, `List<CatalogItemEntity> items`, `QuoteLineItemCategory? activeCategory`, `String searchQuery`, `BusinessProfileEntity? profile`, `bool isLoading`, `bool isSavingItem`, `bool isSavingProfile`, `String? feedbackMessage`, `CatalogError? error`.
- Computed getter: `filteredItems`.

---

## 5. Presentation Layer (UI & Widgets)

### 5.1 Design System Tokens — Daylight Architectural Paper (Light Theme)
| Token Name | Hex | Role & Contrast Verification |
|---|---|---|
| `AppColors.ground` | `#F7F6F2` | Warm Stone scaffold canvas |
| `AppColors.surface` | `#FFFFFF` | Cards, sheets, bottom nav bar, preview paper |
| `AppColors.inset` | `#EFECE6` | Input fills, segmented toggles, table header stripe, draft chip bg |
| `AppColors.hairline` | `#E2DFD7` | 1px flat architectural borders & dividers |
| `AppColors.inkPrimary` | `#16181D` | Headings, KPIs, totals (`17.9:1` on `#FFFFFF`, `16.6:1` on `#F7F6F2`) |
| `AppColors.inkSecondary` | `#525866` | Body text, descriptions, metadata (`7.1:1` on `#FFFFFF`) |
| `AppColors.inkMuted` | `#7D8494` | Icons, placeholders, large captions (`3.75:1` on `#FFFFFF` — use `inkSecondary` for critical `<14px` text) |
| `AppColors.accent` | `#0F766E` | Workshop Teal primary CTAs, active tabs, total rule (`#FFFFFF` text = **`5.47:1` WCAG AA**) |
| `AppColors.accentPressed` | `#0D5F59` | Pressed/hover Workshop Teal |
| `AppColors.accentTint` | `#E6F2F1` | Active chip / `In progress` badge tint |
| `AppColors.amber` | `#B45309` | `Sent` / pending / expiring soon status ink & icon |
| `AppColors.amberSoft` | `#FEF3C7` | `Sent` pill background |
| `AppColors.green` | `#15803D` | `Approved` / `Completed` / healthy margin ink |
| `AppColors.greenSoft` | `#DCFCE7` | `Approved` / `Completed` pill background |
| `AppColors.crimson` | `#B91C1C` | `Declined` / validation errors / destructive actions |
| `AppColors.crimsonSoft` | `#FEE2E2` | `Declined` pill background |

- **Alpha utility rule:** Strictly `.withValues(alpha: ...)`. Never `.withOpacity(...)`.
- **Typography Scale:**
  - UI Sans: `Inter` (`400` Regular, `500` Medium, `600` SemiBold)
  - Monospace / Codes / Numbers: `JetBrainsMono` (`400` Regular, `500` Medium) with `FontFeature.tabularFigures()` applied to all currency totals, KPI values, `FQ-XXXX` numbers, SKUs, tax/discount/margin percentages, and scheduled times.
- **Border & Shadow Grammar:** Cards use `BorderRadius.circular(12)`, `Border.all(color: AppColors.hairline, width: 1)`, flat `elevation: 0` (architectural drafting paper aesthetic). Modals/sheets use `topLeft/topRight: Radius.circular(20)` with crisp top drag handle (`36×4`, `#D5D1C7`).

### 5.2 Core Shell, `DesktopShowcaseWrapper` & Web Boot Contract
- **`main()` startup:**
  ```dart
  void main() {
    WidgetsFlutterBinding.ensureInitialized();
    if (kIsWeb) {
      SemanticsBinding.instance.ensureSemantics();
    }
    runApp(FieldQuoteApp(store: FieldQuoteStore.seeded()));
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyAppReady());
  }
  ```
- **`#initial-loader` `app-ready` event:** `app_ready_notifier_web.dart` uses `package:web/web.dart` to query `#initial-loader`, fade it (`opacity = '0'`, remove after transition), and dispatch `web.CustomEvent('app-ready')` on `web.window`. `app_ready_notifier_stub.dart` is a no-op.
- **`DesktopShowcaseWrapper` (`LayoutBuilder`):**
  - If `constraints.maxWidth < 900`: render `child` full-bleed.
  - If `constraints.maxWidth >= 900`:
    - Outer backdrop: `#ECEAE3` (subtle drafting paper surround).
    - Wrap in `Material(type: MaterialType.transparency, textStyle: const TextStyle(decoration: TextDecoration.none), child: ...)` so no descendant ever receives yellow debug underlines.
    - Centered `Row` with generous breathing room:
      - **Left Panel (`width: 396`, strictly within `390–410px`):** Brand monogram square (`FQ`, `#0F766E`), display headline (`FieldQuote`), subtitle (`Commercial Service Pro CRM, Field Schedule & Instant PDF Quote MVP`), 4 architectural feature bullets, compact tech badges (`Flutter`, `Dart 3`, `BLoC`, `Clean Arch`, `Pure-Dart PDF`), and author credit (`Tobías Gutiérrez — Mobile Software Engineer` + GitHub, LinkedIn, Email).
      - **Right Frame (`390 × 844`, bezel radius `44px`):** Outer bezel container (`#16181D` frame, `10px` bezel padding, subtle directional paper drop shadow `Colors.black.withValues(alpha: 0.14)`), inner `ClipRRect(borderRadius: BorderRadius.circular(36))` containing a nested `MediaQuery` (clamped width/height to `390×844` logically) and nested `ScaffoldMessenger` / `Navigator` (using `LayoutBuilder`) so **all bottom sheets, dialogs, quote builders, PDF preview sheets, and snackbars stay contained inside the phone viewport!**
- **Bottom Navigation Bar (`AppShellScreen`):**
  - `IndexedStack` preserving tab scroll & filter states across 4 tabs:
    1. `Today` (`Icons.calendar_today_outlined` / `Icons.calendar_today`)
    2. `Quotes` (`Icons.description_outlined` / `Icons.description`)
    3. `Clients` (`Icons.people_outline` / `Icons.people`)
    4. `Catalog` (`Icons.inventory_2_outlined` / `Icons.inventory_2`)
  - Flat `#FFFFFF` bar, top `1px #E2DFD7` hairline, `#0F766E` active icon/label, `#525866` inactive.

### 5.3 Widget Trees & Screen Layout Specifications
- **`ScheduleScreen`:** `SafeArea` → `CustomScrollView` (sliver header w/ `Today` + dynamic weekday/date, `KpiStripWidget` — 3 equal `Expanded` architectural tiles in one row with tabular figures, **zero sparklines**, section headers + `JobTimelineCard` lists for `Today`, `Upcoming`, `Completed`). Expanding a card reveals `siteNotes`, `JobChecklistTile` rows, linked `FQ-XXXX` pill (taps switch to Quotes & open preview), and contextual CTA (`Start Job` / `Mark Completed`).
- **`QuotesScreen`:** `SafeArea` → top app header (`Quotes` + `New Quote` Workshop Teal pill button) → `QuoteFilterRail` (`SingleChildScrollView` horizontal chips) → `ListView.separated` of `QuoteCard` widgets. Contextual action strip on each card:
  - `Draft`: `Edit`, `Send`, `Preview PDF`
  - `Sent`: `Mark Approved`, `Mark Declined`, `Preview PDF`, `Copy`
  - `Approved`: `Schedule Job` (or `Scheduled` badge pill), `Preview PDF`, `Copy`
  - `Declined`: `Preview PDF`
- **`QuoteBuilderScreen` (modal full-height sheet inside phone frame):** Top bar (`Cancel` / `New Quote` or `Edit FQ-XXXX` / `Save Draft` with inline spinner), scrollable form: Client selector row (with inline `+ New Client` button opening `ClientFormSheet`), Title, Site Address, Valid-Until Days stepper/input, Line Items header (`+ Add Row` + `Pricebook`), `LineItemEditorRow` list, Discount % & Tax % row, Notes, and sticky bottom `QuoteTotalsMarginPanel` (top half shows Customer Total clearly; slim inset strip beneath marked `Internal Only` shows Cost, Profit, and color-coded Margin %).
- **`QuoteDocumentPreviewSheet`:** Modal bottom sheet (`92%` height) displaying a crisp scrollable miniature paper invoice (`#FFFFFF` bordered page with company header, license, `FQ-XXXX`, client block, itemized table, totals, payment terms, acceptance signature line — **zero cost/margin data**), subtle metadata pill (`PDF ready · X.X KB · N page`), and bottom sticky action bar (`Copy Summary` outlined button + `Download PDF` Workshop Teal primary button with inline spinner).
- **`ClientsScreen`:** Search input (`#EFECE6` inset fill), horizontal segment chips (`All`, `Residential`, `Commercial`), `ListView.separated` of `ClientCard` widgets, `+ Add Client` button. Tap card → `ClientDetailSheet`.
- **`CatalogScreen`:** Segmented switch (`Pricebook` | `Business Profile`).
  - `Pricebook`: search + category chips (`All`, `Labor`, `Material`, `Equipment`), `CatalogItemCard` list showing SKU (`JetBrainsMono`), unit price, internal unit cost, unit margin %, `Edit`/`Delete`, and `Use in Quote` (launches `QuoteBuilderScreen` with that item pre-inserted!).
  - `Business Profile`: scrollable architectural card form mirroring all `BusinessProfileEntity` fields with live preview caption (`Reflected immediately on all generated PDFs`) and `Save Profile` button.

### 5.4 `BlocListener` vs `BlocBuilder` Separation Matrix
| Screen / Widget | `BlocListener` (`listenWhen`) | `BlocBuilder` (`buildWhen`) | Loading Representation |
|---|---|---|---|
| `ScheduleScreen` | `prev.error != curr.error && curr.error != null` → `showErrorDialog`, dispatch `ClearScheduleErrorAction` | `prev.jobs != curr.jobs \|\| prev.kpis != curr.kpis \|\| prev.isLoading != curr.isLoading \|\| prev.expandedJobIds != curr.expandedJobIds \|\| prev.updatingJobId != curr.updatingJobId` | Skeleton/thin linear indicator when `jobs.isEmpty && isLoading`; inline spinner inside job CTA when `updatingJobId == job.id`. Zero blocking overlay. |
| `QuotesScreen` | Separate listeners for: (1) `error != null` → `showErrorDialog`; (2) `clipboardPayload != null` → `Clipboard.setData` + SnackBar; (3) `feedbackMessage != null` → SnackBar; (4) `previewPdf != null && prev.previewPdf != curr.previewPdf` → open `QuoteDocumentPreviewSheet` | `quotes`, `activeFilter`, `isLoading`, `processingQuoteId`, `isGeneratingPdf` | Inline spinner inside `Preview PDF` / `Schedule Job` / `Send` button for the targeted `quote.id`. |
| `QuoteBuilderScreen` | `prev.error != curr.error && curr.error != null` → `showErrorDialog`; `prev.isSavedSuccess != curr.isSavedSuccess && curr.isSavedSuccess` → `Navigator.pop` | `selectedClientId`, `items`, `totals`, `availableClients`, `isSaving`, `validUntilDays`, `discountPercent`, `taxPercent` | Inline spinner inside `Save Draft` button when `isSaving`. |
| `QuoteDocumentPreviewSheet` | Inherited `QuotesBloc` listener for `feedbackMessage` / `error` | `isDownloadingPdf`, `previewPdf`, `previewQuote`, `previewClient`, `previewProfile` | Inline spinner inside `Download PDF` button when `isDownloadingPdf`. |
| `ClientsScreen` | `error != null` → `showErrorDialog`; `feedbackMessage != null` → SnackBar; `lastSavedClient != null` (when used inline) | `clients`, `searchQuery`, `activeSegment`, `isLoading`, `isSaving` | Thin inline bar when loading; spinner inside `Save Client`. |
| `CatalogScreen` | `error != null` → `showErrorDialog`; `feedbackMessage != null` → SnackBar | `activeTab`, `items`, `activeCategory`, `searchQuery`, `profile`, `isLoading`, `isSavingItem`, `isSavingProfile` | Inline spinner inside `Save Item` / `Save Profile`. |

---

## 6. Animations, Controllers & Lifecycle Hygiene

| Component | Controllers / Subscriptions | Duration & Curve | Disposal Requirement |
|---|---|---|---|
| `ScheduleBloc`, `QuotesBloc`, `QuoteBuilderBloc`, `ClientsBloc`, `CatalogBloc` | `StreamSubscription<void>? _changesSub` | Broadcast reactive | `await _changesSub?.cancel();` inside `close()` |
| `FieldQuoteStore` | `StreamController<DataChangeEvent>.broadcast()` | — | `store.dispose()` closes controller |
| `JobTimelineCard` | `AnimatedCrossFade` / `AnimatedSize` | `200 ms`, `Curves.easeOutCubic` | Managed internally by Flutter (no manual controller) |
| `QuoteFilterRail` & segment rails | `AnimatedContainer` chip highlights | `160 ms`, `Curves.easeOut` | Managed internally |
| `QuoteBuilderScreen` | `ScrollController`, `TextEditingController`s (title, site, notes, discount, tax, validUntil), `FocusNode`s | — | Explicit `.dispose()` in `State.dispose()` |
| `LineItemEditorRow` | Per-row `TextEditingController`s (description, qty, unit, price, cost) synced via `didUpdateWidget` without cursor jumping | — | Explicit `.dispose()` in `State.dispose()` |
| `ClientsScreen` & `ClientFormSheet` | Search `TextEditingController` + form controllers | — | Explicit `.dispose()` in `State.dispose()` |
| `CatalogScreen` & `CatalogItemFormSheet` & `BusinessProfileForm` | Search + item form + business profile controllers | — | Explicit `.dispose()` in `State.dispose()` |
| `AppShellScreen` | `AnimatedSwitcher` or `IndexedStack` (instant zero-jank switch) | `0 ms` (`IndexedStack` preserves scroll/state) | N/A |

- Zero `setState()` used for business logic, repository mutations, filtering, or async status. Minimal `setState()` allowed only for ephemeral visual focus/local expansion if not already in BLoC (card expansion lives in `ScheduleBloc.expandedJobIds`, so screens remain cleanly stateless or lifecycle-only!).

---

## 7. Verification & Test Plan (52 Automated Tests)

Run commands during implementation verification:
```bash
flutter analyze
flutter test --reporter expanded
```

### 7.1 Unit, Domain & Real PDF Tests (`test/`)
1. **Cross-Repository Consistency (`fieldquote_store_consistency_test.dart` — 5 tests):**
   - Adding a `Client` increases available clients immediately across `ClientsRepository` and `QuoteBuilder`.
   - Updating `BusinessProfile` propagates immediately to PDF generation and Quote Builder defaults.
   - Creating a `Draft` quote immediately increases `Open Pipeline` KPI and client `linkedQuotesCount`.
   - Approving a `Sent` quote moves dollars from `Open Pipeline` → client `lifetimeBilled` and recalculates `Win Rate %`.
   - Scheduling a job from an `Approved` quote links `scheduledJobId` and increments `jobsTodayCount` / upcoming jobs.
2. **Schedule UseCases & DTO (`schedule_usecases_test.dart`, `schedule_dto_test.dart` — 8 tests):**
   - `ComputeDashboardKpisUseCase` returns seeded KPI totals (`3` approved, `1` declined → `75.0%`, `3` jobs today).
   - `ComputeDashboardKpisUseCase` handles `0` approved & `0` declined cleanly (`0.0%`, no `NaN`).
   - `ComputeDashboardKpisUseCase` ignores tomorrow's jobs in `jobsTodayCount`.
   - `TransitionJobStatusUseCase` allows `scheduled → inProgress` and `inProgress → completed`.
   - `TransitionJobStatusUseCase` throws `ScheduleInvalidTransitionError` on `scheduled → completed` and `completed → inProgress`.
   - `JobChecklistItemDto` round-trips cleanly and supplies safe defaults on empty map.
   - `JobDto` round-trips cleanly and defaults invalid status/date safely.
   - Seeded job dates are strictly relative to injected clock (`DateTime(2030, 6, 15)` test proves zero hardcoded dates).
3. **Quotes UseCases (`calculate_quote_totals_usecase_test.dart`, `transition_quote_status_usecase_test.dart`, `generate_quote_pdf_usecase_test.dart`, `format_quote_share_summary_usecase_test.dart`, `quote_dto_test.dart` — 18 tests):**
   - Exact integer-cent arithmetic (`0.10 + 0.20 == 0.30` with zero floating-point drift).
   - Discount + tax order (`tax` calculated on `subtotal - discount`).
   - Gross profit & gross margin % calculated pre-tax (`(taxable - cost) / taxable * 100`).
   - Zero taxable revenue (100% discount) yields `0.0%` margin (no `NaN`/infinity).
   - Throws `QuoteEmptyItemsError` when `allowEmptyItems: false` and items empty.
   - Throws `QuoteInvalidDiscountError` for `-1` and `101`.
   - Throws `QuoteInvalidTaxError` for `-0.1` and `50.1`.
   - Throws `QuoteInvalidQuantityError` for `0` and `-2`; `QuoteInvalidPriceError` for negative price/cost.
   - Legal transitions (`draft → sent`, `sent → approved`, `sent → declined`).
   - Illegal transitions throw `QuoteInvalidTransitionError` (`draft → approved`, `approved → draft`, `declined → approved`, `sent → draft`).
   - **Real PDF Test 1:** `GenerateQuotePdfUseCase` produces binary bytes starting with ASCII `%PDF-` (`[0x25, 0x50, 0x44, 0x46, 0x2D]`), ending with `%%EOF`, length `> 1500` bytes, `pageCount >= 1`.
   - **Real PDF Test 2:** With `compress: false`, generated PDF body contains company name, license number, quote number, client name, grand total, and payment terms.
   - **Real PDF Test 3 (Confidentiality):** With `compress: false`, internal unit cost, internal cost total, and gross margin % values do **NOT** appear anywhere in the PDF stream.
   - **Real PDF Test 4:** Large 30-row quote spans `>= 2` pages without throwing.
   - **Real PDF Test 5:** Empty line items throws `QuoteEmptyItemsError` cleanly; filename sanitizer strips `/\:*?"<>|`.
   - `FormatQuoteShareSummaryUseCase` includes company license, items, grand total, validity, payment terms, and excludes internal cost/margin.
   - `QuoteLineItemDto` & `QuoteDto` round-trip and null-safe fallbacks.
4. **Clients & Catalog UseCases & DTOs (`validate_client_usecase_test.dart`, `client_dto_test.dart`, `catalog_usecases_test.dart`, `catalog_dto_test.dart` — 8 tests):**
   - `ValidateClientUseCase` accepts valid client, rejects blank name/phone/address, malformed email, and case-insensitive duplicate email (allows self on edit).
   - `ClientDto` round-trip & null fallbacks.
   - `ValidateCatalogItemUseCase` rejects duplicate SKU (case-insensitive), negative price/cost, blank SKU/name; allows self SKU on edit.
   - `ValidateBusinessProfileUseCase` rejects blank company name, bad email, tax `> 50`, validUntil `0`.
   - `CatalogItemDto` & `BusinessProfileDto` round-trip & null fallbacks.

### 7.2 BLoC Tests (`bloc_test` + `mocktail` — 10 tests)
- `schedule_bloc_test.dart` (3): initial load emits loading → jobs + KPIs; `ProgressJobStatusAction` updates status & KPIs; illegal transition emits `ScheduleInvalidTransitionError`.
- `quotes_bloc_test.dart` (3): filter rail filters by `Sent`; `OpenQuotePdfPreviewAction` emits real `%PDF-` preview payload; `DownloadActiveQuotePdfAction` invokes mocked `PdfDownloader` and emits feedback message.
- `quote_builder_bloc_test.dart` (2): inserting `CatalogItemEntity` creates snapshot row and recomputes live totals/margin; submitting empty draft emits `QuoteEmptyItemsError`.
- `clients_bloc_test.dart` (1): search + segment filter narrows directory and duplicate email emits `ClientDuplicateEmailError`.
- `catalog_bloc_test.dart` (1): saving profile persists and emits confirmation toast; duplicate SKU emits `CatalogDuplicateSkuError`.

### 7.3 Widget Tests (3 tests)
- `app_shell_smoke_test.dart`: boots full app at `390×844` with zero overflow exceptions, verifies KPI strip figures, switches across all 4 tabs (`Today`, `Quotes`, `Clients`, `Catalog`).
- `desktop_showcase_wrapper_test.dart`: verifies sidebar + `390×844` bezel renders at `1280×900` and hides cleanly at `390×844`.
- `quote_preview_sheet_test.dart`: verifies `QuoteDocumentPreviewSheet` renders company header, license #, grand total, `Download PDF`, `Copy Summary`, and contains zero text matching `Margin`, `Internal Cost`, or `Gross Profit`.

**Total planned automated tests: `5 + 8 + 18 + 8 + 10 + 3 = 52` tests (exceeds 45+ target).**

---

*End of Tech Spec — Implementation must execute strictly in layer order: `pubspec.yaml` → `core/` → `domain/` → `data/` → `bloc/` → `presentation/` → `test/` → `flutter analyze` & `flutter test`.*
