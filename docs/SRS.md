# SRS (Software Requirements Specification) — FieldQuote

**Product Name:** FieldQuote — Commercial Service Pro CRM, Field Schedule & Instant PDF Quote MVP  
**Package Name:** `fieldquote_pro_mvp`  
**Document Version:** 1.0.0  
**Status:** Baseline Architecture Specification  
**Author:** Tobías Gutiérrez — Mobile Software Engineer  
- GitHub: https://github.com/TobiShakur  
- LinkedIn: https://www.linkedin.com/in/tobias-gutierrez-reboredo-991084279/  
- Email: tobigutierrez26@gmail.com  

---

## 1. INTRODUCTION

### 1.1 System Scope
- **Included in this MVP (In Scope):**
  1. **Today & Field Schedule (`schedule`):** Executive KPI summary strip (`Open Pipeline`, `Win Rate`, `Jobs Today`), chronological job dispatch timeline relative to the current local date, progressive job status workflow (`Scheduled` → `In Progress` → `Completed`), expandable site access/scope notes, and persistent interactive job checklists.
  2. **Quotes, Margin Math & Real PDF Builder (`quotes`):** Filterable quote pipeline (`All`, `Draft`, `Sent`, `Approved`, `Declined`) with numbered estimates (`FQ-2041`–`FQ-2048`), live status transitions (`Send`, `Mark Approved`, `Mark Declined`, `Schedule Job`), full itemized Quote Builder (`Labor`, `Material`, `Equipment` rows with quantity, unit, unit price, and internal unit cost), real-time gross margin calculation, pure-Dart binary PDF document generation (`%PDF-`), faithful in-app Quote Document Preview sheet, one-click `.pdf` file download on Web, and one-click formatted client summary copy for WhatsApp/Email.
  3. **Clients CRM (`clients`):** Searchable client directory filterable by segment (`All`, `Residential`, `Commercial`), full contact and service address profiles, live-computed lifetime billed totals and linked quote/job counts, client detail view with cross-links to quotes/jobs and quick quote creation, and validated client creation/editing forms.
  4. **Pricebook & Business Profile (`catalog`):** Reusable `Service`/`Material`/`Equipment` pricebook with SKU uniqueness validation, CRUD management, unit price/cost margin preview, one-tap insertion into the Quote Builder, and editable Business Profile settings (company name, license number, email, phone, address, default tax rate, default quote validity window, and payment terms) reflected live inside previews, copied summaries, and newly generated PDFs.
  5. **Shared Reactive State Consistency:** Mutations across any module (adding a client, updating business profile, creating/transitioning a quote, scheduling or completing a job) immediately update dependent KPIs, totals, linked counts, and PDF outputs across the application without manual reload.
  6. **Cross-Platform Presentation:** Responsive mobile-first layout (`< 900px` full-bleed) and Desktop Showcase presentation wrapper (`>= 900px` sidebar + `390×844` device bezel) running locally with bundled typography (`Inter` and `JetBrains Mono`) and zero mandatory network dependencies.

- **Excluded from this MVP (Out of Scope):**
  - Multi-user authentication, OAuth/SSO login, role-based cloud permissions, and team seat billing.
  - Remote cloud backend synchronization (REST/GraphQL API, Firebase, Supabase, or multi-device conflict resolution). Data operates deterministically in an in-memory reactive repository seeded relative to the current date on launch.
  - Live payment processing, ACH/credit card capture, invoicing ledgers, partial deposits, or tax filing integrations.
  - Automated outbound SMS, SMTP email delivery, or WhatsApp Business API sending (outbound sharing is handled strictly through native clipboard copy and downloadable PDF files).
  - Live GPS technician tracking, turn-by-turn route optimization, map pins, or push notifications.
  - Digital canvas signature capture on the PDF document (the generated PDF includes a crisp blank acceptance signature block for wet or external e-signature).
  - Multi-currency conversion or multi-language localization (100% English, USD `$` formatted).
  - Recurring maintenance contract auto-generation.

### 1.2 Product Objectives
1. **Eliminate quote-to-PDF friction:** Enable a field contractor to build, verify margin, preview, and export a real, client-ready binary PDF estimate in under 90 seconds from job inspection.
2. **Protect contractor profitability in real time:** Display internal unit cost total, gross profit dollar amount, and gross profit margin percentage live during quote drafting without exposing internal cost data on customer-facing previews, copied summaries, or generated PDFs.
3. **Unify CRM, estimating, and dispatch:** Guarantee single-source-of-truth consistency between client records, approved quotes, scheduled field jobs, and executive KPIs.
4. **Deliver architectural field-readiness:** Provide high-contrast Daylight Architectural Paper readability suitable for bright outdoor job sites, zero full-screen blocking loaders, and instant responsiveness at 60 fps.

---

## 2. PROBLEM DOMAIN

