# FieldQuote — Design Specification

**Version:** 1.0  
**Theme:** Daylight Architectural Paper (Light Mode)  
**Target:** Flutter Mobile (iOS/Android `320–430px`) + Web Desktop Showcase (`>= 900px`)  
**Author Identity (Showcase):** `Tobías Gutiérrez — Mobile Software Engineer`  
**Bundled Fonts:** `assets/fonts/Inter-{Regular,Medium,SemiBold}.ttf`, `assets/fonts/JetBrainsMono-{Regular,Medium}.ttf`  
**Icon System:** Material Rounded (`Icons.*_rounded`, `uses-material-design: true`)

---

## 1. Anti-Slop Direction

- **Product.** FieldQuote is an offline-first CRM, field schedule, and instant estimate builder for commercial HVAC, electrical, and plumbing contractors who quote jobs on site.
- **Character.** Measured, crisp, field-worn.
- **World.** Jobsite clipboards, crisp estimate sheets, architectural blueprint paper, and steel-ruled drafting pads.
- **Moments.** (1) The live printable PDF estimate sheet inside `Quote Document Preview`, rendered as a physical US Letter sheet with a warm drafting letterhead band, hairline-ruled line-item ledger, and client signature block. (2) The chronological field schedule timeline on `Today`, plotted along a continuous vertical drafting rail with a live Workshop Teal time tick, job blocks, and inline next actions.
- **Signature.** Monospace estimate and part identifiers (`FQ-2041`, `HV-410-T`) paired with a compact `4px` Margin Indicator bar encoding gross margin health directly beside every quote total and live inside the builder footer.

### Craft Laws (Non-Negotiable)

1. **Zero hue gradients** on backgrounds, buttons, cards, badges, or active navigation items. Only flat solid fills and neutral surface steps.
2. **Zero gradient text**, neon glows, radial color washes, blurred backdrop blobs, or glassmorphism.
3. **Zero emojis** anywhere in the UI, seed data, empty states, or showcase sidebar. Every symbol uses a uniform Material Rounded icon.
4. **Zero ALL-CAPS tracked labels.** Strict sentence case across headings, navigation, table headers, status labels, section labels, and buttons (`Today`, `Subtotal`, `Pending`, `Quote total`, never `TODAY`, `SUBTOTAL`, `PENDING`). Only genuine acronyms and reference codes (`PDF`, `HVAC`, `SKU`, `FQ-2041`) keep natural capitalization.
5. **Zero exclamation marks (`!`)**, zero greeting headlines (`"Welcome back"`), zero trailing periods on short labels/headings/buttons/badges, and zero hype words (`seamless`, `supercharge`, `magic`, `unlock`, `AI-powered`, `instant magic`).
6. **Zero `w700–w900` typography.** Weights are strictly `w400` (regular), `w500` (medium), and rare `w600` (semibold). Hierarchy comes from size, spacing, and ink contrast.
7. **Single motion curve** (`Cubic(0.22, 1.0, 0.36, 1.0)`), zero looping glows, zero `animate-pulse` / `shimmer` skeletons, and zero bouncy overshoot springs.
8. **Zero academic affiliations** in the showcase sidebar, footer, or metadata. Official attribution is solely `Tobías Gutiérrez — Mobile Software Engineer`.
9. **Honest trade copy & realistic sample data.** Never use placeholder names (`Acme`, `John Doe`, `[X]`, `$123,456`). Sample data uses believable commercial facilities (`Northgate Mechanical`, `Harborview Cold Storage`, `Bramwell Electric`, `Alder & Pine Suites`, `Kessler Building Group`).

---

## 2. Color Tokens & WCAG AA Verification

### 2.1 Mobile App Palette — Daylight Architectural Paper (Light)

One warm stone neutral ramp carries all chrome and surfaces. One accent (`Workshop Teal #0F766E`) marks primary actions, active navigation, selection, and live schedule position. Status hues carry semantic meaning only.

| Token Name | Hex / Value | Alpha | Role |
| --- | --- | --- | --- |
| `ground` | `#F7F6F2` | 100% | Scaffold background (warm architectural stone) |
| `surface` | `#FFFFFF` | 100% | Primary cards, sheets, input fills, PDF estimate paper |
| `paperBand` | `#F2F0EA` | 100% | PDF letterhead band, subtle table header band |
| `inset` | `#EFECE6` | 100% | Inset wells, PDF preview backdrop, inactive segmented track, draft chip bg, static skeleton bars |
| `hoverWash` | `#E5E1D9` | 100% | Pressed / hovered neutral row and chip wash |
| `hairline` | `#E2DFD7` | 100% | 1px card borders, ledger dividers, timeline rail |
| `hairlineAlpha` | `rgba(22, 24, 29, 0.08)` | 8% | Hairline overlay on white surfaces (equivalent `#ECEDED`) |
| `dividerSubtle` | `rgba(22, 24, 29, 0.10)` | 10% | Section divider on `#F7F6F2` ground (equivalent `#E0E0DD`) |
| `borderControl` | `#858B99` | 100% | Text input outline, unchecked checkbox/radio on `#FFFFFF` (`>= 3.0:1`) |
| `borderMuted` | `#7D8494` | 100% | Inactive icons, decorative ticks, control borders on `#F7F6F2` (`>= 3.0:1`) |
| `marginTrack` | `#D9D5CC` | 100% | Unfilled track of the 4px Margin Indicator bar |
| `textPrimary` | `#16181D` | 100% | Headings, primary data, money figures, active tab ink |
| `textSecondary` | `#525866` | 100% | Body copy, descriptions, client contacts, unselected labels |
| `textMuted` | `#636A78` | 100% | Readable muted text: timestamps, captions, table headers, meta (AA-verified on all light surfaces) |
| `iconMuted` | `#7D8494` | 100% | Non-text inactive icons and chevrons only (passes WCAG 1.4.11 non-text `>= 3.0:1`) |
| `accent` | `#0F766E` | 100% | Workshop Teal: primary CTA fill, active tab ink/indicator, live timeline tick, focus rings |
| `accentHover` | `#0D6760` | 100% | Hover state for primary teal button |
| `accentPressed` | `#0B5D57` | 100% | Pressed state for primary teal button; deep teal text on tinted chips and showcase backdrop |
| `accentTint` | `#E6F2F1` | 100% | Active selection wash, soft inline icon highlight, active visit chip bg |
| `accentTintSoft` | `#EBF4F3` | 100% | Active quote row hover wash |
| `inkButton` | `#16181D` | 100% | Secondary high-contrast solid button (e.g., `Preview PDF` when secondary to `Approve`) |
| `inkButtonPressed` | `#242830` | 100% | Pressed state for `#16181D` button |
| `statusPending` | `#B45309` | 100% | Muted amber: Sent / Pending status dot, icon, bar fill, text on `#FFFFFF`/`#F7F6F2` |
| `statusPendingInk` | `#92400E` | 100% | Darkened amber text inside `#FBF0E1` tinted badge |
| `statusPendingBg` | `#FBF0E1` | 100% | Soft amber badge background |
| `statusApproved` | `#15803D` | 100% | Slate-green: Approved / Paid status dot, icon, bar fill, text on `#FFFFFF`/`#F7F6F2` |
| `statusApprovedInk` | `#166534` | 100% | Darkened green text inside `#EAF4EE` tinted badge |
| `statusApprovedBg` | `#EAF4EE` | 100% | Soft green badge background |
| `statusDeclined` | `#B91C1C` | 100% | Crimson: Declined / Overdue / Error dot, icon, bar fill, text, destructive CTA |
| `statusDeclinedInk` | `#991B1B` | 100% | Darkened crimson text inside `#FBECEC` tinted badge |
| `statusDeclinedBg` | `#FBECEC` | 100% | Soft crimson badge and inline error banner background |
| `statusDraftInk` | `#474D5B` | 100% | Draft badge text inside `#EFECE6` inset fill |
| `scrim` | `rgba(22, 24, 29, 0.40)` | 40% | Modal bottom sheet backdrop scrim |
| `shadowCard` | `rgba(22, 24, 29, 0.05)` | 5% | Subtle light elevation `0 1px 2px` on cards |
| `shadowPaper` | `rgba(22, 24, 29, 0.08)` | 8% | Floating sheet / PDF paper elevation `0 8px 24px` |

> **Critical Contrast Note on `#7D8494`:** The seed value `#7D8494` achieves `3.75:1` on `#FFFFFF`, `3.47:1` on `#F7F6F2`, and `3.18:1` on `#EFECE6`. That passes **WCAG 1.4.11** (non-text UI/icons/borders `>= 3.0:1`), **but fails WCAG 1.4.3** (normal text `>= 4.5:1`). Therefore, `#7D8494` is assigned **strictly to non-text UI** (`iconMuted`, `borderMuted`), while **all readable muted text** uses `#636A78` (`5.03:1–5.44:1`). Similarly, semantic badges on soft tinted backgrounds use the deepened ink tokens (`#92400E`, `#166534`, `#991B1B`) so every pill clears `6.3:1`.

### 2.2 Desktop Showcase Palette (Warm Architectural Daylight Slate/Stone)

