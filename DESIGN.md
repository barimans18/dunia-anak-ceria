# DESIGN.md - Dunia Anak Ceria

## Identity & Audience

- **Product:** Dunia Anak Ceria (offline-first interactive learning & storybook app for toddlers aged 1 to 5 years old, assisted by parents).
- **Personality:** Warm, calm, tactile, joyful picture-book world. Feels like opening a sturdy board book in morning sunlight, not a flashing arcade or SaaS dashboard.
- **Visual Anchor:** Harmonized with the warm sunlit Indonesian storybook illustrations already in `assets/images/stories/` (warm wood, teal-emerald foliage, golden honey sun, soft cream daylight).
- **Dial:** `ENERGY 2 / RHYTHM 2 / MOTION 2`
  - **ENERGY 2 (Balanced):** Cheerful and inviting without visual overload or screaming neon gradients.
  - **RHYTHM 2 (Consistent with purposeful breaks):** Home mixes 1 featured interactive card with clean category grids; learning screens focus on 1 clear Stage Card plus a calm grid below.
  - **MOTION 2 (Responsive & intentional):** Bouncy tactile tap feedback (`BouncyCard`) and gentle pop animation only on user tap or item selection. No endless looping pulses that distract toddlers.

## Color System (WCAG AA Verified)

Active palette is strictly capped at **3 core colors + 1 accent color** on a warm neutral canvas (R-29).

### Neutrals (Canvas & Ink)
- **Canvas Primary (Warm Cream):** `#FFFDF7` - Soft paper-like background that reduces glare on children's eyes.
- **Surface Card:** `#FFFFFF` - Clean elevated white for interactive tiles.
- **Surface Soft (Sand):** `#F5EFE2` - Subtle resting background for secondary chips, inactive tabs, and subtle dividers.
- **Border Hairline:** `#E7DFCE` - Warm sand outline for unselected grid tiles (1.5px).
- **Text Primary (Deep Ink):** `#1E293B` - 14.3:1 contrast on Warm Cream.
- **Text Secondary (Warm Slate):** `#475569` - 7.4:1 contrast on Warm Cream.

### Core Colors (3)
- **Storybook Teal (Core 1 - Learning & Nature):** `#0F766E` (white text 5.4:1) / Soft Tint `#E6F5F3` / Border `#99D5CE`
- **Daylight Sky (Core 2 - Vehicles & Motion):** `#0369A1` (white text 6.0:1) / Soft Tint `#E8F4FD` / Border `#93C5FD`
- **Story Berry (Core 3 - Stories & Emotions):** `#BE123C` (white text 6.5:1) / Soft Tint `#FFF0F3` / Border `#FDA4AF`

### Deliberate Accent (1)
- **Sunny Honey (Primary Action & Focus Accent):** `#F59E0B` / `#FBBF24`
  - **Important Contrast Rule (R-25):** Never place white text on `#FBBF24` or `#F59E0B`. Always pair Honey surfaces with **Deep Cocoa `#451A03`** (9.5:1 contrast) or **Honey Ink `#78350F`** on `#FEF3C7` tint (7.8:1 contrast).

### Semantic Support (Only for Reading/Plum & Fruits)
- **Plum Ink (Reading Module):** `#7E22CE` (white text 6.9:1) / Soft Tint `#F5EEFE`

## Typography (R-06)

- **Primary Font Family:** `Fredoka` (via `google_fonts`) across the entire app for rounded, open letterforms that toddlers learning letters can recognize easily.
- **No mixed comic fonts:** Remove `ComicNeue` and inconsistent font overrides; use `Fredoka` consistently (with `tabularFigures` when displaying numbers 1 to 10).
- **Minimum readable sizes (Mobile Scale):**
  - Display / Stage Word: `24-28sp` (Bold/ExtraBold)
  - Screen Title: `19-20sp` (Bold)
  - Card Title: `15-16sp` (SemiBold/Bold)
  - Syllable Chip: `15sp` (Bold)
  - Subtitle / Helper: minimum `12-13sp` (never `9-10sp` micro-text)

## Layout, Breakpoints & Touch Targets (`antislop-layoutmobile`, R-03)

- **3-State Responsive Breakpoints (content-driven):**
  - **Compact Phone (`< 540dp`):** 2-column grids, stacked Stage Card (compact height so at least 2 full rows of tiles remain visible below), single concise top bar on learning screens.
  - **Medium / Fold / Tablet Portrait (`540dp - 899dp`):** 3-column grids, centered max-width Stage Card (`maxWidth: 560dp`) so it never stretches awkwardly wide.
  - **Expanded / Tablet Landscape (`>= 900dp`):** 4-column grids; Stage Layout splits into side-by-side 45:55 (Stage left, Grid right).
- **Navigation Chrome Budget:**
  - `TopKioskBar` and `BottomNav` are shown only on top-level tabs (`Beranda`, `Belajar`, `Kartun`, `Suaraku`).
  - Inside learning screens (`Sahabat Satwa`, `Kendaraan`, `Buah`, `Membaca`, `Angka`, `Rutinitas`, `Emosi`, `Cerita`), hide both `TopKioskBar` and `BottomNav` and display a single clean **Focused Learning Top Bar** (52dp Back button + clear title). This reclaims >130dp of screen height and prevents toddlers from accidentally tapping out of an activity.
- **Toddler-Safe Tap Targets:**
  - Every interactive button (Back, Parent Gate, Tabs, Vowel buttons, Nav items) must be at least **48x48dp** (exceeding the 44dp mobile floor) with at least **10-12dp** spacing between adjacent targets.
- **Radius & Elevation Hierarchy (R-11, R-12):**
  - Stage Card / Featured Banner: `28dp` radius + single soft warm shadow (`blurRadius: 16`, `alpha: 0.08`).
  - Grid Cards: `22dp` radius, flat white with `1.5dp` warm sand border (no heavy floating shadow on every tile); selected state uses `2.5dp` colored border + soft tint fill.
  - Action Buttons: `16dp` radius (not every element pill-shaped).

## Visual Assets & Iconography (R-04, R-22)

- **UI & Navigation Icons:** Chunky, rounded duotone SVG icons stored in `assets/icons/ui/` (never raw OS emojis for navigation, back arrows, speaker, or buttons).
- **Learning Illustrations (Animals, Vehicles, Fruits, Routines, Emotions):**
  - **Standard:** Microsoft Fluent Emoji (Flat SVG / 3D WebP, MIT License) stored in `assets/images/{animals,vehicles,fruits,routines,emotions}/` and rendered via a unified `EduAssetIcon` widget with graceful fallback until every asset file is populated.
  - **Presentation:** Displayed large and crisp inside a soft tinted circular/squircle stage badge, with zero decorative status badges (`INTERAKTIF TERPILIH`, `100% BEBAS KUOTA`, `FAVORIT BALITA`).

## Identity Motif

- **Board-Book Tactile Frame:** Warm cream paper canvas + soft chunky rounded cards + gentle honey-amber active pill indicator + `BouncyCard` press squish (0.95 scale, 120ms).