### 2.1 Context and Problem to Solve
Independent commercial and residential service contractors (HVAC, electrical, plumbing, mechanical trades) routinely juggle three disconnected tools while standing on a job site: a phone notes app for inspection checklists, a spreadsheet for labor/material pricing and margin math, and a desktop word processor to assemble PDF proposals hours later.

This fragmentation creates four costly failures:
1. **Slow turnaround loses bids:** Estimates sent 24–48 hours after a walkthrough convert significantly worse than itemized proposals delivered before leaving the driveway.
2. **Invisible margin erosion:** Applying ad-hoc discounts or forgetting material costs causes underpriced jobs that only surface after payroll and supply-house bills clear.
3. **Disconnected scheduling:** Approved quotes stall in email threads instead of translating cleanly into today's dispatch timeline with site notes and technician checklists.
4. **Unprofessional documents:** Informal text-message totals lack company license numbers, validity expiration windows, tax breakdowns, and payment terms, undermining trust with commercial property managers.

**FieldQuote** consolidates client management, reusable pricebook items, real-time margin calculation, real PDF document generation, and daily dispatch scheduling into one cohesive, fast, daylight-legible workflow.

### 2.2 Domain Glossary
Every term below maps 1-to-1 to domain entities in the software architecture:

- **BusinessProfile:** The contractor company's official identity and estimating defaults (company name, trade tagline, contractor license number, email, phone, street address, default tax percentage, default quote validity in days, and payment terms).
- **Client:** A residential homeowner or commercial organization requesting estimates and field services, including contact details, primary property address, and segment classification (`Residential` or `Commercial`).
- **ClientSegment:** Classification enum distinguishing `Residential` and `Commercial` accounts for filtering and portfolio breakdown.
- **CatalogItem:** A reusable pricebook entry representing a standardized service, material, or equipment item with a unique SKU, display name, category, billing unit, customer unit price, and internal unit cost.
- **QuoteLineItemCategory:** Enumeration classifying both catalog entries and quote line items as `Labor`, `Material`, or `Equipment`.
- **Quote:** A numbered commercial proposal (`FQ-XXXX`) issued to a `Client` for a specific job scope, containing itemized `QuoteLineItem` rows, optional discount and tax percentages, validity window, internal/site notes, lifecycle status, and timestamps.
- **QuoteLineItem:** An individual priced row inside a `Quote` referencing category, optional source catalog SKU, description, quantity, unit label, customer-facing unit price, and internal unit cost (never disclosed to the client).
- **QuoteStatus:** Lifecycle state of a `Quote`: `Draft`, `Sent`, `Approved`, or `Declined`.
- **QuoteTotals:** Derived monetary snapshot computed deterministically from a quote's line items, discount percentage, and tax percentage (subtotal, discount amount, taxable amount, tax amount, grand total, internal cost total, gross profit, and gross profit margin percentage).
- **Job:** A scheduled field work order linked to an approved `Quote` (or standalone dispatch entry) with scheduled start time, estimated duration, service address, site access notes, lifecycle status, and technician checklist tasks.
- **JobStatus:** Execution state of a `Job`: `Scheduled`, `InProgress` (`In Progress`), or `Completed`.
- **JobChecklistItem:** An individual toggleable inspection or execution task attached to a `Job` (e.g., verify breaker lock-out, log refrigerant delta-T).
- **DashboardKpis:** Live derived operational snapshot displaying Open Pipeline (`$` total of `Draft` + `Sent` quotes), Win Rate (`%` of `Approved` divided by `Approved + Declined`), and Jobs Today (count of non-cancelled jobs scheduled for the current calendar date).
- **PdfDocumentResult:** Output artifact wrapping the binary `%PDF-` bytes, suggested sanitized file name (e.g., `FieldQuote_FQ-2041_Harborview_Bistro.pdf`), byte length, and page count metadata.

---

## 3. BUSINESS, CLIENT AND USER NEEDS

### 3.1 Business Objectives
- **BO-01 (Speed to Quote):** Reduce estimate creation and PDF export from multi-tool desktop assembly to a single guided mobile/web workflow.
- **BO-02 (Margin Discipline):** Expose exact cost, profit, and margin percentage on every draft quote before issuing it to the customer.
- **BO-03 (Pipeline Clarity):** Provide immediate visibility into open quote value, historical close ratio, and same-day dispatch workload on launch.
- **BO-04 (Document Credibility):** Produce clean, standardized, printable PDF proposals reflecting live company licensing, tax rules, expiration dates, and payment terms.
- **BO-05 (Portfolio Demonstrability):** Deliver an instantly interactive, self-contained product experience with realistic relative seed data and zero sign-up barriers.

### 3.2 System Actors and Roles
- **Service Contractor / Field Estimator (Primary Actor — Full Read/Write):**
  - Owner-operator, estimator, or lead technician using FieldQuote on mobile in the field or desktop in the office.
  - Permissions: Full create, read, update, and status-transition permissions across `DashboardKpis`, `Jobs`, `Quotes`, `PDF Exports`, `Clients`, `CatalogItems`, and `BusinessProfile`.