Cohesive daylight stone stage that frames the light `#F7F6F2`/`#FFFFFF` mobile phone bezel with sharp edge separation and zero darkness shock.

| Token Name | Hex / Value | Role |
| --- | --- | --- |
| `stageBackdrop` | `#EAE7E0` | Outer desktop viewport canvas (`width >= 900px`) |
| `stageSurface` | `#F5F3EE` | Author card, "Try in 10s" panel surface |
| `stageBorder` | `#D2CEC4` | 1px flat architectural hairline on showcase cards and dividers |
| `stageTagBg` | `#E3E0D8` | Monochrome tech-stack tag background |
| `stageTagInk` | `#3E4451` | Monochrome tech-stack tag text |
| `stageInk` | `#16181D` | Showcase title, product name, primary labels |
| `stageSecondary` | `#4B515E` | Showcase lead paragraph and author title |
| `stageMuted` | `#59606F` | Captions, footer disclaimer, hint metadata |
| `stageLink` | `#0B5D57` | Interactive text links (`GitHub`, `LinkedIn`, `Email`) and showcase accent text |
| `deviceBezel` | `#1E2128` | Matte anodized dark slate bezel framing the light app screen |
| `deviceButton` | `#2D313B` | Flat side hardware buttons (power/volume) |
| `deviceIsland` | `#111317` | Dynamic Island cutout inside bezel screen |
| `deviceShadowA` | `rgba(22, 24, 29, 0.16)` | Primary neutral ground shadow `0 24px 64px` |
| `deviceShadowB` | `rgba(22, 24, 29, 0.08)` | Secondary contact shadow `0 4px 16px` |

### 2.3 Mathematically Verified WCAG 2.2 Contrast Table

Calculated via relative luminance formula `(L1 + 0.05) / (L2 + 0.05)`.

| Foreground | Background | Ratio | Standard | Result |
| --- | --- | --- | --- | --- |
| `textPrimary #16181D` | `surface #FFFFFF` | **17.76:1** | AA Text (`4.5:1`) / AAA | Pass |
| `textPrimary #16181D` | `ground #F7F6F2` | **16.42:1** | AA Text (`4.5:1`) / AAA | Pass |
| `textPrimary #16181D` | `paperBand #F2F0EA` | **15.58:1** | AA Text (`4.5:1`) / AAA | Pass |
| `textPrimary #16181D` | `inset #EFECE6` | **15.06:1** | AA Text (`4.5:1`) / AAA | Pass |
| `textPrimary #16181D` | `accentTint #E6F2F1` | **15.51:1** | AA Text (`4.5:1`) / AAA | Pass |
| `textSecondary #525866` | `surface #FFFFFF` | **7.13:1** | AA Text (`4.5:1`) / AAA | Pass |
| `textSecondary #525866` | `ground #F7F6F2` | **6.59:1** | AA Text (`4.5:1`) | Pass |
| `textSecondary #525866` | `inset #EFECE6` | **6.04:1** | AA Text (`4.5:1`) | Pass |
| `textMuted #636A78` | `surface #FFFFFF` | **5.44:1** | AA Text (`4.5:1`) | Pass |
| `textMuted #636A78` | `ground #F7F6F2` | **5.03:1** | AA Text (`4.5:1`) | Pass |
| `textMuted #636A78` | `paperBand #F2F0EA` | **4.77:1** | AA Text (`4.5:1`) | Pass |
| `textMuted #636A78` | `inset #EFECE6` | **4.61:1** | AA Text (`4.5:1`) | Pass |
| `textMuted #636A78` | `accentTint #E6F2F1` | **4.75:1** | AA Text (`4.5:1`) | Pass |
| `iconMuted / borderMuted #7D8494` | `surface #FFFFFF` | **3.75:1** | AA Non-Text (`3.0:1`) | Pass (icons/borders only) |
| `iconMuted / borderMuted #7D8494` | `ground #F7F6F2` | **3.47:1** | AA Non-Text (`3.0:1`) | Pass (icons/borders only) |
| `borderControl #858B99` | `surface #FFFFFF` | **3.41:1** | AA Non-Text (`3.0:1`) | Pass |
| `#FFFFFF` | `accent #0F766E` | **5.47:1** | AA Text (`4.5:1`) | Pass |
| `#FFFFFF` | `accentHover #0D6760` | **6.72:1** | AA Text (`4.5:1`) | Pass |
| `#FFFFFF` | `accentPressed #0B5D57` | **7.73:1** | AA Text (`4.5:1`) / AAA | Pass |
| `accent #0F766E` | `surface #FFFFFF` | **5.47:1** | AA Text (`4.5:1`) | Pass |
| `accent #0F766E` | `ground #F7F6F2` | **5.06:1** | AA Text (`4.5:1`) | Pass |
| `accent #0F766E` | `paperBand #F2F0EA` | **4.80:1** | AA Text (`4.5:1`) | Pass |
| `accent #0F766E` | `inset #EFECE6` | **4.64:1** | AA Text (`4.5:1`) | Pass |
| `accent #0F766E` | `accentTint #E6F2F1` | **4.78:1** | AA Text (`4.5:1`) | Pass |
| `accentPressed #0B5D57` | `accentTint #E6F2F1` | **6.75:1** | AA Text (`4.5:1`) | Pass |
| `statusPending #B45309` | `surface #FFFFFF` | **5.02:1** | AA Text (`4.5:1`) | Pass |
| `statusPending #B45309` | `ground #F7F6F2` | **4.64:1** | AA Text (`4.5:1`) | Pass |
| `statusPendingInk #92400E` | `statusPendingBg #FBF0E1` | **6.30:1** | AA Text (`4.5:1`) | Pass |
| `statusApproved #15803D` | `surface #FFFFFF` | **5.02:1** | AA Text (`4.5:1`) | Pass |
| `statusApproved #15803D` | `ground #F7F6F2` | **4.64:1** | AA Text (`4.5:1`) | Pass |
| `statusApprovedInk #166534` | `statusApprovedBg #EAF4EE` | **6.34:1** | AA Text (`4.5:1`) | Pass |
| `statusDeclined #B91C1C` | `surface #FFFFFF` | **6.47:1** | AA Text (`4.5:1`) | Pass |
| `statusDeclined #B91C1C` | `ground #F7F6F2` | **5.98:1** | AA Text (`4.5:1`) | Pass |
| `statusDeclined #B91C1C` | `inset #EFECE6` | **5.49:1** | AA Text (`4.5:1`) | Pass |
| `statusDeclinedInk #991B1B` | `statusDeclinedBg #FBECEC` | **7.25:1** | AA Text (`4.5:1`) / AAA | Pass |
| `#FFFFFF` | `statusDeclined #B91C1C` | **6.47:1** | AA Text (`4.5:1`) | Pass |
| `statusDraftInk #474D5B` | `inset #EFECE6` | **7.18:1** | AA Text (`4.5:1`) / AAA | Pass |
| `stageInk #16181D` | `stageBackdrop #EAE7E0` | **14.38:1** | AA Text (`4.5:1`) / AAA | Pass |
| `stageSecondary #4B515E` | `stageBackdrop #EAE7E0` | **6.45:1** | AA Text (`4.5:1`) | Pass |
| `stageMuted #59606F` | `stageBackdrop #EAE7E0` | **5.11:1** | AA Text (`4.5:1`) | Pass |
| `stageLink #0B5D57` | `stageBackdrop #EAE7E0` | **6.26:1** | AA Text (`4.5:1`) | Pass |
| `stageInk #16181D` | `stageSurface #F5F3EE` | **16.01:1** | AA Text (`4.5:1`) / AAA | Pass |
| `stageSecondary #4B515E` | `stageSurface #F5F3EE` | **7.18:1** | AA Text (`4.5:1`) / AAA | Pass |
| `stageMuted #59606F` | `stageSurface #F5F3EE` | **5.69:1** | AA Text (`4.5:1`) | Pass |
| `stageLink #0B5D57` | `stageSurface #F5F3EE` | **6.97:1** | AA Text (`4.5:1`) | Pass |
| `stageTagInk #3E4451` | `stageTagBg #E3E0D8` | **7.40:1** | AA Text (`4.5:1`) / AAA | Pass |
| `deviceBezel #1E2128` | `stageBackdrop #EAE7E0` | **13.05:1** | AA Non-Text (`3.0:1`) | Pass |
| `accent #0F766E` (focus ring) | `surface #FFFFFF` | **5.47:1** | AA Non-Text (`3.0:1`) | Pass |
| `accent #0F766E` (focus ring) | `ground #F7F6F2` | **5.06:1** | AA Non-Text (`3.0:1`) | Pass |
| `statusApproved #15803D` (bar) | `inset #EFECE6` | **4.25:1** | AA Non-Text (`3.0:1`) | Pass |
| `statusPending #B45309` (bar) | `inset #EFECE6` | **4.26:1** | AA Non-Text (`3.0:1`) | Pass |
| `statusDeclined #B91C1C` (bar) | `inset #EFECE6` | **5.49:1** | AA Non-Text (`3.0:1`) | Pass |

