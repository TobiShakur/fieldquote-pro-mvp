# FieldQuote

**Offline-first commercial service CRM, field schedule, and instant PDF estimate builder in Flutter & Dart 3.**

![Flutter](https://img.shields.io/badge/Flutter-3.x-0F766E?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14-16181D?style=flat-square&logo=dart&logoColor=white)
![State](https://img.shields.io/badge/State-flutter__bloc-525866?style=flat-square)
![Architecture](https://img.shields.io/badge/Architecture-Clean%20Architecture-0F766E?style=flat-square)
![PDF](https://img.shields.io/badge/PDF-Pure--Dart%20Unicode%20TTF-15803D?style=flat-square)
![Tests](https://img.shields.io/badge/Tests-73%20passing-15803D?style=flat-square)
[![CI](https://github.com/TobiShakur/fieldquote-pro-mvp/actions/workflows/deploy.yml/badge.svg)](https://github.com/TobiShakur/fieldquote-pro-mvp/actions/workflows/deploy.yml)
[![Live Demo](https://img.shields.io/badge/Live%20Demo-GitHub%20Pages-0F766E?style=flat-square)](https://tobishakur.github.io/fieldquote-pro-mvp/)

**[Try the Interactive Live Demo](https://tobishakur.github.io/fieldquote-pro-mvp/)**

## Product Walkthrough

![FieldQuote walkthrough preview](docs/demo/fieldquote_preview.gif)

**[Watch full 30s HD walkthrough (MP4)](docs/demo/fieldquote_showcase.mp4)**

---

## TL;DR

FieldQuote gives commercial HVAC, electrical, and plumbing contractors one calm, daylight-legible mobile workspace to run today's dispatch timeline, track customer accounts, manage a flat-rate pricebook, draft itemized quotes with live gross margin checks, and export real client-ready `%PDF-` estimates — with internal unit costs and margins strictly isolated from customer outputs.

Built as a portfolio MVP with zero runtime network dependencies, bundled `Inter` and `JetBrains Mono` fonts, strict `flutter_bloc` separation, integer-cent financial math, and a responsive `390×844` desktop showcase frame (`width >= 900px`).

---

## Screenshots

| Desktop Showcase | Today Schedule | Quotes Pipeline |
| :---: | :---: | :---: |
| ![Desktop Showcase](docs/screenshots/00_desktop_showcase.png) | ![Today Schedule](docs/screenshots/01_today_schedule.png) | ![Quotes Pipeline](docs/screenshots/02_quotes_pipeline.png) |
| **Quote Builder** | **Quote Document Preview** | **Clients CRM** |
| ![Quote Builder](docs/screenshots/03_quote_builder.png) | ![PDF Preview](docs/screenshots/04_pdf_preview.png) | ![Clients CRM](docs/screenshots/05_clients_crm.png) |

---

## Architecture

Feature-first Clean Architecture with pure-Dart `domain/`, null-safe `data/`, and UI-free `presentation/bloc/` layers synchronized through a single reactive in-memory `FieldQuoteStore` (zero BLoC-to-BLoC coupling):

```mermaid
flowchart LR
  UI["Screens & Sheets"] --> BLOC["Pure-Dart BLoCs\n(Schedule / Quotes / Builder / Clients / Catalog)"]
  BLOC --> UC["Domain Use Cases\n(Totals / PDF / KPIs / Validation)"]
  UC --> REPO["Repository Contracts"]
  REPO --> DATA["Local Repositories & Safe DTOs"]
  DATA --> STORE["FieldQuoteStore\n(Broadcast Change Stream)"]
  STORE -. "Scoped events" .-> DATA
  BLOC --> PLAT["Conditional Platform Bridges\n(PDF Download / Link Allowlist / App Ready)"]
```

---

## Engineering Highlights

- **Integer-cent monetary math:** `CalculateQuoteTotalsUseCase`, `ComputeDashboardKpisUseCase`, and `LocalClientsRepository` accumulate exact integer cents (`toCents` / `fromCents`) with strict `isFinite`, quantity (`<= 10,000`), unit price (`<= $10,000,000`), line-item count (`<= 200`), and cent overflow bounds (`DomainBounds`).
- **Real binary `%PDF-` bytes with bundled Unicode TTF fonts:** `GenerateQuotePdfUseCase` produces downloadable US Letter PDF bytes entirely in Dart using `package:pdf`, injected via a cached pure-Dart `PdfFontLoader` (`Inter-Regular`, `Inter-SemiBold`, `JetBrainsMono-Regular`) so Unicode text such as `José García — 50°F` renders with zero Helvetica fallback warnings.
- **Strict internal margin confidentiality:** Internal `unitCost`, `internalCostTotal`, `grossProfit`, and `grossMarginPercent` are tracked live inside the sticky Quote Builder footer and Pricebook, and excluded from `QuoteDocumentPreviewSheet`, `FormatQuoteShareSummaryUseCase`, and generated PDF streams — enforced by uncompressed-stream regression tests.
- **Reactive single-source-of-truth store:** `FieldQuoteStore` propagates profile edits, quote status transitions, client renames, and scheduled jobs across tabs via targeted broadcast events (`clients`, `quotes`, `jobs`, `catalog`, `profile`), refreshing open PDF previews on change.
- **Cross-platform security & CSP hardening:** External link launcher enforces a strict lowercase `https://` / `mailto:` allowlist with CRLF/control rejection; PDF/share sanitizers strip C0/C1 controls, zero-width chars, and bidi overrides; web downloads sanitize `.pdf` names and defer `URL.revokeObjectURL` by 2s; `web/index.html` externalizes `loader.css` / `loader.js` with a referrer policy and CSP meta tag built against `--no-web-resources-cdn`.
- **100% `flutter_bloc`, zero `Provider`/`Riverpod`:** Concurrent double-submit guards protect all async mutations; `ModalRoute.of(context)?.isCurrent == true` guards eliminate duplicate modal error dialogs; every numeric figure renders with `FontFeature.tabularFigures()`.
- **Relative seed clock & accessibility:** All mock dates derive dynamically from `DateTime.now()` so the demo timeline never goes stale; explicit `Semantics` labels cover navigation tabs, controls, and live regions; `kIsWeb` enables `SemanticsBinding.instance.ensureSemantics()`.

---

## Project Structure

```text
fieldquote_pro_mvp/
├── assets/fonts/                  # Local Inter (400/500/600) & JetBrains Mono (400/500) TTFs
├── docs/                          # SRS.md, TECH_SPEC.md, DESIGN_SPEC.md, screenshots/
├── lib/
│   ├── app.dart                   # DI wiring, cached rootBundle PdfFontLoader, store lifecycle
│   ├── main.dart                  # Web semantics bootstrap + app-ready post-frame dispatch
│   ├── core/
│   │   ├── data/                  # FieldQuoteStore, FieldQuoteSeedData, DataChangeEvent
│   │   ├── errors/                # Base FieldQuoteError contract
│   │   ├── platform/              # package:web bridges + https/mailto allowlist validator
│   │   ├── theme/                 # Daylight Architectural Paper tokens, text styles, spacing
│   │   ├── utils/                 # CurrencyFormatter, DateFormatter, DomainBounds, sanitizer
│   │   └── widgets/               # DesktopShowcaseWrapper, AppShellScreen, MarginIndicatorBar
│   └── features/
│       ├── schedule/              # Today KPIs, drafting timeline rail, checklists
│       ├── quotes/                # Pipeline ledger, QuoteBuilderScreen, PDF preview & export
│       ├── clients/               # Directory, search/segment filters, history detail sheet
│       └── catalog/               # Flat-rate Pricebook SKUs & Business Profile editor
├── test/                          # Unit, DTO, BLoC, PDF Unicode/confidentiality, widget tests
├── web/                           # index.html (CSP), loader.css, loader.js, manifest.json
└── .github/workflows/deploy.yml   # Least-privilege CI & GitHub Pages (--no-web-resources-cdn)
```

---

## Getting Started & Tests

```bash
flutter pub get
flutter analyze --fatal-infos
flutter test -r compact
flutter build web --release --no-web-resources-cdn
```

For subpath hosting (for example, GitHub Pages), pass `--base-href "/<repo-name>/"` as configured in `.github/workflows/deploy.yml`.

---

## Documentation

- [Software Requirements Specification](docs/SRS.md)
- [Technical Specification](docs/TECH_SPEC.md)
- [Design Specification](docs/DESIGN_SPEC.md)

---

## Author

**Tobías Gutiérrez — Mobile Software Engineer**

- GitHub: [github.com/TobiShakur](https://github.com/TobiShakur)
- LinkedIn: [linkedin.com/in/tobias-gutierrez-reboredo-991084279](https://www.linkedin.com/in/tobias-gutierrez-reboredo-991084279/)
- Email: [tobigutierrez26@gmail.com](mailto:tobigutierrez26@gmail.com)