- **End Client (Indirect / Recipient Actor — No Direct Login in MVP):**
  - Commercial facility manager or residential homeowner who receives the exported `.pdf` proposal or WhatsApp/Email formatted summary outside the application.
  - Never sees internal unit costs, total internal cost, gross profit dollars, or gross profit margin percentages.
- **System Evaluator / Reviewer (Read/Interactive Demo Actor):**
  - Explores the live portfolio showcase on desktop (`>= 900px`) or mobile viewport with pre-seeded relative data and exercises end-to-end quote building, real PDF download, checklist toggling, CRM creation, and pricebook updates.

### 3.3 Core Business Processes
1. **Daily Operations & Field Dispatch (`schedule`):** Review same-day KPIs, inspect the chronological dispatch timeline grouped by Today/Upcoming/Completed, expand site notes, check off job checklist items, and advance job status from `Scheduled` to `In Progress` to `Completed`.
2. **Estimating & Quote Lifecycle Management (`quotes`):** Filter quotes by lifecycle status, create or edit itemized `Draft` quotes using manual rows or one-tap Pricebook inserts, review live margin math, transition quotes (`Draft` → `Sent` → `Approved`/`Declined`), and convert any `Approved` quote into a scheduled `Job`.
3. **Real PDF Assembly & Client Sharing (`quotes`):** Render a binary `%PDF-` proposal with live `BusinessProfile` and `Client` metadata, inspect it inside the in-app Quote Document Preview sheet, download the `.pdf` file on Web, or copy a clean customer-ready text summary to the clipboard.
4. **Client Relationship Management (`clients`):** Search and segment residential/commercial accounts, inspect lifetime billed value and linked record counts, drill into client-specific quotes/jobs, add new validated clients, or edit existing contact records.
5. **Pricebook Standardization & Business Configuration (`catalog`):** Maintain reusable SKUs with standard prices and internal unit costs, push catalog items directly into an active quote draft, and configure company header, license, tax, validity, and payment terms globally.

---

## 4. SYSTEM USE CASES (MVP)

### 4.1 Detailed Use Case Catalog

#### CU-01: Inspect Today's KPIs and Dispatch Timeline
- **Primary Actor:** Service Contractor
- **Preconditions:** Application has launched and seeded initial relative records into the shared store.
- **Happy Path:**
  1. The user lands on the `Today` tab.
  2. The system displays the 3-metric KPI strip (`Open Pipeline`, `Win Rate`, `Jobs Today`) formatted with tabular numerals and concise sub-labels (`Sent` + `Draft` breakdown, decided ratio, completed count).
  3. The system lists jobs ordered chronologically relative to the current date, grouped into `Today`, `Upcoming`, and `Completed` sections.
  4. The user taps a job card to expand its site access notes and checklist items.
- **Alternative & Error Flows:**
  - *3a. No jobs exist for the current date:* The `Today` section displays an inline empty-state message with a quick action button to open the `Quotes` tab and schedule an approved quote.
  - *4a. Store load fails unexpectedly:* The system emits a typed error and renders a clean inline retry banner without displaying a full-screen blocking black overlay.
- **Postconditions:** Today's schedule and KPI figures accurately reflect current shared repository state.

#### CU-02: Progress Job Status and Toggle Checklist Items
- **Primary Actor:** Service Contractor
- **Preconditions:** At least one `Job` exists on the schedule timeline.
- **Happy Path:**
  1. The user taps the primary status progression button on a `Scheduled` job (`Start Job`).
  2. The system validates the forward state transition (`Scheduled` → `InProgress`), records the updated status in the repository, and updates the job badge and progress counter.
  3. The user expands the job card and taps a checklist item checkbox.
  4. The system toggles `isCompleted`, persists the item inside the repository, and updates the card's completion ratio (e.g., `2/4 done`).
  5. When ready, the user taps `Mark Completed` to transition `InProgress` → `Completed`.
- **Alternative & Error Flows:**
  - *2a. Invalid transition requested (e.g., attempting to regress `Completed` → `InProgress` or skip `Scheduled` → `Completed`):* The system rejects the change, emits `ScheduleInvalidTransitionError`, and displays a clear alert dialog explaining the permitted transition order.
  - *3a. Job record not found:* The system emits `ScheduleJobNotFoundError` and refreshes the timeline.
- **Postconditions:** Job status and checklist completion persist across tab switches and update client lifetime billed totals and KPI completion counts immediately.

#### CU-03: Filter and Inspect Quote Pipeline
- **Primary Actor:** Service Contractor
- **Preconditions:** Quotes repository is initialized (`FQ-2041`–`FQ-2048` seeded on launch).
- **Happy Path:**
  1. The user navigates to the `Quotes` tab.
  2. The system renders the status filter rail (`All`, `Draft`, `Sent`, `Approved`, `Declined`) with live counts per status.
  3. The user selects a filter chip (e.g., `Sent`).
  4. The system immediately filters visible quote cards ordered by most recently updated / descending quote number, showing quote number, title, client name, grand total, valid-until status, and status pill.