*(Structural hairlines `#E2DFD7` / `#D2CEC4` are decorative separators; interactive field borders use `#858B99` / `#7D8494` which clear `>= 3.0:1`.)*

---

## 3. Typography Scale

### 3.1 Font Families (100% Local Bundled Assets)

Register in `pubspec.yaml` under `flutter.fonts` (never fetch fonts over the network at runtime):

- **`Inter`** (`assets/fonts/`):
  - `Inter-Regular.ttf` -> `weight: 400`
  - `Inter-Medium.ttf` -> `weight: 500`
  - `Inter-SemiBold.ttf` -> `weight: 600` (use sparingly: page titles, button labels, total figure emphasis only)
  - **Prohibited:** `FontWeight.bold` (`w700`), `w800`, `w900`, or synthetic italic.
- **`JetBrainsMono`** (`assets/fonts/`):
  - `JetBrainsMono-Regular.ttf` -> `weight: 400`
  - `JetBrainsMono-Medium.ttf` -> `weight: 500`
  - **Strict scope:** Only for quote IDs (`FQ-2041`), SKUs (`HV-410-T`), contractor license numbers (`CA-LIC-984210`), and PDF document reference numbers. Never for body text, navigation, KPI labels, or section titles.

### 3.2 Tabular Figures & Numeric Formatting

- Apply `fontFeatures: const [FontFeature.tabularFigures()]` to **every** price, subtotal, tax amount, quantity, margin percentage, KPI count, date, time range, phone number, and license number.
- **One consistent currency format per context:**
  - Compact dashboard KPIs & quote pipeline cards: **whole-dollar USD** with thousands comma when `>= 1000` (e.g., `$18,450`, `$4,850`, `$640`).
  - Line-item ledger, Quote Builder calculation footer, Pricebook unit rates, and PDF Document Preview: **fixed 2-decimal USD** (e.g., `$4,850.00`, `$165.00`, `$0.00`).
  - Never mix `$4,850` and `$4,850.00` within the same card, list, or KPI strip.
- **Reconciliation invariant:** Display totals MUST equal the exact sum of the displayed rounded line-item amounts.

### 3.3 Type Scale Table

All styles default to `height` matching `4px`-aligned line heights, `letterSpacing: 0.0` below `16px`, and **strict sentence case**.

| Style Token | Family | Size | Line Height | Weight | Tracking | Tabular | Usage |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `displayKpiLead` | `Inter` | `28px` | `32px` | `w500` | `-0.02em` | Yes | Lead KPI metric answering the screen's primary question |
| `pageTitle` | `Inter` | `24px` | `28px` | `w600` | `-0.02em` | Optional | Screen titles (`Tuesday, May 19`, `Quotes`, `Clients`, `Pricebook`) |
| `kpiValue` | `Inter` | `20px` | `24px` | `w500` | `-0.01em` | Yes | Secondary KPI strip values, sheet total summary |
| `sheetTitle` | `Inter` | `18px` | `24px` | `w600` | `-0.01em` | Optional | Modal sheet titles (`New quote`, `Add client`, `Business profile`) |
| `sectionHeading` | `Inter` | `16px` | `20px` | `w500` | `0.0em` | No | Section headers (`Schedule`, `Follow-ups due`, `Line items`) |
| `bodyMedium` | `Inter` | `15px` | `20px` | `w500` | `0.0em` | Optional | Row titles, client names, quote scope names |
| `body` | `Inter` | `14px` | `20px` | `w400` | `0.0em` | Optional | Descriptions, input values, form labels, notes |
| `buttonLabel` | `Inter` | `14px` | `20px` | `w500` | `0.0em` | No | Primary/secondary button text |
| `caption` | `Inter` | `13px` | `16px` | `w400` | `0.0em` | Yes | Addresses, client contact meta, helper text, filter labels |
| `meta` | `Inter` | `12px` | `16px` | `w400` | `0.01em` | Yes | Status badge text, bottom nav labels, timestamps, table column headers |
| `monoId` | `JetBrainsMono` | `12px` | `16px` | `w500` | `0.0em` | Yes | Quote IDs (`FQ-2041`), SKUs (`HV-410-T`), license numbers |
| `monoRef` | `JetBrainsMono` | `11px` | `16px` | `w400` | `0.01em` | Yes | Dense PDF ledger ref codes & footer timestamps |
| `pdfDocTitle` | `Inter` | `22px` | `28px` | `w600` | `-0.02em` | No | `Estimate` title inside the scaled PDF Document Preview sheet |
| `pdfBody` | `Inter` | `12px` | `16px` | `w400` | `0.0em` | Yes | PDF line-item rows and terms inside the scaled sheet |
| `stageTitle` | `Inter` | `28px` | `32px` | `w600` | `-0.02em` | No | Desktop Showcase product wordmark heading |
| `stageBody` | `Inter` | `15px` | `24px` | `w400` | `0.0em` | No | Desktop Showcase description and author note |

*Minimum readable text size anywhere in the app: **`11px`** (strictly inside the PDF sheet scale only; all interactive app UI stays **`>= 12px`**).*

---

## 4. Spacing Grid, Radii & Icons

### 4.1 Strict 4px Spacing Grid

Every margin, padding, gap, and fixed element height is a multiple of `4px`. Only hairlines (`1px`), indicator/focus strokes (`2px`), timeline rail stroke (`2px`), and the status dot (`8px`) deviate.

| Scale Step | Usage |
| --- | --- |
| `4px` | Tight inline gap (status dot to label, stacked title to subtitle), margin bar height, hairline badge vertical pad |
| `8px` | Icon-to-label gap, chip horizontal gap, stacked metadata gap, inner card inset spacing |
| `12px` | Row internal vertical gap, card-to-card gap inside a section, input horizontal padding, bezel thickness |
| `16px` | Standard mobile horizontal page gutter, card padding, sheet header padding, touch-friendly element gaps |
| `20px` | Comfortable modal body padding, PDF sheet internal horizontal margin |
| `24px` | Section-to-section gap, bottom scroll clearance above nav bar, desktop card padding |
| `32px` | Empty-state vertical breathing room, tablet outer margin |
| `40px` | Desktop showcase outer horizontal padding |
| `44px` | Minimum interactive touch target height/width (WCAG 2.5.8 & mobile ergonomics) |
| `48px` | Primary CTA button height, standard text input height |
| `56px` | Mobile top app bar height (below safe area) |
| `64px` | Bottom navigation bar height (excluding bottom safe area inset), desktop showcase column gap |

*Horizontal mobile edge alignment rule:* All headers, KPI strips, section titles, cards, search fields, and bottom nav outer anchors align to one **`16px` left and `16px` right edge** (`358px` content width on a `390px` viewport).

### 4.2 Nested Corner Radii (`inner = max(4, outer - padding)`)

| Component | Outer Radius | Inner Padding | Nested Child Radius | Math Check |
| --- | --- | --- | --- | --- |
| Desktop Phone Bezel -> Screen | `44px` | `12px` bezel | `32px` inner screen | `44 - 12 = 32` |
| Modal Bottom Sheet (top corners) | `20px` | `16px` body pad | `4px` micro tag / `12px` card* | `20 - 16 = 4` |
| Primary Card (`surface`) | `16px` | `8px` inset well | `8px` nested action row / pill | `16 - 8 = 8` |
| Primary Card (`surface`) | `16px` | `12px` pad | `4px` nested chip / bar track | `16 - 12 = 4` |
| Segmented Control Track | `12px` | `4px` pad | `8px` active segment pill | `12 - 4 = 8` |
| PDF Preview Backdrop Frame -> Sheet | `12px` | `8px` pad | `4px` PDF crisp paper corner | `12 - 8 = 4` |
| Standard Button / Input | `8px` | — | — | Control radius |
| Filter Chip / Stack Tag / Keycap | `8px` (chip) / `6px` (tag) | — | — | Consistent rectangular softening |
| Status Pill (`Draft`, `Sent`, etc.) | `4px` | `4px` v / `8px` h | `8px`? Use `8px` diameter dot -> `4px` dot radius | Crisp ledger tag (NOT pill-heavy) |
| Margin Indicator Bar | `2px` (`4px` tall) | — | — | Compact proportional bar |

*Standalone buttons and inputs inside a `20px`-radius sheet use the consistent `8px` control radius since they do not sit flush against the rounded top corners.*

### 4.3 Material Rounded Icons (Uniform Spec — Zero Emojis)

- **Set:** Exclusively Flutter `Icons.*_rounded` (`material_ui` / Material Icons font).
- **Sizes:**
  - `16px`: inline meta (clock, location pin, phone, trend arrow, chevron, margin warning, clear `X`).
  - `20px`: bottom nav icons, app bar actions, search prefix, list row leading icon, CTA leading `+`.
  - `24px`: empty/error state centerpiece icon inside a `48×48` `#EFECE6` flat square (`radius: 12px`, **no colored circle or gradient**).
- **Column Alignment:** Place every leading row icon inside a fixed `20×20` box (`SizedBox(width: 20, height: 20)`) with an `8px` gap to the text so labels align down one vertical axis.
- **Color:** Active = `accent #0F766E` or `textPrimary #16181D`; default = `textSecondary #525866`; inactive/decorative = `iconMuted #7D8494`. Never assign per-category rainbow icon colors.

