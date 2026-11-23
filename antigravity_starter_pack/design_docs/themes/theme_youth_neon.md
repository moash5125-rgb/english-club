---
name: Cyber-Minimalist Academy
colors:
  surface: '#0e131e'
  surface-dim: '#0e131e'
  surface-bright: '#343946'
  surface-container-lowest: '#090e19'
  surface-container-low: '#171b27'
  surface-container: '#1b1f2b'
  surface-container-high: '#252a36'
  surface-container-highest: '#303541'
  on-surface: '#dee2f2'
  on-surface-variant: '#bac9cc'
  inverse-surface: '#dee2f2'
  inverse-on-surface: '#2b303c'
  outline: '#849396'
  outline-variant: '#3b494c'
  surface-tint: '#00daf3'
  primary: '#c3f5ff'
  on-primary: '#00363d'
  primary-container: '#00e5ff'
  on-primary-container: '#00626e'
  inverse-primary: '#006875'
  secondary: '#ffb77f'
  on-secondary: '#4e2600'
  secondary-container: '#ff8a00'
  on-secondary-container: '#613100'
  tertiary: '#ffeac0'
  on-tertiary: '#3e2e00'
  tertiary-container: '#fec931'
  on-tertiary-container: '#6f5500'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#9cf0ff'
  primary-fixed-dim: '#00daf3'
  on-primary-fixed: '#001f24'
  on-primary-fixed-variant: '#004f58'
  secondary-fixed: '#ffdcc4'
  secondary-fixed-dim: '#ffb77f'
  on-secondary-fixed: '#2f1500'
  on-secondary-fixed-variant: '#6f3900'
  tertiary-fixed: '#ffdf96'
  tertiary-fixed-dim: '#f3bf26'
  on-tertiary-fixed: '#251a00'
  on-tertiary-fixed-variant: '#594400'
  background: '#0e131e'
  on-background: '#dee2f2'
  surface-variant: '#303541'
typography:
  display-hero:
    fontFamily: Plus Jakarta Sans
    fontSize: 56px
    fontWeight: '800'
    lineHeight: 64px
    letterSpacing: -0.03em
  display-hero-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 36px
    fontWeight: '800'
    lineHeight: 44px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 36px
    fontWeight: '700'
    lineHeight: 44px
    letterSpacing: -0.02em
  headline-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
    letterSpacing: -0.01em
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
    letterSpacing: -0.01em
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 26px
    letterSpacing: 0em
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 26px
    letterSpacing: -0.005em
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 22px
    letterSpacing: 0em
  body-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 18px
    letterSpacing: 0em
  label-md:
    fontFamily: JetBrains Mono
    fontSize: 13px
    fontWeight: '500'
    lineHeight: 18px
    letterSpacing: 0.04em
  label-sm:
    fontFamily: JetBrains Mono
    fontSize: 11px
    fontWeight: '500'
    lineHeight: 14px
    letterSpacing: 0.08em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1.5rem
  gutter-mobile: 1rem
  margin: 2.5rem
  margin-mobile: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2.5rem
---

## Brand & Style

This design system targets ambitious young adult learners (18–28) engaging with next-generation technical, creative, and code-based disciplines. The brand tone combines the razor-sharp urgency of high-tech cyberpunk with the intellectual restraint and legibility of Swiss minimalism. 

Rather than cluttered sci-fi tropes or chaotic neon washes, the aesthetic leverages disciplined restraint: vast abyssal charcoal planes, surgical typographic hierarchy, low-opacity smoked glass slabs, and deliberate strikes of concentrated kinetic light. The emotional response should be intensely focused, hyper-modern, empowering, and devoid of academic bureaucracy.

## Colors

The palette establishes an immersive nocturnal workspace engineered for marathon learning sessions without visual fatigue:

- **Neutral Foundation (`#0B101B`):** Deep obsidian charcoal-navy serves as the universal backdrop. Layered surfaces elevate outward via stepped tints of smoked obsidian (`#121927`, `#182236`, and frosted transluscent layers) rather than generic greys.
- **Primary Kinetic Accent (`#00E5FF`):** Electric Cyan represents intelligence, telemetry, active states, progress completion, and primary calls to action. It carries an intentional luminous bloom when focused or active.
- **Secondary Energy Accent (`#FF8A00`):** Neon Amber-Orange functions as an alert, streak tracker, warning indicator, and high-impact motivational trigger (such as XP boosts, live lectures, or critical deadlines).
- **Text & Structure Hierarchy:** Text utilizes ultra-pure white (`#FFFFFF`) for primary headings and code values to ensure maximum contrast against dark backgrounds, stepped down to cold slate (`#94A3B8`) for body prose and mute slate (`#475569`) for metadata.

## Typography

The typographic system creates an interplay between clean structural clarity and computational precision:

- **Headings (Plus Jakarta Sans):** Geometric, contemporary, and geometric with tight tracking. It grounds the platform in high-end product design rather than arcade novelty.
- **Body (Inter):** Highly legible across dark interfaces, engineered for dense course material, documentation, interactive transcripts, and forum discourse.
- **Labels, Telemetry & Code (JetBrains Mono):** Monospaced uppercase labels, metrics, progress counters, and micro-tags provide the distinct terminal-grade cyberpunk subtext without compromising the readability of core learning material.

## Layout & Spacing