- **Alternative & Error Flows:**
  - *4a. Selected filter has zero matching quotes:* The system shows an architectural empty state with a `Reset Filter` button and a `New Quote` CTA.
- **Postconditions:** Only quotes matching the selected status are rendered; tab filter state persists while switching tabs.

#### CU-04: Create or Edit an Itemized Quote with Live Margin Math
- **Primary Actor:** Service Contractor
- **Preconditions:** At least one `Client` exists (or user creates one inline via the quick-add flow). `BusinessProfile` defaults are loaded.
- **Happy Path:**
  1. The user taps `New Quote` (or `Edit` on an existing `Draft` quote).
  2. The system opens the Quote Builder pre-populated with default tax percentage, valid-until days, and payment terms from `BusinessProfile` (or the existing draft data).
  3. The user selects a `Client` (or triggers inline `Add Client`), enters a quote title, optional site address, notes, valid-until days, discount percentage, and tax percentage.
  4. The user adds one or more itemized rows (`Labor`, `Material`, or `Equipment`) manually or via one-tap `Insert from Pricebook`, specifying quantity, unit, unit price, and internal unit cost.
  5. On every input change, the system executes `CalculateQuoteTotalsUseCase` using exact integer-cent rounding and displays live subtotal, discount, tax, grand total, internal cost total, gross profit, and gross profit margin percentage.
  6. The user taps `Save Draft`.
  7. The system validates invariants, assigns the next sequential quote number (`FQ-2049`, etc.) for new quotes, persists the quote in the shared store, and closes the builder.
- **Alternative & Error Flows:**
  - *6a. No client selected:* Emits `QuoteClientRequiredError` with actionable message.
  - *6b. Zero line items:* Emits `QuoteEmptyItemsError` preventing empty proposal creation.
  - *6c. Discount `< 0%` or `> 100%`:* Emits `QuoteInvalidDiscountError`.
  - *6d. Tax `< 0%` or `> 50%`:* Emits `QuoteInvalidTaxError`.
  - *6e. Line item quantity `<= 0` or unit price `< 0` / unit cost `< 0`:* Emits `QuoteInvalidQuantityError` or `QuoteInvalidPriceError`.
  - *1a. User attempts to edit a non-`Draft` quote (`Sent`, `Approved`, `Declined`):* Editing is disabled; system enforces `QuoteInvalidTransitionError` if attempted programmatically.
- **Postconditions:** Saved draft quote appears in `Quotes` (`All` and `Draft`), updates `Open Pipeline` on `Today`, and increments the selected client's linked quote count.

#### CU-05: Transition Quote Status and Schedule Job
- **Primary Actor:** Service Contractor
- **Preconditions:** Target `Quote` exists in the repository.
- **Happy Path:**
  1. From a `Draft` quote card or preview, the user taps `Send` (`Draft` → `Sent`).
  2. From a `Sent` quote, the user taps `Mark Approved` (`Sent` → `Approved`) or `Mark Declined` (`Sent` → `Declined`).
  3. On an `Approved` quote without a linked job, the user taps `Schedule Job`.
  4. The system creates a new `Job` linked to `quote.id` and `client.id`, scheduled for the next open slot relative to the current date (default next day `09:00` or selected date/time picker inside sheet), pre-fills the service address and scope checklist, links `scheduledJobId` on the quote, and switches action label to `View Scheduled Job`.
- **Alternative & Error Flows:**
  - *1a. Attempt to send a quote with zero line items:* Blocked with `QuoteEmptyItemsError`.
  - *2a. Illegal status jump (e.g., `Draft` → `Approved` directly, or `Declined` → `Approved`, or `Approved` → `Draft`):* Rejected with `QuoteInvalidTransitionError`.
  - *3a. Quote already linked to a scheduled job:* Rejected with `QuoteAlreadyScheduledError`.
- **Postconditions:** Quote status, client lifetime billed total (when `Approved`), `Win Rate`, `Open Pipeline`, and `Jobs Today`/timeline reflect the updated state synchronously.

#### CU-06: Generate, Preview, and Download Real PDF Quote
- **Primary Actor:** Service Contractor
- **Preconditions:** Target `Quote` contains at least one valid line item and references an existing `Client` and `BusinessProfile`.
- **Happy Path:**
  1. The user taps `Preview PDF` on a quote card or inside the Quote Builder (for saved quotes).
  2. The system calls `GenerateQuotePdfUseCase` using the pure-Dart `pdf` package, composing company header, license number, contact info, quote number, status pill, issue date, valid-until date, client block, site address, itemized table grouped/labeled by category (**strictly excluding internal unit cost and gross margin**), subtotal, discount, tax, grand total, payment terms, and signature acceptance block.
  3. The system verifies non-empty binary `%PDF-` bytes and opens the in-app **Quote Document Preview** sheet displaying the faithful architectural paper document layout, sanitized file name, byte size, and page count.
  4. The user taps `Download PDF`.
  5. On Web, the platform downloader constructs a `Blob` (`application/pdf`), creates an object URL via `package:web`, triggers an anchor download, revokes the URL safely, and displays a confirmation snackbar.