| Semantic Concept | Exact Icon | Size |
| --- | --- | --- |
| Tab 1: Today | `Icons.calendar_today_rounded` | `20px` |
| Tab 2: Quotes | `Icons.description_rounded` | `20px` |
| Tab 3: Clients | `Icons.business_rounded` | `20px` |
| Tab 4: Pricebook | `Icons.inventory_2_rounded` | `20px` |
| New / Add action | `Icons.add_rounded` | `20px` |
| Search | `Icons.search_rounded` | `20px` |
| Clear search / Close sheet | `Icons.close_rounded` | `20px` |
| Business Profile / Settings | `Icons.tune_rounded` | `20px` |
| Schedule time | `Icons.schedule_rounded` | `16px` |
| Site address | `Icons.location_on_rounded` | `16px` |
| Phone call | `Icons.call_rounded` | `16px` |
| Email | `Icons.mail_outline_rounded` | `16px` |
| PDF preview / Share | `Icons.picture_as_pdf_rounded` / `Icons.ios_share_rounded` | `18–20px` |
| Duplicate quote | `Icons.content_copy_rounded` | `18px` |
| Edit item / quote | `Icons.edit_rounded` | `18px` |
| Mark sent | `Icons.send_rounded` | `18px` |
| Approve / Check | `Icons.check_circle_outline_rounded` | `16px` |
| Pending / Alert | `Icons.hourglass_bottom_rounded` | `16px` |
| Declined / Error | `Icons.error_outline_rounded` | `16px` |
| Draft | `Icons.edit_note_rounded` | `16px` |
| Margin healthy/low | `Icons.analytics_outlined` (text label carries meaning) | `16px` |
| Quantity decrement / increment | `Icons.remove_rounded` / `Icons.add_rounded` | `18px` |
| Delete line item | `Icons.delete_outline_rounded` | `18px` |
| Row chevron | `Icons.chevron_right_rounded` | `16px` |
| Signature pen | `Icons.draw_rounded` | `16px` |
| Empty state (generic) | `Icons.folder_open_rounded` | `24px` |
| Retry / Refresh | `Icons.refresh_rounded` | `18px` |

---

## 5. Core Reusable Components

### 5.1 Signature Component: `MarginIndicatorBar`

Compact visual read of quote or line-item gross margin `(sell - cost) / sell * 100`.

- **Track:** Full assigned width (`64px` fixed on list rows, fluid full width inside Quote Builder footer), height `4px`, radius `2px`, background `#D9D5CC` (or `#EFECE6` on white card).
- **Target tick:** `1px × 8px` vertical marker in `#525866` positioned at the user's configured target margin (default `35%`, configurable in Business Profile).
- **Fill thresholds:**
  - `>= targetMargin` (default `>= 35%`): `statusApproved #15803D`, label `"Healthy"` (or `"38% · Healthy"` in builder).
  - `20% <= margin < targetMargin`: `statusPending #B45309`, label `"Tight"`.
  - `< 20%`: `statusDeclined #B91C1C`, label `"Low"`.
- **Accessibility:** Never color-only. Always display numeric `%` (`tabularFigures()`) beside the bar; inside Quote Builder also print `"Healthy" / "Tight" / "Low"`.
- **Zero / empty state:** `0%` renders zero fill (no stub), track remains visible, text prints `0%`. Negative margin fills `0%` with crimson text e.g. `-4% · Low`.

### 5.2 Status Badge (`StatusTag`)

Flat rectangular drafting tag (not full pill, radius `4px`, height `20px`, horizontal pad `8px`, inline `8px` dot or `12px` glyph + `12px` `w500` sentence-case label):

- `Draft`: bg `#EFECE6`, ink `#474D5B`, dot `#7D8494`.
- `Sent`: bg `#FBF0E1`, ink `#92400E`, dot `#B45309`.
- `Approved`: bg `#EAF4EE`, ink `#166534`, dot `#15803D`.
- `Paid`: bg `#EAF4EE`, ink `#166534`, icon `check_rounded` `#15803D`.
- `Declined`: bg `#FBECEC`, ink `#991B1B`, dot `#B91C1C`.

### 5.3 Bottom Navigation Bar (`FieldBottomNav`)

- Height: `64px` + `MediaQuery.padding.bottom` (`20px` inside desktop bezel).
- Background: `#FFFFFF`, top border `1px` `#E2DFD7`. Zero drop shadow, zero blur, zero floating pill dock.
- 4 equal-width tabs (`>= 44×44px` hit box; actual `97.5×64px` on `390px`): `Today`, `Quotes`, `Clients`, `Pricebook`.
- Active indicator: `2px` high × `32px` wide solid `#0F766E` top rule directly under the top border, icon `#0F766E`, label `12px w500` `#0F766E`.
- Inactive: icon `#7D8494`, label `12px w400` `#636A78` (passes AA `5.44:1`!).
- **Scroll clearance invariant:** Every scrollable tab view MUST include bottom padding `64 + safeBottom + 24` (`108px` inside the `390×844` bezel) so the last row/card always scrolls completely clear of the nav bar.

### 5.4 Primary & Secondary Buttons

- **Primary (`FieldButton.primary`):** Height `48px` (compact inline `44px`), radius `8px`, fill `#0F766E` (`#0D6760` hover, `#0B5D57` press), text `#FFFFFF` `14px w500`, optional `18px` leading icon with `8px` gap. Press scale `0.98` over `140ms`.
- **Secondary (`FieldButton.secondary`):** Height `48px` (compact `44px`), radius `8px`, fill `#EFECE6` (`#E5E1D9` press), `1px` border `#D2CEC4`, text `#16181D` `14px w500`.
- **Ghost / Quiet Text Action:** Min hit target `44×44px`, transparent fill, `#0F766E` or `#525866` text `14px w500`.
- **Destructive:** Fill `#B91C1C` with `#FFFFFF` text (or outline `#B91C1C` on white surface for secondary delete actions).
- **Disabled state:** Fill `#EFECE6`, ink `#636A78` (`4.61:1` readable!), cursor/tap disabled, zero opacity-washed unreadable grey.

### 5.5 Form Inputs (`FieldTextField`)

- Always render a **visible sentence-case label** (`13px w500 #16181D`) `4px` above the field — never placeholder-only.
- Field height: `48px` (multiline notes `minHeight: 88px`), fill `#FFFFFF`, radius `8px`, border `1px` `#858B99` (`>= 3.41:1` non-text).
- Focused state: `2px` border `#0F766E`, zero colored halo glow.
- Error state: `2px` border `#B91C1C`, error message (`12px w400 #B91C1C`) with `16px` `error_outline_rounded` icon directly `4px` below the field.
- Placeholder: `#636A78` (`5.44:1` AA). Short text (`Search quotes`, `Company name`, never `Search anything...`).

### 5.6 Static Skeleton Loaders (Anti-Slop — Zero Shimmer / Zero Pulse)

- Replace forbidden infinite shimmer/pulse animations with calm **flat architectural placeholders**: `#EFECE6` rounded blocks (`radius: 4px` for text lines, `8px` for controls, `16px` for cards) matching the exact geometry of the real content to prevent layout shift (`CLS = 0`).
- Fade smoothly from skeleton to real content over `240ms` using `Cubic(0.22, 1.0, 0.36, 1.0)`.
- Include a single polite screen-reader announcement (`Semantics(liveRegion: true, label: 'Loading quotes')`).

---

## 6. Screen & Sheet Wireframes (ASCII) + Specs

*Base mobile frame: `390×844` (top safe inset `44px`, bottom safe inset `20px`, side gutter `16px`, inner content width `358px`). All layouts reflow cleanly down to `320px` width without horizontal overflow.*

### 6.1 Tab 1 — `Today` (Field Schedule & Daily Snapshot)

**Screen's one question:** What site visits and open quotes need action today?  
**Top App Bar (`56px` below `44px` safe inset):** Title `Tuesday, May 19` (`24px w600`), right cluster: `Business Profile` icon button (`tune_rounded`, `44×44px`), compact `New quote` icon/text button (`+ New`, `44px` tall, `#0F766E` fill, `#FFFFFF` text).