The layout operates on a standard 12-column responsive fluid grid anchored by clean margins and mathematical component density:

- **Desktop (1200px+):** 12 columns with `2.5rem` margins and `1.5rem` gutters. Content preserves strict horizontal alignment to simulate sleek command-center modularity.
- **Tablet (768px - 1199px):** 8 columns with `1.5rem` margins and `1rem` gutters. Multi-pane learning panels collapse secondary sidebars into contextual drawers.
- **Mobile (<768px):** 4 columns with `1rem` gutters and margins. Dense components stack vertically with edge-to-edge utility ribbons for quick navigation.
- **Spatial Rhythm:** Elements follow a strict 4px/8px incremental rhythm. Micro gaps (`space-xs`, `space-sm`) are reserved for metadata badges and micro-stats, while larger spacing (`space-lg`, `space-xl`) isolates discrete learning modules to maintain a minimalist composition.

## Elevation & Depth

Visual depth is communicated through smoked translucent layering and precise light leaks rather than traditional drop shadows:

- **Tonal Substrates:** Surface hierarchy relies on stacked semi-opaque obsidian panes:
  - Base: Solid `#0B101B`
  - Mid-layer (Cards, Drawers): `rgba(18, 25, 39, 0.75)` with `16px` backdrop-blur.
  - Floating Layers (Modals, Overlays, Menus): `rgba(24, 34, 54, 0.85)` with `24px` backdrop-blur.
- **Ghost Borders:** Low-contrast hairline borders (`1px solid rgba(255, 255, 255, 0.08)`) frame all surfaces, preventing dark surfaces from bleeding into the base canvas.
- **Glow Rings & Accent Lighting:** Elevation shifts (hover, focus, active progress) trigger localized luminous glow signatures:
  - Active Primary: `box-shadow: 0 0 20px rgba(0, 229, 255, 0.22), inset 0 0 0 1px #00E5FF;`
  - Active Secondary/Streak: `box-shadow: 0 0 20px rgba(255, 138, 0, 0.25), inset 0 0 0 1px #FF8A00;`
- **Zero Heavy Black Shadows:** Avoid muddy ambient black drop-shadows; depth is purely defined by contrast, blur diffusion, and directional luminous edges.

## Shapes

The design system adopts a balanced, crisp shape profile (`0.5rem` / `8px` default radius). This avoids the dated playfulness of bubbly pill forms and the harshness of raw brutalist rectangles.

- Small controls (chips, button inputs, tag badges) leverage `0.375rem` to `0.5rem`.
- Structural containers (modules, assignment cards, code editors) scale up to `rounded-lg` (`1rem`).
- Floating system sheets and modals use `rounded-xl` (`1.5rem`).
- Circular geometry (`rounded-full`) is strictly reserved for progress rings, profile avatars, and icon-only floating action triggers.

## Components

### Buttons
- **Primary:** Electric Cyan fill (`#00E5FF`) with dark obsidian text (`#0B101B`), font weight `600`. On hover, applies an outward cyan ambient glow (`0 0 16px rgba(0, 229, 255, 0.45)`).
- **Secondary:** Smoked obsidian surface (`rgba(255, 255, 255, 0.04)`) with crisp white text and a `1px` border (`rgba(255, 255, 255, 0.12)`). On hover, border tint transitions to `#00E5FF` with white text.
- **Destructive/Urgent:** Vivid Amber fill or border with glowing amber halo on focus.

### Chips & Badges
- Compact inline items using `JetBrains Mono` at `label-sm`.
- Translucent dark fills (`rgba(0, 229, 255, 0.08)`) bound by hairline borders in their respective accent color (`rgba(0, 229, 255, 0.3)`).
- Status chips (e.g., "LIVE LAB", "IN PROGRESS") include a continuous pulsing 6px neon dot indicator.

### Input Fields
- Obsidian input fields (`rgba(11, 16, 27, 0.8)`) with `1px` border (`rgba(255, 255, 255, 0.1)`), height `44px`, and text set in `Inter`.
- Focus state instantly triggers a crisp cyan border with an internal and external cyan glow ring (`0 0 0 1px #00E5FF, 0 0 12px rgba(0, 229, 255, 0.2)`).
- Placeholder text is muted cool slate (`#475569`).

### Checkboxes & Radio Buttons
- Squared elements with `4px` corner radii for checkboxes; circular geometry for radios.
- Smoked background with `1px` low-contrast border.
- Checked state transitions to a solid `#00E5FF` fill with an obsidian icon glyph and a subtle halo ring.

### Cards & Module Panels
- Assembled using frosted obsidian glass: background `rgba(18, 25, 39, 0.65)`, backdrop filter blur `16px`, hairline perimeter border `1px solid rgba(255, 255, 255, 0.06)`.
- Interactive course cards illuminate their top border with a 1px cyan-to-transparent gradient rule on hover.

### Specialized EdTech Components
- **Neon Progress Rings:** SVG-based circular meters utilizing `#00E5FF` over track rings of `#182236`, carrying a subtle drop-shadow glow filter.
- **Telemetry Streak Tracker:** Fire/streak badges styled with `#FF8A00` glowing halos, tracking module completion velocity with monospaced digit counters.
- **Embedded Code Slabs:** Monospaced dark code blocks featuring high-contrast syntax highlighting, neon line indicators for execution, and a faint frosted header toolbar.