- **Alternative & Error Flows:**
  - *2a. PDF engine throws or quote has zero items:* System emits `PdfGenerationError` or `QuoteEmptyItemsError`, displays error dialog with clear retry message, and keeps the previous view intact.
  - *5a. Running on a non-Web/unsupported stub target:* Returns `PdfDownloadUnsupported` gracefully and displays an informational snackbar explaining that browser download is available on Web (in-app preview remains fully usable).
- **Postconditions:** Valid binary `%PDF-` artifact generated and downloaded (on Web); zero internal cost/margin values leaked into customer output.

#### CU-07: Copy Formatted WhatsApp / Email Client Summary
- **Primary Actor:** Service Contractor
- **Preconditions:** Target `Quote` and associated `Client` and `BusinessProfile` exist.
- **Happy Path:**
  1. The user taps `Copy Summary` on a quote card or inside the Quote Document Preview sheet.
  2. The system formats a clean plain-text summary containing company header & license, quote number, title, customer-facing line items, subtotal, discount, tax, grand total, valid-until date, and payment terms (**zero internal cost or margin data**).
  3. The system writes the formatted string via `Clipboard.setData`.
  4. The system displays a confirmation snackbar: `"Quote summary copied for WhatsApp / Email."`
- **Alternative & Error Flows:**
  - *2a. Quote has no line items:* Blocked with `QuoteEmptyItemsError`.
- **Postconditions:** Formatted customer-safe text resides in the device clipboard.

#### CU-08: Search, Filter, and Inspect Clients CRM
- **Primary Actor:** Service Contractor
- **Preconditions:** Clients repository is initialized.
- **Happy Path:**
  1. The user navigates to the `Clients` tab.
  2. The user filters by segment (`All`, `Residential`, `Commercial`) and/or types a search query matching name, company contact, email, phone, or address.
  3. Each client card shows name, segment badge, contact summary, address, live-computed lifetime billed total, and linked quotes/jobs count.
  4. Tapping a client card opens the **Client Detail** bottom sheet showing full profile details, linked quotes (tap to preview), linked jobs, and a `New Quote for Client` quick action.
- **Alternative & Error Flows:**
  - *2a. No matches for query/segment:* Displays an empty state with `Clear Filters` and `Add Client` actions.
- **Postconditions:** Read-only inspection leaves repository untouched; `New Quote for Client` launches Quote Builder pre-bound to that client.

#### CU-09: Add or Edit a Client Account
- **Primary Actor:** Service Contractor
- **Preconditions:** User triggers `Add Client` from the `Clients` tab or inline from the Quote Builder, or `Edit` from Client Detail.
- **Happy Path:**
  1. The system opens the `Add / Edit Client` bottom sheet.
  2. The user enters full/company name, segment (`Residential` / `Commercial`), primary contact name (optional for residential, helpful for commercial), email, phone, and property address.
  3. The user taps `Save Client`.
  4. The system validates non-empty name, valid email format, non-empty phone, and non-empty property address, checks for duplicate email across other clients, persists the client in the shared store, and closes the sheet.
- **Alternative & Error Flows:**
  - *4a. Required field blank or malformed email:* Emits `ClientValidationError` with exact human-readable field guidance; sheet remains open with inputs preserved.
  - *4b. Email matches another existing client (case-insensitive):* Emits `ClientDuplicateEmailError`.
- **Postconditions:** Client immediately appears in the directory and Quote Builder client picker.

#### CU-10: Manage Pricebook Catalog Items & One-Tap Quote Insert
- **Primary Actor:** Service Contractor
- **Preconditions:** User is on the `Catalog` tab (`Pricebook` view).
- **Happy Path:**
  1. The user browses or filters reusable items by category (`All`, `Labor`, `Material`, `Equipment`) or search text.
  2. The user taps `Add Item` (or edits an existing item), enters SKU, name, category, unit (e.g., `hr`, `ea`, `kit`), unit price, and internal unit cost.
  3. The system displays live unit gross margin percentage preview and validates SKU uniqueness and positive/non-negative pricing.
  4. On save, the item is persisted in the shared store.
  5. Tapping `Add to Quote` (either from Catalog or from inside the Quote Builder picker) inserts a snapshot `QuoteLineItem` into the active draft quote (copying values so future catalog price changes never silently mutate historical quotes).
- **Alternative & Error Flows:**
  - *3a. Duplicate SKU (case-insensitive):* Emits `CatalogDuplicateSkuError`.
  - *3b. Blank SKU/name/unit or negative price/cost:* Emits `CatalogValidationError`.
  - *Delete flow:* Deleting an item removes it from future inserts without breaking existing historical quotes (because quotes store line-item snapshots).
- **Postconditions:** Catalog reflects updates immediately; Quote Builder picker shows new/edited items.