```text
+------------------------------------------+  390px
|  9:41         (===island===)   sig wifi  |  44px safe area
+------------------------------------------+
|  Tuesday, May 19          [tune] [+ New] |  56px app bar (16px sides)
+------------------------------------------+
|  +------------------------------------+  |
|  | Open pipeline   Visits   Approved  |  |  84px single container, 1px
|  | $18,450         4        2         |  |  #E2DFD7 vertical dividers,
|  | 3 sent quotes   2 left   $9,200    |  |  tabular numerals, lead 28px
|  +------------------------------------+  |
|                                          |  24px section gap
|  Field schedule            [May 19 v]    |  sectionHeading (16px w500)
|                                          |  12px
|  08:30  o  +--------------------------+  |
|         |  | Northgate Mechanical     |  |  Moment 2: Continuous 2px
|         |  | RTU-3 compressor check   |  |  #E2DFD7 vertical rail
|         |  | [pin] 410 Harbor Rd      |  |  w/ status dot on rail
|         |  | [FQ-2041] [Sent]         |  |  (Completed: #15803D dot)
|         |  +--------------------------+  |
|  10:30  *  +--------------------------+  |  Active visit: #0F766E
|   now --+--+ 2px #0F766E live tick    |  |  left stripe + #E6F2F1 tint
|         |  | Harborview Cold Storage  |  |  dot & horizontal "Now" tick
|         |  | Walk-in freezer seal     |  |
|         |  | [pin] 88 Pier St         |  |
|         |  | [Build quote]  [Call]    |  |  44px tall inline actions
|         |  +--------------------------+  |
|  13:00  o  +--------------------------+  |
|         |  | Bramwell Electric        |  |  Upcoming: hollow ring dot
|         |  | Panel load study         |  |  on rail, #FFFFFF card
|         |  | [pin] 204 Oak Ave        |  |
|         |  | [New quote]              |  |
|         |  +--------------------------+  |
|                                          |  24px section gap
|  Follow-ups due                  2 open  |
|  +------------------------------------+  |
|  | FQ-2039  Alder & Pine Suites       |  |  Tap opens Quote Document
|  | Sent 3 days ago             $6,400 |  |  Preview sheet
|  | [=====-----] 29%                   |  |
|  +------------------------------------+  |
|                                          |  108px scroll bottom pad
+------------------------------------------+
|  ==                                      |  2px #0F766E active bar
| [cal]    [doc]    [bldg]    [box]        |  64px bottom nav + 20px safe
| Today   Quotes   Clients  Pricebook      |
+------------------------------------------+
```

**Data invariants:** Open pipeline sum equals the exact displayed Sent quotes total (`FQ-2041 $4,850 + FQ-2039 $6,400 + FQ-2037 $7,200 = $18,450`). `Visits` KPI matches the exact count of timeline cards on screen.  
**States:**
- *Idle:* Timeline cards ordered chronologically (`08:30`, `10:30`, `13:00`, `15:30`), `"Now"` tick positioned proportionally at `10:30` (mock deterministic time for consistent screenshots).
- *Loading:* KPI container renders 3 static `#EFECE6` bars (`28px`, `20px`, `20px` tall); timeline renders 3 static card shells (`112px` tall) aligned next to the `#E2DFD7` rail.
- *Empty:* `"No site visits scheduled for Tuesday"` inside a single flat `#FFFFFF` card (`1px` `#E2DFD7` hairline, `48×48` `#EFECE6` icon box with `calendar_today_rounded`), concise helper `"Add a quote or check upcoming jobs in Quotes"`, secondary button `View all quotes`.
- *Error:* Top inline crimson banner (`#FBECEC` bg, `#991B1B` ink, `error_outline_rounded` icon): `"Could not load today's schedule. Check local storage and try again."` + `44px` `Retry` text button.

---

### 6.2 Tab 2 — `Quotes` (Estimate Pipeline Ledger)

**Screen's one question:** Which estimates are waiting, approved, or slipping on margin?  
**Top App Bar:** `Quotes` (`24px w600`), right: `New quote` primary button (`44px` tall, `+ New quote`, `#0F766E`).  
**Filter Controls (pinned beneath header with `1px` bottom rule):**
- Search input (`44px` tall, `#FFFFFF`, `Search quote ID or client`).
- Horizontal scrollable status filter chips (`All 7`, `Draft 1`, `Sent 3`, `Approved 2`, `Declined 1` — counts in quiet `tabularFigures()` secondary ink, height `36px` visual / `44px` hit box via `Material` tap padding!). Active chip: fill `#16181D`, text `#FFFFFF`; inactive: fill `#EFECE6`, text `#16181D`.

```text
+------------------------------------------+
|  Quotes                   [+ New quote]  |  56px app bar
+------------------------------------------+
|  [search] Search quote ID or client      |  44px input, 16px pad
|  [All 7] [Draft 1] [Sent 3] [Approved 2] |  horizontal scroll, 8px gap
+------------------------------------------+
|  +------------------------------------+  |
|  | FQ-2041                    [Sent]  |  |  monoId left, StatusTag right
|  | Northgate Mechanical               |  |  15px w500 textPrimary
|  | RTU-3 compressor retrofit          |  |  13px w400 textSecondary
|  | - - - - - - - - - - - - - - - - -  |  |  1px #E2DFD7 hairline (8px v)
|  | May 18  ·  Margin [======--] 38%   |  |  12px meta + 64x4px bar
|  |                            $4,850  |  |  16px w500 tabular right
|  +------------------------------------+  |
|                                          |  12px gap
|  +------------------------------------+  |
|  | FQ-2039                    [Sent]  |  |
|  | Alder & Pine Suites                |  |
|  | Lobby chiller valve replacement    |  |
|  | - - - - - - - - - - - - - - - - -  |  |
|  | May 16  ·  Margin [=====---] 29%   |  |  amber #B45309 bar (tight)
|  |                            $6,400  |  |
|  +------------------------------------+  |
|                                          |  12px gap
|  +------------------------------------+  |
|  | FQ-2038                [Approved]  |  |
|  | Kessler Building Group             |  |
|  | Boiler pump rebuild & calibration  |  |
|  | - - - - - - - - - - - - - - - - -  |  |
|  | May 14  ·  Margin [=======-] 44%   |  |  green #15803D bar
|  |                            $7,200  |  |
|  +------------------------------------+  |
+------------------------------------------+
```

**Note on card layout:** Use `Row` with `Expanded` left (`date + margin bar`) and right-aligned total (`$4,850`, `16px w500`) on one crisp baseline so zero wrap collisions occur even at `320px` width or `200%` text scaling (allow fallback to stacked `Wrap` above `1.4x` text scale).  
**States:**
- *Idle:* Cards sorted newest first (`FQ-2041` -> `FQ-2035`), tapping opens `Quote Document Preview`. Long-press or trailing menu icon (`more_horiz_rounded`, `44×44`) offers `Edit quote`, `Duplicate`, `Mark sent`, `Delete`.
- *Loading:* 4 static `#EFECE6` quote card skeletons (`128px` tall, `12px` gap).
- *Empty (no quotes):* Icon box `description_rounded`, title `"No quotes yet"`, body `"Create an estimate from your pricebook to preview and share a PDF"`, primary button `New quote`.
- *Empty (filtered/search):* Title `"No quotes match 'chiller'"`, body `"Clear the search or switch status filter"`, secondary button `Clear filters`.
- *Error:* Full-width flat error card: `"Could not load quotes. Local data may be unavailable."` + `Retry` button.

---

### 6.3 Tab 3 — `Clients` (Commercial CRM Directory)

**Screen's one question:** Who are our active commercial accounts and what balance is open with each?  
**Top App Bar:** `Clients` (`24px w600`), right: `Add client` button (`+ Add`, `44px` tall, `#0F766E`).  
**Filter Controls:** Search input (`Search company or contact`) + chips (`All`, `Commercial`, `Multi-site`, `Follow-up due`).

```text
+------------------------------------------+
|  Clients                       [+ Add]   |  56px app bar
+------------------------------------------+
|  [search] Search company or contact      |  44px input
|  [All] [Commercial] [Multi-site] [Due]   |  filter row, 8px gap
+------------------------------------------+
|  +------------------------------------+  |
|  | (NM) Northgate Mechanical    >     |  |  36x36 flat pale-tinted
|  |      David Alvarez · 2 sites       |  |  monogram circle (identity
|  |      1 open quote          $4,850  |  |  only, >= 60 deg hue apart)
|  +------------------------------------+  |
|  | (HC) Harborview Cold Storage >     |  |  Single grouped list card
|  |      Tessa Morales · 1 site        |  |  separated by 1px #E2DFD7
|  |      Visit today 10:30         $0  |  |  hairlines (honest zero)
|  +------------------------------------+  |
|  | (BE) Bramwell Electric       >     |  |
|  |      Omar Haddad · 4 sites         |  |
|  |      No open quotes            $0  |  |
|  +------------------------------------+  |
|  | (AP) Alder & Pine Suites     >     |  |
|  |      Rachel Kim · 3 sites          |  |
|  |      Follow-up due         $6,400  |  |
|  +------------------------------------+  |
+------------------------------------------+
```

**Identity monogram rule:** Each client receives a stable 2-letter monogram in a pale desaturated tint (e.g., `#E6ECEF`, `#EAE8E1`, `#E5ECE8`, `#ECE7E3` — all keeping `#16181D` or `#2D333F` text `>= 10:1` contrast!). Never use saturated neon circles.  
**Client Detail Sub-sheet (on row tap):** Compact modal sheet showing company, primary contact, address, phone (`Call`), email (`Email`), notes, open/approved quote history linked to that client, and primary action `New quote for client`.  
**States:**
- *Idle:* Single grouped surface card with `1px` inset hairline dividers (`paddingLeft: 64px` aligned with text column!). Honest `$0` for accounts with zero open pipeline.
- *Loading:* 5 static client row skeletons (`72px` tall) inside a single card.
- *Empty:* Icon box `business_rounded`, title `"No clients yet"`, body `"Add a commercial account to track site addresses and quote history"`, primary button `Add client`. Filtered empty: `"No clients match your search"` + `Clear filters`.
- *Error:* Inline crimson banner + `Retry`.

