# Studio Commander — Style Guide

**Source:** [New Day Figma prototype](https://www.figma.com/proto/90AJxKLTSA5LxttLHqzs59/New-Day?node-id=1-2)
**Canvas size:** 1728 × 3304px (MacBook Pro 16")
**Extracted from:** Figma MCP `get_design_context` + `get_variable_defs` · April 29, 2026

---

## 1. Color System

### 1.1 Global Variables

Defined as Figma variables on the root canvas:

| Token | Hex | Usage |
|---|---|---|
| `Colors/Grayscale/white` | `#ffffff` | Surfaces, cards, nav bar |
| `Colors/Grayscale/black` | `#1a1a1a` | Primary text, metric numbers |

---

### 1.2 Page & Surface Colors

| Name | Hex | Usage |
|---|---|---|
| Page background | `#e6e9e9` | Canvas / app shell |
| Card surface | `#ffffff` | All standard cards |
| Card surface / muted | `#f8f8f8` | Subtle inner containers, completed action rows |
| Card surface / neutral | `#f4f4f4` | Inactive tab backgrounds |
| Card surface / warm | `#fffcfc` | Critical alert card fill |
| Card surface / amber warm | `#fffefc` | Warning alert card fill |
| Card surface / critical deep | `#fffbfb` | KPI alert panel fill |
| Card surface / expanded row | `#fff4f4` | Expanded critical row header |

---

### 1.3 Text Colors

| Name | Hex | Usage |
|---|---|---|
| Black | `#1a1a1a` | Primary body text, metric numbers |
| Near-black | `#2d2d2d` | Section labels ("Daily Summary", "Daily Operations") |
| Dark | `#3a3a3a` | Body text in completed items |
| Mid | `#595959` | Supporting body text |
| Subdued | `#707070` | Sub-section labels ("What I did this morning") |
| Muted | `#4f4f4f` | Persona subtitles (e.g. "Operations Manager") |
| Muted 2 | `#4d4d4d` | Location line ("Santa Monica, CA") |
| Metric label | `#636363` | KPI card labels (small) |
| Placeholder | `#666666` | Search bar placeholder |
| Light muted | `#9eaeb1` | Sub-card labels ("Network Top Studios") |

---

### 1.4 Semantic / Status Colors

#### Success / Positive

| Name | Hex | Usage |
|---|---|---|
| Success green | `#00a63e` | "Completed" badge background |
| Teal action | `#005f5a` | Primary CTA buttons (dark teal) |
| Teal action border | `#009689` | Button avatar ring, "Briefed: Sera" badge |
| Recovery teal | `#009689` | "Briefed: Sera" badge background |
| Lime accent | `#aaff85` | Win card accent text, up-arrow badge |
| Yellow score | `#ffde22` | Studio Health Score number |

#### Warning / Caution

| Name | Hex | Usage |
|---|---|---|
| Amber / Symon | `#e58704` | Symon card border, header, CTA bar |
| Amber dark text | `#814b00` | Warning inline text, "3 warning" label |
| Orange Symon text | `#b84d00` | "Symon" name inline in body text |

#### Critical / Error

| Name | Hex | Usage |
|---|---|---|
| Critical red text | `#a40000` | "4 Urgent Issues" text, "4 critical" label |
| Critical light badge bg | `#ffe8e8` | Negative delta badge background |
| Critical light badge border | `#ffd1d1` | Negative delta badge border |
| Alert card border | `#ce6c6c` | Critical row borders |
| Alert header border | `#ce6c6c` | Warning card left / top borders |
| Urgent badge bg | `#ffdcdb` | "4 Urgent Issues" badge background |
| Urgent badge border | `#ff7f7f` | "4 Urgent Issues" badge border |
| Alert panel border | `#a40000` | KPI alert panel border (darkest critical) |
| Coral red | `#ff7c7c` | "Your gap: 14 pts" in Network Top Studios |

---

### 1.5 Brand / AI Persona Colors

#### Symon (Operations)

| Name | Hex | Usage |
|---|---|---|
| Symon amber | `#e58704` | Card border, header bar, icon accent |
| Symon amber light | `#ffdcdb` | Urgent alert badge fill |
| Symon amber text dark | `#b84d00` | "Symon" inline text |

#### Sera (Marketing)

| Name | Hex | Usage |
|---|---|---|
| Sera teal | `#009689` | "Briefed: Sera" badge, avatar ring |
| Sera teal dark | `#025e56` | "Sera" inline text in body |
| Sera teal deepest | `#005f5a` | Sera CTA button background |

#### Navigation Active

| Name | Hex | Usage |
|---|---|---|
| Nav active deep navy | `#1e1279` | Active tab pill background ("Daily Overview") |

#### Actions Badge / Accent

| Name | Hex | Usage |
|---|---|---|
| Purple badge | `#674b9f` | "Actions" counter pill |
| Slate purple button | `#5e5e9b` | "Review Recovery Plan" button |

---

### 1.6 Gradient Cards

Two hero summary cards use full-bleed gradients:

**Win card (green — "Win - Overnight")**
```
linear-gradient(107.67deg, rgb(26, 41, 27) 3.32%, rgb(24, 99, 29) 141.04%)
```
Dark forest green to medium green. Accent text: `#aaff85`.

**Studio Health Score card (purple)**
```
linear-gradient(102.08deg, rgb(23, 21, 44) 2.28%, rgb(78, 71, 146) 111.74%)
```
Very dark navy to mid purple. Score number: `#ffde22`.

**Network Top Studios sub-card (within health score card)**
- Background: `#312c5a` (deep purple)
- Border: `#e8e5ff` (soft lavender)
- Number: `#e8e5ff`

---

### 1.7 Border Colors

| Name | Hex | Usage |
|---|---|---|
| Standard border | `#cdcdcd` | Search bar outer border |
| Divider | `#d4d4d4` | Profile area left rule |
| Card divider | `#d9d9d9` | Metric card borders |
| Light gray border | `#cecece` | Neutral row borders, completed item |
| Critical row border | `#ce6c6c` | Warning and critical card borders |
| Amber border | `#e58704` | Symon card, persona avatar ring |

---

## 2. Typography

### 2.1 Font Families

Three typefaces are used:

| Font | Weights Used | Role |
|---|---|---|
| **Inter** | Regular, Medium, SemiBold, Bold | Primary typeface — all UI text |
| **SF Pro Text** | Medium, Bold | Search bar, action badge counter |
| **Roboto** | Medium (`wdth: 100`) | Delta/change values, metric figures |

**Inter is the dominant font.** SF Pro Text appears in secondary functional components. Roboto is used exclusively for numeric change indicators and KPI card values.

---

### 2.2 Type Scale

All sizes from the Figma file:

| Size | Weight | Font | Usage |
|---|---|---|---|
| 48px | Bold | Inter | Hero numbers (+$840, "88" benchmark score) |
| 32px | Bold | Inter | AI persona name ("Symon" header) |
| 24px | Bold / Medium | Inter | Card section titles ("Win - Overnight", "Studio Health Score", "Symon" KPI panel) |
| 24px | Medium | Roboto | KPI card metric numbers (Expired, Opportunity) |
| 20px | SemiBold | Inter | Table row labels, KPI row titles ("Total Revenue", "DVA Score") |
| 20px | Medium | Inter | Section labels, tab names, card sub-labels |
| 20px | Bold | Inter | Persona name in tab ("Daily Overview") |
| 18px | Medium | Inter | KPI alert narrative body text |
| 17px | Bold | Inter | Sub-section heading ("KPIs That Triggered This Alert") |
| 16px | SemiBold | Inter | Item titles (action row titles, badge labels) |
| 16px | Medium | Inter | Body text, descriptive supporting content |
| 16px | Medium | Roboto | Delta badge text ("10% below target", "-12/+3") |
| 16px | SemiBold | SF Pro Text | Search bar placeholder |
| 15px | Bold | Inter | Sub-card small labels ("Network Top Studios") |
| 14px | SemiBold | Inter | KPI card labels ("Expired", "Opportunity") |
| 14px | Regular | Inter | Location subtitle ("Santa Monica, CA") |
| 14px | Bold | SF Pro Text | Counter badge ("3" in Actions) |

---

### 2.3 Line Height

| Context | Line Height |
|---|---|
| Single-line UI text (labels, headings) | `normal` |
| Multi-line body text | `1.5` |
| Metric numbers | `normal` |

---

### 2.4 Text Treatment Patterns

**Inline semantic emphasis** — used within body paragraphs to make AI insights scannable:
- Bold Inter for numbers and entity names: `34 expired packages`, `$5,100`
- Colored inline names: `Symon` in amber `#b84d00`, `Sera` in teal `#025e56`

**Section label + rule** — section headers pair a medium-weight label with a full-width hairline rule:
```
[Section Label]  ————————————————————————————
```
Label: 20px Inter Medium, `#2d2d2d`. Rule: 1px line, extends to full width.

---

## 3. Spacing & Layout

### 3.1 Grid

- **Canvas width:** 1728px (MacBook Pro 16")
- **Horizontal page padding:** 24px each side
- **Content area:** 1680px wide
- **Two-column layout:** equal-width columns (1:1 split) with 24px gutter
  - Used for: Win card + Health Score card, Symon panel + Sera panel
- **Four-column mini-grid:** used inside KPI drill-down cards (metric stat cards)

---

### 3.2 Spacing Scale

Extracted from gap and padding values in the file:

| Value | Usage |
|---|---|
| 4px | Icon-to-label micro gap (arrow badge) |
| 10px | Default inner card gap (items within a row) |
| 12px | Badge padding (pill badges), inner icon padding |
| 16px | Search bar inner padding |
| 24px | Card internal padding, column gutter, section gap |
| 32px | Within-card section gap (persona header to content) |
| 34px | Gap between major content sections |
| 64px | Bottom page padding |

---

### 3.3 Layout Zones

The single-page design stacks these zones top to bottom:

1. **Top navigation bar** — 101.78px tall · white bg · bottom shadow
2. **Tab bar** — 68px tall · white bg · rounded card with shadow
3. **Content area** — full width, 24px padding
   - `Daily Summary` zone: two full-width hero gradient cards
   - `Daily Operations` zone: two-column card layout (Symon / Sera)
   - `KPI Intelligence` zone: single-column expanded detail panel
   - `Tomorrow` callout: full-width amber strip
   - `Chat input` footer: full-width neutral strip

---

## 4. Shape & Radius

### 4.1 Border Radius Scale

| Radius | Usage |
|---|---|
| 4px | Up/down arrow change badge |
| 8px | Action item rows, inner tags, CTA buttons, metric cards |
| 12px | Primary cards, tab pills, section containers |
| 14px | Status badge pills (Completed, Briefed: Sera, etc.) |
| 21px | Avatar / profile circle |
| 27px | Search bar (full pill) |
| 33554400px | Counter badge (near-infinite, fully circular) |

**Pattern:** Cards use 12px. Badges use 14px. Buttons use 8px. Only the search bar and counter badge are fully circular.

---

### 4.2 Border Usage

| Pattern | Specification |
|---|---|
| Symon card | 2px solid `#e58704` |
| Critical alert card | 1px solid `#ce6c6c` |
| Warning card | 1px solid `#814b00` |
| KPI alert panel | 1px solid `#a40000` |
| Standard neutral row | 1px solid `#cecece` |
| Metric stat card | 1px solid `#d9d9d9` |
| Search bar | 2px solid `#cdcdcd` |
| Network Top Studios sub-card | 1px solid `#e8e5ff` |
| Avatar ring (Symon context) | 2px solid `#e58704` |
| Avatar ring (Sera context) | 0.783px solid `#009689` |

---

## 5. Elevation & Shadow

Two shadow levels are used:

| Level | Value | Usage |
|---|---|---|
| Soft | `0px 4px 11.9px rgba(0,0,0,0.07)` | Top navigation bar |
| Medium | `0px 4px 10.9px rgba(0,0,0,0.13)` | Tab bar card |

Cards in the main content area are flat (no shadow) and rely on borders and background color contrast for separation.

---

## 6. Iconography

### 6.1 Icon System

All icons are 24×24px. Based on class names and node names, the design uses **Google Material Symbols / Material Icons**:

| Icon name | Usage |
|---|---|
| `wb_sunny` | Morning section label, "What I did this morning" |
| `bar_chart` | "Key Metrics" tab |
| `check_circle` | "Actions" tab, completed item indicator |
| `local_fire_department` | Healthy streak indicator |
| `arrow_drop_up` | Positive delta indicator |
| `warning-sign` | Critical and warning alert items |
| `calendar` | Timestamp next to status badges |
| `remove_red_eye` | "Monitoring: Daily" label |
| `letter` | Outreach/communication action item |
| `zoom` | Search / magnify in nav |
| `alarm` | Notifications bell in nav |
| `chevron-down` | Expandable KPI row chevron |

18px icons are used in a few places (calendar in badges, monitoring eye icon).

### 6.2 Icon Color

Icons inherit contextual color:
- In nav: black `#1a1a1a`
- In Symon card headers: `#707070` (muted gray)
- In completed badges: white
- In warning items: contextual to severity

---

## 7. Component Patterns

### 7.1 Navigation Bar

```
bg: white
height: ~102px (auto)
padding: 24px all sides
shadow: 0px 4px 11.9px rgba(0,0,0,0.07)
layout: space-between (logo | search | profile)
```

**Logo / Studio name:**
- Studio name: 20px Inter SemiBold, `#1a1a1a`
- Location: 14px Inter Regular, `#4d4d4d`

**Search bar:**
- Width: 704px
- Border: 2px `#cdcdcd`, radius 27px (full pill)
- Placeholder: 16px SF Pro Text Medium, `#666666`

**Profile area:**
- Icons: 24px Material, separated by left border `#d4d4d4`
- Avatar: 42px circle, rounded fully

---

### 7.2 Tab Bar

```
bg: white
padding: 10px
border-radius: 12px
shadow: 0px 4px 10.9px rgba(0,0,0,0.13)
gap: 10px
```

**Active tab:**
- bg: `#1e1279` (deep navy)
- text: white
- border-radius: 12px
- padding: 12px

**Inactive tab:**
- bg: `#f4f4f4`
- text: black
- border-radius: 12px
- padding: 10–12px

**Tab label:** 20px Inter Medium

**Counter badge on tab:**
- bg: `#674b9f`
- text: white, 14px SF Pro Text Bold
- border-radius: full pill (33554400px)
- padding: 4px 12px

---

### 7.3 Section Divider

```
[Label text]  [hairline rule extending full width]
```
- Label: 20px Inter Medium, `#2d2d2d`
- Rule: 1px height, full flex-grow, subtle gray

---

### 7.4 Hero Cards (Full-Gradient)

Two equal-width gradient cards in the Daily Summary row:

**Win Card:**
- Gradient: dark green → medium green (see Section 1.6)
- Internal layout: `flex gap-32px items-center`
- Padding: 24px
- Border-radius: 12px
- Accent: `#aaff85` for title, numbers, up-arrow badge
- Body text: white, 16px Inter SemiBold

**Studio Health Score Card:**
- Gradient: dark navy → mid purple (see Section 1.6)
- Contains: gauge circle, text block, sub-card
- Score number: `#ffde22`, 32px Inter Bold
- Sub-card: `#312c5a` bg, `#e8e5ff` border and text

---

### 7.5 AI Persona Cards (Symon / Sera)

The main two-column section. Each column contains one persona card.

**Symon card:**
```
bg: white
border: 2px solid #e58704
border-radius: 12px
padding: 24px
gap: 32px (between header and content rows)
```

**Sera card:**
```
bg: white
border: 2px solid [teal variant]
border-radius: 12px
padding: 24px
```

**Persona header row (within card):**
- Avatar: 69px circle with 2px persona-colored border
- Name: 32px Inter Bold, black
- Title: 20px Inter Medium, `#4f4f4f`
- Alert badge (right-aligned): see Badge patterns

---

### 7.6 Action Item Rows

Three visual states:

**Completed:**
```
bg: #f8f8f8
border: 1px solid #cecece
border-radius: 8px
padding: 12px
```
Contains: check icon + title (20px SemiBold) + body (16px Medium) + green pill badge

**Critical / Warning:**
```
bg: #fffcfc
border: 1px solid #ce6c6c
border-radius: 8px
padding: 12px
```
Contains: warning icon + title (20px SemiBold) + body (16px Medium) + status badge

**Amber / Watching:**
```
bg: #fffefc
border: 1px solid #814b00
border-radius: 8px
padding: 12px
```

---

### 7.7 KPI Intelligence Panel

```
Header bar:
  bg: #e58704
  border-radius: 12px 12px 0 0
  padding: 12px 24px
  icon + label: white, 20px Inter SemiBold

Body panel:
  bg: white
  border: 2px solid #e58704
  border-radius: 0 0 12px 12px
  padding: 24px
  gap: 32px
```

**Persona sub-header within panel:**
- Avatar: 49.4px circle with 1.4px amber border
- Name: 24px Inter Bold
- Metrics line: 16px Inter Medium, `#707070`
- Critical/warning counts: inline colored text

**Alert narrative block:**
```
bg: #fffbfb
border: 1px solid #a40000
border-radius: 12px
padding: 24px
text: 18px Inter Medium, black
```

**KPI row (expandable):**
```
bg: #fffcfc
border: 1px solid #ce6c6c
border-radius: 8px
padding: 12px
```
Contains: label (20px SemiBold) + value (20px SemiBold) + delta badge + chevron

**Metric stat cards (4-up grid):**
```
bg: white
border: 1px solid #d9d9d9
border-radius: 8px
padding: 16px
height: 89px
label: 14px Inter SemiBold, #636363
value: 24px Roboto Medium, #1a1a1a
```

---

### 7.8 Badges & Pills

| Badge type | bg | border | text | radius |
|---|---|---|---|---|
| Completed | `#00a63e` | none | white | 14px |
| Briefed: Sera | `#009689` | none | white | 14px |
| Monitoring | `#f8f8f8` | `1px #a1a1a1` | `#1a321b` | 14px |
| Negative delta | `#ffe8e8` | `1px #ffd1d1` | `#a40000` | 14px |
| Urgent issues | `#ffdcdb` | `1px #ff7f7f` | `#a40000` | 8px |
| Counter (Actions) | `#674b9f` | none | white | full pill |
| Live badge | green | — | white | pill |
| Scheduled badge | neutral | — | neutral | pill |

---

### 7.9 CTA Buttons

Two button styles appear in the design:

**Primary CTA (dark teal — Sera-branded):**
```
bg: #005f5a
padding: 12px
border-radius: 8px
text: 16px Inter SemiBold, white
Contains: small avatar (27px) + label + arrow icon
```

**Secondary CTA (slate purple):**
```
bg: #5e5e9b
padding: 12px
border-radius: 8px
text: 16px Inter SemiBold, white
No icon
```

---

## 8. Use of Space

### 8.1 Breathing Room Principles

**Generous card padding.** All cards use a consistent 24px internal padding. This gives the content room to breathe and prevents visual crowding even when cards contain dense operational data.

**Consistent section gaps.** The gap between the major horizontal sections (Daily Summary → Daily Operations → KPI Intelligence) is 34px. Within a section, cards are spaced 24px apart. This creates a clear visual hierarchy without explicit section containers.

**Content-to-edge discipline.** The page never breaks the 24px rail. Everything is contained within the 1680px content area even on a 1728px canvas.

### 8.2 Two-Column Rhythm

The layout uses an even 1:1 two-column split for all major content pairs. No column is given visual priority through width — the AI personas (Symon and Sera) are presented as equals. The 24px gutter between columns is consistent with all other spacing tokens.

### 8.3 White Card on Gray Canvas

Cards are white on an `#e6e9e9` cool gray canvas. This is a deliberate choice: the canvas recedes and the cards advance. There is no shadow or depth trick needed — the color contrast carries the separation.

The exception is the two gradient hero cards, which use the canvas space as a stage — they span full width and use dramatic dark backgrounds to signal importance.

### 8.4 Section Headers as Anchors

Section labels ("Daily Summary", "Daily Operations") are paired with a full-width hairline rule. The rule serves as both a separator and a visual anchor. The label is always left-aligned at 20px, creating a predictable reading entry point for every section.

### 8.5 Inline Density vs. Card Density

Within action item rows, content is dense: icon + title + body + badge + timestamp stacked in 12px-padded containers. This density is deliberate — these are operational items the owner needs to scan quickly. The density signals "this requires your attention."

The hero cards at the top do the opposite — they use generous 32px internal gaps and very few elements, signaling "this is the headline."

---

## 9. Summary: Token Quick Reference

```css
/* Surfaces */
--page-bg:         #e6e9e9;
--card-bg:         #ffffff;
--card-muted:      #f8f8f8;
--card-neutral:    #f4f4f4;
--card-warm:       #fffcfc;
--card-amber-warm: #fffefc;

/* Text */
--text-primary:    #1a1a1a;
--text-near-black: #2d2d2d;
--text-dark:       #3a3a3a;
--text-mid:        #595959;
--text-subdued:    #707070;
--text-muted:      #4f4f4f;
--text-label:      #636363;

/* Semantic */
--success:         #00a63e;
--teal-action:     #005f5a;
--teal-bright:     #009689;
--lime-accent:     #aaff85;
--yellow-score:    #ffde22;
--amber-symon:     #e58704;
--amber-text:      #814b00;
--critical:        #a40000;
--critical-light:  #ffe8e8;
--critical-border: #ce6c6c;

/* AI Personas */
--symon-primary:   #e58704;
--symon-text:      #b84d00;
--sera-primary:    #005f5a;
--sera-bright:     #009689;
--sera-text:       #025e56;
--nav-active:      #1e1279;
--action-badge:    #674b9f;
--recovery-btn:    #5e5e9b;

/* Borders */
--border-standard: #cdcdcd;
--border-divider:  #d4d4d4;
--border-card:     #d9d9d9;
--border-neutral:  #cecece;
--border-critical: #ce6c6c;

/* Gradients */
--gradient-win:    linear-gradient(107.67deg, rgb(26,41,27) 3.32%, rgb(24,99,29) 141.04%);
--gradient-health: linear-gradient(102.08deg, rgb(23,21,44) 2.28%, rgb(78,71,146) 111.74%);

/* Radius */
--radius-sm:       4px;
--radius-md:       8px;
--radius-card:     12px;
--radius-badge:    14px;
--radius-avatar:   21px;
--radius-search:   27px;
--radius-full:     9999px;

/* Spacing */
--space-1:         4px;
--space-2:         10px;
--space-3:         12px;
--space-4:         16px;
--space-5:         24px;
--space-6:         32px;
--space-7:         34px;
--space-8:         64px;

/* Shadow */
--shadow-nav:      0px 4px 11.9px rgba(0,0,0,0.07);
--shadow-tab:      0px 4px 10.9px rgba(0,0,0,0.13);

/* Typography */
--font-primary:    'Inter', sans-serif;
--font-data:       'Roboto', sans-serif;
--font-ui:         'SF Pro Text', sans-serif;
```

---

## 10. Screenshot Reference

The full-page screenshot is embedded below for visual reference. Source: Figma MCP, node `1:2`, file `90AJxKLTSA5LxttLHqzs59`.

> Screenshot provided by Figma MCP during extraction session on April 29, 2026.
> The full interactive prototype is available at:
> https://www.figma.com/proto/90AJxKLTSA5LxttLHqzs59/New-Day?node-id=1-2