#### CU-11: Update Business Profile Settings
- **Primary Actor:** Service Contractor
- **Preconditions:** User switches to the `Business Profile` section inside the `Catalog` tab.
- **Happy Path:**
  1. The system renders pre-filled settings for company name, trade tagline, license number, email, phone, address, default tax percentage, default quote validity days, and payment terms.
  2. The user modifies fields (e.g., license number or default tax rate `8.25%` → `9.0%`) and taps `Save Profile`.
  3. The system validates non-empty company name, valid email, tax rate (`0%–50%`), and validity days (`1–365`).
  4. The system persists the updated `BusinessProfile` in the shared store and shows confirmation feedback.
- **Alternative & Error Flows:**
  - *3a. Validation failure:* Emits `BusinessProfileValidationError` with exact field explanation; changes are not persisted.
- **Postconditions:** All subsequent Quote Builder defaults, Quote Document Previews, copied summaries, and freshly generated PDFs immediately reflect the updated profile.

### 4.2 System Use Case & Flow Diagram

```mermaid
flowchart LR
    Contractor["Service Contractor"]
    Reviewer["System Evaluator / Demo User"]
    Recipient["End Client (PDF / Summary Recipient)"]

    subgraph FieldQuote["FieldQuote MVP System"]
        CU01["CU-01: Inspect KPIs & Schedule"]
        CU02["CU-02: Progress Job & Checklists"]
        CU03["CU-03: Filter Quote Pipeline"]
        CU04["CU-04: Build Quote & Live Margin"]
        CU05["CU-05: Transition Quote / Schedule Job"]
        CU06["CU-06: Generate, Preview & Download PDF"]
        CU07["CU-07: Copy WhatsApp/Email Summary"]
        CU08["CU-08: Search & Inspect Clients"]
        CU09["CU-09: Add / Edit Client"]
        CU10["CU-10: Manage Pricebook & Insert"]
        CU11["CU-11: Update Business Profile"]
    end

    Contractor --> CU01
    Contractor --> CU02
    Contractor --> CU03
    Contractor --> CU04
    Contractor --> CU05
    Contractor --> CU06
    Contractor --> CU07
    Contractor --> CU08
    Contractor --> CU09
    Contractor --> CU10
    Contractor --> CU11

    Reviewer --> CU01
    Reviewer --> CU04
    Reviewer --> CU06
    Reviewer --> CU08
    Reviewer --> CU10

    CU05 -->|"Creates linked Job"| CU01
    CU09 -->|"Supplies Client"| CU04
    CU10 -->|"Inserts snapshot row"| CU04
    CU11 -->|"Provides defaults & header"| CU04
    CU11 -->|"Provides PDF header & terms"| CU06
    CU06 -.->|"Binary .pdf file"| Recipient
    CU07 -.->|"Plain-text summary"| Recipient
```

---

## 5. SYSTEM REQUIREMENTS