---

### 6.4 Tab 4 — `Pricebook` (Flat-Rate Catalog)

**Screen's one question:** What are our standard unit rates and built-in margins before quoting on site?  
**Top App Bar:** `Pricebook` (`24px w600`), right: `Add item` button (`+ Item`, `44px` tall, `#0F766E`).  
**Filter Controls:** Search input (`Search SKU or service`) + category chips (`All`, `Labor`, `Equipment`, `Parts`, `Permit`).

```text
+------------------------------------------+
|  Pricebook                     [+ Item]  |  56px app bar
+------------------------------------------+
|  [search] Search SKU or service          |  44px input
|  [All] [Labor] [Equipment] [Parts]       |  filter row, 8px gap
+------------------------------------------+
|  Item                    Margin    Rate  |  12px w500 textMuted header
|  +------------------------------------+  |
|  | HV-410-T                           |  |  JetBrains Mono SKU
|  | Scroll compressor swap     $480.00 |  |  fixed 2-decimal sell right
|  | Cost $285.00 · per job             |  |  12px textMuted
|  | [======----] 41%                   |  |  MarginIndicatorBar
|  +------------------------------------+  |
|  | LB-TECH-HR                         |  |
|  | Journeyman tech labor      $145.00 |  |
|  | Cost $62.00 · per hour             |  |
|  | [========--] 57%                   |  |
|  +------------------------------------+  |
|  | PT-VALVE-2                         |  |
|  | 2-in motorized ball valve  $310.00 |  |
|  | Cost $215.00 · per unit            |  |
|  | [====------] 31%                   |  |  amber #B45309 (below 35%)
|  +------------------------------------+  |
+------------------------------------------+
```

*(Tapping any Pricebook item opens a compact item editor sheet to adjust Cost, Sell Price, Unit, and Description — or a secondary `Add to new quote` button that launches `Quote Builder` preloaded with that line item!)*  
**States:**
- *Idle:* Grouped flat-rate ledger card, `1px` `#E2DFD7` dividers, `JetBrains Mono` SKU (`HV-410-T`), unit sell right-aligned at 2 decimals (`$480.00`), unit cost (`Cost $285.00 · per job`), live margin bar.
- *Loading:* 5 static catalog row skeletons (`80px` tall).
- *Empty:* Icon box `inventory_2_rounded`, title `"No pricebook items yet"`, body `"Add labor rates, parts, and permits for faster on-site estimates"`, primary button `Add item`. Filtered empty: `"No items match your filter"` + `Clear filters`.
- *Error:* Inline crimson banner + `Retry`.

---

### 6.5 Sheet 1 — `Quote Builder` (Full-Height Modal Sheet / Route)

Full-height sheet (`92%` max height or full screen push with `20px` top corners inside modal presentation, scrim `rgba(22, 24, 29, 0.40)`).

```text
+------------------------------------------+
|  [close]   New quote             FQ-2045 |  56px header, monoId right
+------------------------------------------+
|  Client                                  |  13px w500 visible label
|  [ Harborview Cold Storage          v ]  |  48px selector field
|                                          |  16px gap
|  Project title                           |
|  [ Walk-in freezer door seal repair   ]  |  48px text field
|                                          |  16px gap
|  Site visit date          Valid for      |
|  [ May 19, 2026     ]     [ 14 days v ]  |  2-column 12px gap
|                                          |  24px section gap
|  Line items             [+ From catalog] |  16px w500 + text action
|  +------------------------------------+  |
|  | HV-410-T  Freezer gasket kit       |  |
|  | Cost $120.00 · Sell $225.00        |  |
|  | [-] 2 [+]      [trash]    $450.00  |  |  44x44 stepper hit boxes
|  +------------------------------------+  |
|  | LB-TECH-HR  On-site installation   |  |
|  | Cost $62.00 · Sell $145.00         |  |
|  | [-] 3 [+]      [trash]    $435.00  |  |
|  +------------------------------------+  |
|  [+ Add custom line item]                |  44px secondary outline btn
|                                          |  16px
|  Discount   [ $0.00 ]   Tax  [ 8.25% v ] |  compact ledger row
|  Notes & exclusions                      |
|  [ Includes disposal of old seal...   ]  |  88px multiline field
+------------------------------------------+  Sticky Ledger Footer
|  Subtotal                        $885.00 |  #F2F0EA band, 1px top
|  Tax (8.25%)                      $73.01 |  #E2DFD7 rule
|  Total                           $958.01 |  20px w600 tabular
|  Margin [=======---] 52% · Healthy ($459)|  Signature bar + profit $
|                                          |  12px
|  [ Save draft ]       [ Preview PDF  ]   |  equal split, 48px tall
+------------------------------------------+
```

**Margin bar calculation invariant:** `grossProfit = subtotal - totalCost` (before tax, matching standard commercial contracting practice). `marginPct = subtotal <= 0 ? 0 : (grossProfit / subtotal) * 100`. Display exact rounded pennies so `Subtotal + Tax - Discount == Total`.  
**States:**
- *Idle:* Pre-populated when launched from a visit or client; empty state inside `Line items` box when brand new (`"No line items added yet"` + `Add from pricebook`).
- *Loading:* Disabled sticky footer buttons showing crisp `16px` `#0F766E` / `#FFFFFF` progress ring next to label `"Saving quote"`, form inputs read-only.
- *Empty (no line items yet):* `Preview PDF` stays clickable only when `client != null && lineItems.isNotEmpty`; otherwise disabled (`#EFECE6` fill, `#636A78` text) with clear inline helper `"Select a client and add at least one line item"`.
- *Error:* Inline field validation errors directly under offending inputs (e.g., `"Enter a project title"`, `"Unit price must be $0.00 or higher"`), plus top summary error banner on save failure.

---

### 6.6 Sheet 2 — `Quote Document Preview` (**Hero Moment 1 — Crisp PDF Estimate Sheet**)

Full-height modal preview showcasing the generated commercial estimate styled as real architectural paper floating on `#EFECE6` inset ground.

```text
+------------------------------------------+
|  [close]   FQ-2041              [Sent]   |  56px header, StatusTag
+------------------------------------------+
|  (inset ground #EFECE6, 12px outer pad)  |
|  +------------------------------------+  |  Crisp PDF Paper (#FFFFFF,
|  | PAPER BAND (#F2F0EA)               |  |  radius 4px, 1px #E2DFD7,
|  | [FQ] Pacific Trade Mechanical      |  |  shadow 0 8px 24px 8%)
|  |      CA-LIC-984210                 |  |  monoRef 11px
|  |                        Estimate    |  |  pdfDocTitle 22px w600
|  |                        FQ-2041     |  |  monoId 12px
|  +------------------------------------+  |
|  | Issued May 18, 2026                |  |  12px tabular
|  | Valid until Jun 1, 2026            |  |
|  |                                    |  |
|  | Prepared for                       |  |  11px w500 textMuted
|  | Northgate Mechanical               |  |  (sentence case!)
|  | David Alvarez                      |  |
|  | 410 Harbor Rd, Suite 2B            |  |
|  | ---------------------------------- |  |
|  | Description      Qty  Rate   Total |  |  #F2F0EA 24px header band
|  | ---------------------------------- |  |
|  | Compressor unit    1  2,800  2,800 |  |  tabular right-aligned
|  | Labor (journeyman) 8    145  1,160 |  |  fixed decimals in full
|  | Copper line kit    1    520    520 |  |  ledger (no wrap clash)
|  | ---------------------------------- |  |
|  | Subtotal                 $4,480.00 |  |
|  | Tax (8.25%)                $369.60 |  |
|  | Total                    $4,849.60 |  |  15px w600 #16181D
|  |                                    |  |
|  | Terms: Net 15 upon completion      |  |
|  |                                    |  |
|  | Client acceptance                  |  |
|  | ___________________   ___________  |  |  1px #16181D sig line
|  | Authorized signature  Date         |  |
|  +------------------------------------+  |
|                                          |
|  Internal margin (hidden from PDF)       |  Outside paper, quiet note
|  [=======---] 38% · $1,702.40 profit     |  only estimator sees it
+------------------------------------------+  Sticky Action Bar (#FFFFFF)
|  [ Edit ]  [ Copy ]  [ Share PDF ]       |  3 compact 44px icon+label
|  [        Mark approved         ]        |  48px primary #0F766E btn
+------------------------------------------+
```

*(Internal margin readout sits strictly **outside** the white PDF paper frame under the caption `"Internal margin (excluded from PDF)"`, reinforcing contractor-grade domain authenticity. Tapping `Share PDF` triggers a real printable PDF/file export or clear offline share confirmation snackbar: `"PDF generated for FQ-2041"` without hype words.)*  
**States:**
- *Idle:* Shows live letterhead synced from `Business Profile` (`CA-LIC-984210`), itemized lines, signature line (filled with cursive-free plain typed name + timestamp once approved: `"Signed by David Alvarez · May 19, 2026"`).
- *Loading:* Paper sheet shell displays static `#EFECE6` horizontal bands simulating letterhead and table rows while generating/exporting PDF bytes.
- *Empty:* Unreachable in normal flow (guarded by Quote Builder), fallback shows `"This quote has no line items yet"` + `Edit quote` button.
- *Error:* `"Could not export PDF. Try sharing again."` shown in inline `#FBECEC` banner above sticky toolbar with `Retry`.

---

### 6.7 Sheet 3 — `Add Client` (Modal Bottom Sheet)

- Height: wraps content cleanly up to `90%` screen height, `20px` top corners, scrollable body so software keyboard never obscures focused fields.
- Header: `[close]` left, `Add client` (`18px w600`), right spacer `44px`.
- Fields (all `16px` vertical gap, visible sentence-case labels `4px` above):
  1. `Company name` (required)
  2. `Primary contact` (required)
  3. `Phone` (`(503) 555-0148`, numeric keypad)
  4. `Email` (`estimating@northgatemechanical.com`)
  5. `Site address`
  6. `Account type` (3-option segmented control `44px` tall: `Commercial`, `Multi-site`, `Property mgmt`, `#EFECE6` track radius `12px`, `#FFFFFF` active pill radius `8px` with `4px` pad)
  7. `Notes` (optional multiline `88px`)
- Footer: `Cancel` (`48px` secondary) + `Save client` (`48px` primary `#0F766E`).
- **States:** *Idle* (blank form or edit prefill), *Loading* (save button shows spinner `"Saving"`), *Empty* (N/A — form starts empty with short placeholders like `Harborview Cold Storage`), *Error* (inline per-field crimson messages tied semantically, focus jumps to first invalid field).

---

### 6.8 Sheet 4 — `Business Profile` (Modal Bottom Sheet)

Reachable from the `tune_rounded` button on `Today`. Every field updates the `Quote Document Preview` letterhead live.

- Header: `[close]` left, `Business profile` (`18px w600`).
- Fields grouped into two hairline-separated sections:
  - **Company details:** `Business name`, `Trade specialty`, `License number` (`JetBrainsMono` input text e.g. `CA-LIC-984210`), `Phone`, `Email`, `Street address`.
  - **Estimate defaults:** `Quote prefix` (`FQ-`, mono), `Default tax rate (%)` (`8.25`, tabular), `Quote validity (days)` (`14`, tabular), `Target margin (%)` (`35`, tabular — moves the `1px` target tick on every `MarginIndicatorBar` live!), `Payment terms` (`Net 15 upon completion`).
- Footer: `Save profile` (`48px` primary `#0F766E`).
- **States:** *Idle*, *Loading* (`"Saving"`), *Empty* (pre-seeded with `Pacific Trade Mechanical` demo profile so PDF always looks finished; clearing fields shows fallback validation errors), *Error* (per-field inline validation, e.g., `"Target margin must be between 5% and 90%"`).

---

## 7. Motion & Transition Spec

- **Single easing curve:** `Cubic(0.22, 1.0, 0.36, 1.0)` (`cubic-bezier(0.22, 1, 0.36, 1)`). Zero springs, zero bounces, zero `Curves.easeInOut` drift.
- **Zero looping motion:** No `animate-pulse`, no `animate-ping`, no infinite shimmer, no floating icons, no breathing borders.

| Interaction | Duration | Properties | Values |
| --- | --- | --- | --- |
| Button press feedback | `140ms` | `transform`, `background-color` | Scale `1.0 -> 0.98`, `#0F766E -> #0B5D57` |
| Chip / filter toggle | `160ms` | `background-color`, `color`, `border-color` | Surface step swap |
| Tab switch content | `180ms` | `opacity` | Clean crossfade (keeps scroll state per tab) |
| Bottom tab indicator bar | `180ms` | `transform` | Slide horizontally under top border |
| Modal bottom sheet enter/exit | `300ms` enter / `220ms` exit | `transform`, `opacity` (scrim) | Rise from `100%` bottom + scrim `0 -> 0.40` |
| Margin bar live update | `240ms` | `transform` (width scale) + `color` | Smooth threshold fill adjustment |
| Initial list load entrance (once only) | `320ms`, `40ms` stagger (max 6 items) | `opacity`, `transform` | Fade `0 -> 1` + rise `8px -> 0` |
| `#initial-loader` curtain fade-out | `240ms` | `opacity` | `1 -> 0`, then remove node from DOM |

**Reduced Motion:** Respect `MediaQuery.disableAnimationsOf(context)` in Flutter and `@media (prefers-reduced-motion: reduce)` in `web/index.html` CSS — switch all transitions to instant (`Duration.zero`) or simple `80ms` opacity crossfade with zero spatial travel.

---

## 8. `DesktopShowcaseWrapper` & `#initial-loader` Curtain

### 8.1 `DesktopShowcaseWrapper` (`width >= 900px`)

Below `900px`, render the mobile app directly edge-to-edge filling the viewport (`Scaffold` + `SafeArea`). At `width >= 900px`, wrap the app inside a warm daylight architectural stage so the light `#F7F6F2` mobile interface stands out crisply inside a matte dark slate bezel.

```text
+-----------------------------------------------------------------------------+
|  stageBackdrop: #EAE7E0  (max content width 1120px, centered horizontally)  |
|                                                                             |
|    +-----------------------------+         +---------------------------+    |
|    | Left Sidebar (390-410px)    |  48-64  |  +---------------------+  |    |
|    |                             |   px    |  | bezel #1E2128       |  |    |
|    |  [FQ] FieldQuote            |   gap   |  | pad 12px, r=44px    |  |    |
|    |  CRM, schedule & live PDF   |         |  |  +---------------+  |  |    |
|    |  quotes for commercial      |         |  |  |  (==island==) |  |  |    |
|    |  trade contractors          |         |  |  |  9:41  s w b  |  |  |    |
|    |                             |         |  |  |               |  |  |    |
|    |  +-----------------------+  |         |  |  |  Flutter App  |  |  |    |
|    |  | Try in 10 seconds     |  |         |  |  |   390 x 844   |  |  |    |
|    |  | [cal] Open today's    |  |         |  |  |   r = 32px    |  |  |    |
|    |  |       schedule        |  |         |  |  |               |  |  |    |
|    |  | [add] Build a quote   |  |         |  |  |               |  |  |    |
|    |  |       with live margin|  |         |  |  |               |  |  |    |
|    |  | [pdf] Preview the PDF |  |         |  |  |    -------    |  |  |    |
|    |  +-----------------------+  |         |  |  +---------------+  |  |    |
|    |                             |         |  +---------------------+  |    |
|    |  Stack                      |         |  matte buttons #2D313B    |    |
|    |  [Flutter] [Dart 3] [BLoC]  |         |  shadow 0 24 64 rgba 16%  |    |
|    |  [Clean architecture]       |         +---------------------------+    |
|    |  [Offline-first] [PDF]      |                                          |
|    |                             |                                          |
|    |  +-----------------------+  |                                          |
|    |  | Tobías Gutiérrez      |  |                                          |
|    |  | Mobile Software       |  |                                          |
|    |  | Engineer              |  |                                          |
|    |  | GitHub  LinkedIn      |  |                                          |
|    |  | Email                 |  |                                          |
|    |  +-----------------------+  |                                          |
|    |  Sample commercial data     |                                          |
|    +-----------------------------+                                          |
+-----------------------------------------------------------------------------+
```

**Exact specifications:**
- **Stage layout:** `Row` centered inside `ConstrainedBox(maxWidth: 1120)`, horizontal padding `40px` (`24px` between `900–1023px` so `390 + 48 + 414 + 48 = 900px` fits with zero overflow), vertical padding `24px`.
- **Left sidebar width:** Fixed `400px` (`390px` at `900–1023px`, within required `390–410px` range). Left-aligned content vertically centered against the phone.
- **Brand mark (`36×36`):** Flat `#0F766E` rounded square (`radius: 8px`) with crisp white geometric drafting-rule icon (`Icons.architecture_rounded` or minimal 3-line SVG/CustomPainter glyph — zero gloss, zero gradient). Wordmark `FieldQuote` (`28px w600 #16181D`).
- **Lead copy (2 sentences max):** `"CRM, field schedule, and instant PDF estimates for commercial trade contractors. Built for fast on-site quoting with live margin checks."` (`15px w400 #4B515E`, line height `24px`).
- **"Try in 10s" hint card:** `stageSurface #F5F3EE`, `1px` `#D2CEC4` border, radius `16px`, padding `16px`. Header `Try in 10s` (`14px w500 #16181D`). Three quiet rows (`8px` gap, `16px` Material Rounded icon in `#0B5D57` + `13px w400 #4B515E` text):
  - `Icons.calendar_today_rounded` — `Inspect Today's chronological field visits`
  - `Icons.add_rounded` — `Tap Build quote to test live margin math`
  - `Icons.picture_as_pdf_rounded` — `Open Quote Document Preview for the PDF`