### 5.1 Functional Requirements (Verifiable Business Rules)
- **RF-01:** On launch, the system shall seed 8 quotes (`FQ-2041`–`FQ-2048`), 6 clients (3 `Residential`, 3 `Commercial`), 12 pricebook catalog items (`Labor`, `Material`, `Equipment`), 5 jobs (3 scheduled on the current date covering `Scheduled`, `In Progress`, and `Completed`, plus 2 upcoming), and 1 `BusinessProfile`, computing **all dates dynamically relative to `DateTime.now()`**.
- **RF-02:** `Open Pipeline` KPI shall equal the sum of `grandTotal` across all `Draft` and `Sent` quotes, displaying a breakdown caption of `Sent` and `Draft` subtotals.
- **RF-03:** `Win Rate` KPI shall equal `(approvedCount / (approvedCount + declinedCount)) * 100`, rounded cleanly and returning `0%` safely when `approvedCount + declinedCount == 0`.
- **RF-04:** `Jobs Today` KPI shall count all `Job` records whose `scheduledStart` falls on the same local calendar year, month, and day as the injected clock date, displaying how many are `Completed`.
- **RF-05:** Job status progression shall strictly allow `Scheduled` → `InProgress` → `Completed`; skipping states or regressing status shall emit `ScheduleInvalidTransitionError`.
- **RF-06:** Checklist item toggles shall persist immediately in the shared repository and display accurate completion ratios (`done/total`) on both collapsed and expanded job cards.
- **RF-07:** Quote numbers shall follow `FQ-XXXX` sequential format starting from the highest existing numeric suffix (`FQ-2049` for the first newly created quote).
- **RF-08:** `CalculateQuoteTotalsUseCase` shall compute exact integer-cent arithmetic: `subtotal = sum(round(qty * unitPrice))`, `discountAmount = round(subtotal * discountPercent / 100)`, `taxableAmount = subtotal - discountAmount`, `taxAmount = round(taxableAmount * taxPercent / 100)`, `grandTotal = taxableAmount + taxAmount`, `internalCostTotal = sum(round(qty * unitCost))`, `grossProfit = taxableAmount - internalCostTotal`, and `grossMarginPercent = taxableAmount > 0 ? (grossProfit / taxableAmount) * 100 : 0.0` (calculated pre-tax on net revenue).
- **RF-09:** The system shall reject saving or sending any quote with zero line items (`QuoteEmptyItemsError`), missing client (`QuoteClientRequiredError`), discount outside `[0, 100]` (`QuoteInvalidDiscountError`), tax outside `[0, 50]` (`QuoteInvalidTaxError`), quantity `<= 0` (`QuoteInvalidQuantityError`), or negative unit price/cost (`QuoteInvalidPriceError`).
- **RF-10:** Quote lifecycle transitions shall strictly enforce: `Draft` → `Sent`, `Sent` → `Approved`, `Sent` → `Declined`; all other transitions shall throw `QuoteInvalidTransitionError`.
- **RF-11:** Only `Draft` quotes may be edited. Calling edit on `Sent`, `Approved`, or `Declined` quotes shall be disallowed in UI and rejected with `QuoteInvalidTransitionError`.
- **RF-12:** An `Approved` quote without a linked job may be scheduled via `Schedule Job`, which creates a linked `Job` with default checklist items and updates the quote's `scheduledJobId`. Attempting to schedule an already-scheduled or non-approved quote shall emit `QuoteAlreadyScheduledError` or `QuoteInvalidTransitionError`.
- **RF-13:** `GenerateQuotePdfUseCase` shall generate valid binary PDF bytes starting with the ASCII `%PDF-` header and ending with `%%EOF`, containing company name, license number, email, phone, address, quote number, status, issue date, valid-until date, client name/address/contact, itemized table (category, description, qty, unit, unit price, line total), subtotal, discount, tax, grand total, payment terms, and signature block.
- **RF-14:** Customer-facing Quote Document Preview sheets, copied WhatsApp/Email summaries, and generated PDFs shall **never** include `unitCost`, `internalCostTotal`, `grossProfit`, or `grossMarginPercent`.
- **RF-15:** On Web builds, `Download PDF` shall initiate a real browser `.pdf` file download using `package:web` (`Blob` + `URL.createObjectURL` + anchor click + URL revocation), with zero usage of deprecated `dart:html`.
- **RF-16:** `Copy Summary` shall write a cleanly formatted plain-text client quote summary via `Clipboard.setData` and trigger a confirmation snackbar.
- **RF-17:** The Clients directory shall filter case-insensitively across `name`, `contactName`, `email`, `phone`, and `propertyAddress`, intersected with `ClientSegment` (`All`, `Residential`, `Commercial`).
- **RF-18:** Each client's `lifetimeBilled` total shall be computed dynamically as the sum of `grandTotal` across all `Approved` quotes linked to that client; `linkedQuotesCount` and `linkedJobsCount` shall be computed dynamically from the shared store.
- **RF-19:** Client creation/editing shall enforce non-empty name, phone, and address, valid email format (`ClientValidationError`), and case-insensitive email uniqueness (`ClientDuplicateEmailError`).
- **RF-20:** Pricebook catalog creation/editing shall enforce non-empty SKU, name, and unit, non-negative unit price and cost (`CatalogValidationError`), and case-insensitive SKU uniqueness (`CatalogDuplicateSkuError`).
- **RF-21:** Inserting a `CatalogItem` into a `Quote` shall copy its category, SKU, name, unit, unit price, and internal unit cost as an independent snapshot so subsequent catalog edits/deletions never mutate existing quotes.
- **RF-22:** Updating `BusinessProfile` shall enforce non-empty company name, valid email, default tax in `[0, 50]`, and default validity days in `[1, 365]` (`BusinessProfileValidationError`).
- **RF-23:** Any change to `BusinessProfile`, `Clients`, `CatalogItems`, `Quotes`, or `Jobs` shall propagate reactively to every active tab so KPIs, preview headers, linked counts, and PDF outputs stay 100% consistent.
- **RF-24:** All interactive domain errors shall be represented as Dart 3 `sealed class` hierarchies exposing user-friendly `dialogTitle` and `dialogText` strings.