- **Monochrome stack tags:** `Wrap` with `8px` spacing/runSpacing. Tags: `Flutter`, `Dart 3`, `BLoC`, `Clean architecture`, `Offline-first`, `PDF preview`. Style: `#E3E0D8` fill, `1px` `#D2CEC4` hairline, radius `6px`, padding `4px 12px`, text `12px w500 #3E4451`. Zero colored pills, zero emojis.
- **Author card:** `stageSurface #F5F3EE`, `1px` `#D2CEC4` border, radius `16px`, padding `16px`.
  - Name: `Tobías Gutiérrez` (`15px w600 #16181D`)
  - Role: `Mobile Software Engineer` (`13px w400 #4B515E`) — **no academic institution, university, or student label anywhere**.
  - Links row (`16px` gap, each `minHeight: 44px` hit target, `#0B5D57` `13px w500`, underline on hover/focus, `2px` `#0F766E` focus ring): `GitHub`, `LinkedIn`, `Email`.
- **Footer disclaimer:** `Runs locally in your browser with sample trade data` (`12px w400 #59606F`).
- **Right phone frame:**
  - Inner logical viewport: **exact `390×844`**, `ClipRRect(borderRadius: BorderRadius.circular(32))`.
  - Outer bezel: matte `#1E2128`, `12px` uniform padding -> **`414×868`**, `borderRadius: BorderRadius.circular(44)` (`44 - 12 = 32` exact nested radius math!).
  - Hardware side buttons: flat `#2D313B`, `3px` wide (`left` mute `28px`, vol up/down `48px` each; `right` power `64px`).
  - Dynamic Island: `108×28`, radius `14px`, `#111317`, centered `8px` below top screen edge, **overlaying only the `44px` simulated safe area** so no app header is ever overlapped.
  - Simulated status bar: left `9:41` (`12px w600 #16181D`, tabular), right compact Material icons (`signal_cellular_alt_rounded`, `wifi_rounded`, `battery_full_rounded`, `14px`, `#16181D`).
  - Home indicator: `128×4`, radius `2px`, `#16181D` at `30%` opacity, centered `8px` above bottom screen edge inside `20px` bottom safe area.
  - **Inject `MediaQuery`** inside the clipped screen with `size: Size(390, 844)`, `padding: EdgeInsets.only(top: 44, bottom: 20)` so `SafeArea` and scroll clearances behave identically to an actual phone!
  - **Height responsiveness:** Wrap the `414×868` bezel in `FittedBox(fit: BoxFit.scaleDown)` constrained by viewport height minus `48px` vertical margin, so shorter laptop screens (e.g., `1280×720`) display the full device cleanly without clipping the top or bottom bezel.

### 8.2 `#initial-loader` Curtain (`web/index.html`)

Instant zero-flash curtain rendered before Flutter Web boots, painted in exact app ground `#F7F6F2` with zero external font/image requests.

```css
#initial-loader {
  position: fixed;
  inset: 0;
  z-index: 9999;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 16px;
  background: #F7F6F2;
  color: #16181D;
  font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
  transition: opacity 240ms cubic-bezier(0.22, 1, 0.36, 1);
}
#initial-loader.hidden {
  opacity: 0;
  pointer-events: none;
}
.fq-mark {
  width: 40px;
  height: 40px;
  border-radius: 10px;
  background: #0F766E;
  display: grid;
  place-items: center;
}
.fq-title {
  font-size: 20px;
  font-weight: 600;
  letter-spacing: -0.02em;
  line-height: 24px;
  margin: 0;
}
.fq-sub {
  font-size: 13px;
  font-weight: 400;
  color: #636A78;
  margin: 0;
}
.fq-track {
  width: 120px;
  height: 2px;
  background: #E2DFD7;
  overflow: hidden;
  border-radius: 1px;
  margin-top: 8px;
}
.fq-bar {
  width: 48px;
  height: 100%;
  background: #0F766E;
  transform: translateX(-48px);
  animation: fq-slide 1100ms cubic-bezier(0.22, 1, 0.36, 1) infinite;
}
@keyframes fq-slide {
  0% { transform: translateX(-48px); }
  100% { transform: translateX(120px); }
}
@media (prefers-reduced-motion: reduce) {
  .fq-bar { width: 64px; transform: none; animation: none; }
  #initial-loader { transition: none; }
}
```

- Remove `#initial-loader` from DOM `260ms` after Flutter's `flutter-first-frame` event fires.
- Include `role="status"` and `aria-live="polite"` with `<title>FieldQuote — Commercial Service CRM & Quotes</title>` and `<meta name="theme-color" content="#F7F6F2">`.
- Keep the bar strictly flat `#0F766E` on `#E2DFD7` — zero neon glow, zero blurred spinner, zero exclamation marks. The sliding animation is active solely during initial engine boot and disappears permanently when `#initial-loader` is removed from the DOM on `flutter-first-frame`.

---

## 9. Accessibility & `Semantics` Checklist (WCAG 2.2 AA)

### 9.1 Touch Targets & Reflow

- [ ] Every interactive control (`IconButton`, filter chip, quantity stepper `-`/`+`, trash delete, close `X`, tab bar item, text link, client row chevron) has minimum hit box **`44×44px`** (visual glyph may stay `16–20px` inside padded box).
- [ ] All 4 tabs and 4 modal sheets reflow vertically without horizontal overflow down to **`320px`** width (WCAG 1.4.10).
- [ ] Text scales smoothly up to **`200%`** (`MediaQuery.textScalerOf`) without clipped lines, overlapping KPI cells, or `RenderFlex overflowed` banners (use `ConstrainedBox(minHeight: ...)` instead of rigid fixed heights on content cards).

### 9.2 Required `Semantics` Labels

| Component | Exact `Semantics` Specification |
| --- | --- |
| Bottom nav tab | `selected: isActive`, `button: true`, label: `"Today tab, 4 site visits"` / `"Quotes tab, 7 quotes"` / `"Clients tab, 5 accounts"` / `"Pricebook tab"` |
| KPI cell | Merged semantics: `"Open pipeline, $18,450, 3 sent quotes"` |
| Schedule visit card | Header + merged metadata: `"10:30 AM, Harborview Cold Storage, Walk-in freezer seal, active visit"` |
| Quote row card | Button merged: `"Quote FQ-2041, Northgate Mechanical, Sent, $4,850, 38 percent margin, healthy"` |
| `MarginIndicatorBar` | Label: `"Gross margin 38 percent, healthy, above 35 percent target"` |
| `StatusTag` | Explicit text label (never color dot alone) |
| Quantity stepper | Separate buttons: `"Decrease quantity for Freezer gasket kit"` / `"Increase quantity for Freezer gasket kit"`, live value `"Quantity 2"` |
| Delete line item | `"Remove Freezer gasket kit from quote"` |
| Business profile button | `"Open business profile settings"` |
| Close modal button | `"Close New quote"` / `"Close PDF preview"` |
| Search input | `label: "Search quote ID or client"`, clear button `"Clear search"` |
| Loading state | `Semantics(liveRegion: true, label: "Loading quotes")` |
| Error banner | `Semantics(liveRegion: true, label: "Error: Could not load quotes. Check local storage and try again.")` |
| PDF Preview sheet | Header `"Estimate preview for quote FQ-2041, total $4,849.60"`; signature status `"Accepted by David Alvarez on May 19, 2026"` or `"Awaiting client signature"` |
| Showcase links | `"Open Tobías Gutiérrez GitHub profile"`, `"Open LinkedIn profile"`, `"Send email to Tobías Gutiérrez"` |

### 9.3 Keyboard Navigation & Focus Management

- [ ] Every tappable card, chip, button, and desktop link supports `Tab` / `Shift+Tab`, `Enter`, and `Space`.
- [ ] Visible focus ring: `2px` solid `#0F766E` with `2px` offset (`FocusBorder` / `WidgetStateProperty` outline). Never suppress focus outlines.
- [ ] Modal bottom sheets (`Quote Builder`, `Quote Document Preview`, `Add Client`, `Business Profile`) trap focus inside the sheet, dismiss cleanly on `Escape`, and restore focus to the invoking trigger button.
- [ ] Focused inputs stay scrolled clear of sticky calculation footers and mobile virtual keyboards (WCAG 2.4.11 Focus Not Obscured).
- [ ] Status meaning NEVER relies solely on color (WCAG 1.4.1): pair color with text label (`Draft`/`Sent`/`Approved`/`Declined`, `Healthy`/`Tight`/`Low`) and distinct dot/icon glyphs.

### 9.4 Implementation Verification Gate

Before marking any screen complete:
1. Verify zero `FontWeight.w700`/`bold`/`w800`/`w900` across `lib/`.
2. Verify zero `Colors.*` neon/purple/gradient decorations or emoji characters in `lib/` and `web/index.html`.
3. Verify zero `FIUBA`, `UBA`, `university`, or `student` strings anywhere in code or UI.
4. Capture and visually inspect screenshots for `Today`, `Quotes`, `Clients`, `Pricebook`, `Quote Builder`, `Quote Document Preview`, `DesktopShowcaseWrapper` (`1440×900` and `1280×720`), `Empty` state, and `390×844` mobile edge-to-edge.