### 5.2 Non-Functional Requirements (Quality, Security & Compliance)
- **RNF-01 (Performance & Frame Budget):** Frame rendering shall maintain 60 fps during scrolling, filtering, and quote line-item edits. Live margin calculations shall execute synchronously in `< 1 ms`. Binary PDF generation for typical quotes (`1–30` line items) shall complete in `< 500 ms` on desktop/mobile Web without freezing the shell UI.
- **RNF-02 (Loading UX & Responsiveness):** Full-screen black blocking modal loaders are strictly prohibited. Actions such as PDF generation/download use inline button spinners; list refreshes use non-blocking progress feedback. Initial web boot renders a styled `#initial-loader` dismissed via a custom `app-ready` window event dispatched after the first Flutter frame.
- **RNF-03 (Accessibility & Visual Contrast):** Daylight Architectural Paper light theme (`#F7F6F2` ground, `#FFFFFF` surface, `#EFECE6` inset, `#E2DFD7` hairlines, `#16181D` primary ink, `#525866` secondary ink, `#7D8494` muted metadata, `#0F766E` Workshop Teal accent). White text on `#0F766E` guarantees `5.47:1` contrast (exceeds WCAG 2.1 AA `4.5:1`). All numeric figures use tabular numerals (`FontFeature.tabularFigures()`). Web initializes `SemanticsBinding.instance.ensureSemantics()` at startup for screen-reader and accessibility tree support.
- **RNF-04 (Offline Self-Containment):** Fonts (`Inter` and `JetBrains Mono`) are bundled locally under `assets/fonts/`. Zero external font CDNs, zero remote image dependencies, and zero external network calls are required for full functionality.
- **RNF-05 (Data Privacy & Margin Confidentiality):** Internal cost data (`unitCost`, `internalCostTotal`, `grossProfit`, `grossMarginPercent`) is strictly excluded from all customer-facing export pipelines (PDF, Preview Sheet, Clipboard Summary).
- **RNF-06 (Code Quality & Strict Isolation):** 100% `flutter_bloc` state management; pure-Dart BLoC files (zero `package:flutter/material.dart` imports); zero `print()` statements; zero `withOpacity()` deprecated calls (use `.withValues(alpha: ...)`); zero `dart:html` imports; zero hardcoded calendar dates.
- **RNF-07 (Input Safety & PDF Sanitization):** Exported `.pdf` filenames strip unsafe filesystem/path characters (`/\:*?"<>|`) and whitespace bursts. Clipboard and PDF strings handle empty optional notes cleanly without throwing null-pointer exceptions.
- **RNF-08 (Store & Platform Compliance):**
  - *Apple App Store / Google Play:* No user-generated public social feed, chat, or account login exists in MVP; therefore UGC moderation (Guideline 1.2) and cloud account deletion (Guideline 5.1.1(v)) are not triggered. No camera, microphone, contacts, or GPS runtime permissions are requested in MVP.
  - *Web Desktop Showcase:* At viewport width `>= 900px`, the app renders inside `DesktopShowcaseWrapper` (left sidebar `390–410px`, right `390×844` rounded bezel radius `44px`) with nested overlays/dialogs/sheets constrained cleanly within the phone frame via `LayoutBuilder`.
- **RNF-09 (Maintainability & Testability):** Strict Feature-First Clean Architecture (`domain/`, `data/`, `presentation/`) with abstract repository contracts, pure-Dart use cases, injected clock function, and automated verification suite targeting 45+ passing unit, PDF binary verification, `bloc_test`, and widget tests with zero analyzer warnings.

---

## 6. TECH STACK AND BASE ARCHITECTURE

- **Framework & Language:** Flutter (Material 3 light theme) & Dart 3 (`sdk: ^3.14.0`).
- **State Management:** Strictly 100% `flutter_bloc` (`Bloc` + `Equatable` + `meta`). Pure-Dart BLoC layer (`*_actions.dart`, `*_state.dart`, `*_bloc.dart`) with zero UI/Material imports.
- **Architecture Style:** Feature-First Clean Architecture (`lib/core/` + `lib/features/{schedule,quotes,clients,catalog}/{domain,data,presentation}/`).
- **Shared Reactive Data Layer:** Singleton in-memory `FieldQuoteStore` holding normalized DTO records, dynamic relative seed generator keyed to an injected `DateTime Function() clock`, and broadcast `Stream<DataChangeEvent>` for decoupled cross-feature synchronization (zero BLoC-to-BLoC direct coupling).
- **Packages:**
  - `flutter_bloc` — BLoC state management and widget bindings (`BlocProvider`, `BlocBuilder`, `BlocListener`).
  - `equatable` — Value equality for entities, actions, and immutable states.
  - `intl` — Locale-safe currency (`USD`) and date/time formatting.
  - `pdf` — Pure-Dart binary PDF document generator (`%PDF-` bytes, zero native/platform plugin dependency).
  - `meta` — `@immutable` and `@visibleForTesting` annotations in pure-Dart layers.
  - `web` — Modern `dart:js_interop`-compatible browser APIs for `app-ready` loader event and `.pdf` Blob downloads (strictly behind conditional imports).
  - `bloc_test` & `mocktail` — Dev dependencies for deterministic BLoC transition, repository contract, and use-case tests.
- **Typography & Assets:** Locally bundled `Inter` (`Regular` 400, `Medium` 500, `SemiBold` 600) and `JetBrains Mono` (`Regular` 400, `Medium` 500) in `assets/fonts/`.
- **Web Entrypoint:** `web/index.html` `#initial-loader` dismissed via `app-ready` event + `SemanticsBinding.instance.ensureSemantics()` on web builds.

---

*End of SRS — Next step: review `docs/TECH_SPEC.md` for exact Dart signatures, file map, UI specifications, and the 52-test verification plan.*
