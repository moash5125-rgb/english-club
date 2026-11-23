---
name: Sovereign Vernacular
colors:
  surface: '#041614'
  surface-dim: '#041614'
  surface-bright: '#2a3d39'
  surface-container-lowest: '#01110e'
  surface-container-low: '#0c1f1c'
  surface-container: '#102320'
  surface-container-high: '#1b2d2a'
  surface-container-highest: '#263835'
  on-surface: '#d2e7e2'
  on-surface-variant: '#d0c5b3'
  inverse-surface: '#d2e7e2'
  inverse-on-surface: '#213430'
  outline: '#998f7f'
  outline-variant: '#4d4638'
  surface-tint: '#e7c26f'
  primary: '#fdd681'
  on-primary: '#3f2e00'
  primary-container: '#dfba68'
  on-primary-container: '#634900'
  inverse-primary: '#765a10'
  secondary: '#abcec5'
  on-secondary: '#163630'
  secondary-container: '#2d4d46'
  on-secondary-container: '#9abcb3'
  tertiary: '#ffd57d'
  on-tertiary: '#402d00'
  tertiary-container: '#e2b961'
  on-tertiary-container: '#644900'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#ffdf9c'
  primary-fixed-dim: '#e7c26f'
  on-primary-fixed: '#251a00'
  on-primary-fixed-variant: '#5b4300'
  secondary-fixed: '#c7eae0'
  secondary-fixed-dim: '#abcec5'
  on-secondary-fixed: '#00201b'
  on-secondary-fixed-variant: '#2d4d46'
  tertiary-fixed: '#ffdf9f'
  tertiary-fixed-dim: '#ebc168'
  on-tertiary-fixed: '#261a00'
  on-tertiary-fixed-variant: '#5c4300'
  background: '#041614'
  on-background: '#d2e7e2'
  surface-variant: '#263835'
typography:
  display:
    fontFamily: Playfair Display
    fontSize: 40px
    fontWeight: '600'
    lineHeight: 48px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Playfair Display
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
    letterSpacing: -0.015em
  headline-md:
    fontFamily: Playfair Display
    fontSize: 24px
    fontWeight: '500'
    lineHeight: 32px
    letterSpacing: 0em
  headline-sm:
    fontFamily: Playfair Display
    fontSize: 20px
    fontWeight: '500'
    lineHeight: 28px
    letterSpacing: 0em
  title-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 24px
    letterSpacing: 0.01em
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
    letterSpacing: 0em
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.08em
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 10px
    fontWeight: '700'
    lineHeight: 14px
    letterSpacing: 0.12em
rounded:
  sm: 0.5rem
  DEFAULT: 1rem
  md: 1.5rem
  lg: 2rem
  xl: 3rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-sm: 0.75rem
  margin: 1.5rem
  margin-sm: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2.5rem
---

## Brand & Style

This design system establishes an ultra-exclusive, private-members-club atmosphere for high-caliber English language acquisition. Blending the gravitas of private wealth fintech with the bespoke craftsmanship of an aristocratic salon, the interface communicates prestige, absolute privacy, and academic pedigree.

The target audience consists of global executives, diplomats, and connoisseurs who demand discretion, uncompromising refinement, and an elevated sensory experience. The design style relies on **Dark Glassmorphic Luxury** characterized by:
- Deep obsidian and midnight-emerald cavernous fields.
- Frosted micro-textured surfaces with hairline metallic borders.
- Luminescent brushed-gold focal points that evoke brass instruments, horology, and vault craftsmanship.
- Deliberate typographic counterpoint between an editorial serif and high-precision geometric modernism.

## Colors

The palette is anchored in an opulent, low-key spectrum designed for OLED depth and nighttime immersion.

- **Background Palette**: Rooted in `#071A17` (Deep Obsidian Emerald), expanding radially into `#0E2F29` (Submerged Tourmaline). This prevents flat black voids while providing an organic, velvet undertone.
- **Precious Metals**: Primary and interactive elements utilize `#DFBA68` (Champagne Gold Luster), supported by `#C9A24D` (Burnished Gold) and shaded with `#9A762E` (Antique Bronze) for inset facets, bevels, and micro-dividers.
- **Accents & Radiance**: A subtle amber-gold radiance (`rgba(223, 186, 104, 0.15)`) creates ambient backlighting behind elevated credentials.
- **Surfaces & Overlays**: Dark emerald glass is achieved via layered alpha fills (`rgba(14, 47, 41, 0.45)` to `rgba(7, 26, 23, 0.75)`) layered over blur planes.
- **Text & Glyph Hierarchy**: High-contrast Champagne White (`#FBF8EE`) serves as the primary text, Muted Pearl (`#B8C4BF`) as secondary, and Deep Patina (`#5E736D`) for subtle micro-metadata.

## Typography

The typography unites the intellectual tradition of classical literature with the structural clarity of modern Swiss design:

- **Display & Headlines (`Playfair Display`)**: Used exclusively for brand statements, welcoming headers, and bespoke status counters. Characters must embrace classical serif proportions, featuring high vertical contrast and delicate terminals.
- **Body & Functional Labels (`Plus Jakarta Sans`)**: Delivers razor-sharp optical performance on small, high-density mobile screens. The geometric letterforms prevent eye fatigue during credential entry, terms reading, and secondary interactions.
- **Uppercase Kerning**: All micro-labels, toggles, and metadata tags must be uppercase with expanded letter-spacing (`0.08em` to `0.12em`) to echo high-end horological dial markings.

## Layout & Spacing

The interface embraces a focused mobile-first viewport structured with an architectural 4-column grid (expanding to 8 columns on foldables and tablets).

- **Margins**: Handheld devices preserve a rigid `1.5rem` (`24px`) safe margin from screen edges, scaling to `1rem` on narrow viewports (<360px).
- **Vertical Ryhthm**: Spaced across an 8-point baseline grid. High-hierarchy elements utilize generous `space-xl` breathing room to project composure and deliberate pacing, rejecting cramped layout patterns.
- **Safe Area Anchoring**: Critical interactive elements (primary CTA, biometric prompt) sit within the lower third thumb zone, anchored above the home indicator by `space-lg`.

## Elevation & Depth

Visual depth is achieved through optical light physics rather than blunt drop shadows:

- **Backdrop Blur & Translucency**: Glass layers utilize backdrop filters set between `16px` and `24px` saturation-boosted gaussian blur. Glass substrates use subtle vertical gradients from `rgba(20, 52, 45, 0.5)` to `rgba(7, 26, 23, 0.7)`.
- **Specular Hairlines**: Surfaces are defined by 1px top-to-bottom directional gradient borders. The top edge catches a champagne highlight (`rgba(223, 186, 104, 0.35)`), fading to `rgba(201, 162, 77, 0.08)` along the sides, and terminating in near-opacity at the bottom (`rgba(0, 0, 0, 0.2)`).
- **Internal Caustics & Glows**: Elevated state containers project a low-opacity amber/gold diffuse halo (`box-shadow: 0 0 32px -4px rgba(223, 186, 104, 0.12)`), simulating backlit crystal.

## Shapes

The design system employs **Pill-shaped (Level 3)** geometry to impart an ergonomic, pebble-like tactility that softens the technical nature of login flows.

- **Primary Actions & Toggles**: Fully radiused continuous pills (height-based 9999px / `rounded-xl`).
- **Input Fields & Display Cards**: Softened structural roundedness utilizing `rounded-lg` (`2rem` / `32px` on large cards, `1rem` / `16px` on nested inner modules) to maintain a tailored envelope shape.
- **Divider Accents**: Hairline micro-capsules and circular dot-delimiters in brushed metallic finish.

## Components

### Glowing Brushed-Gold Primary Button
- **Structure**: Continuous pill height of `56px`.
- **Background**: Multi-stop linear gradient across a 135-degree axis (`#DFBA68` at 0%, `#C9A24D` at 52%, `#9A762E` at 100%).
- **Finish**: An ultra-fine inset top highlight (`inset 0 1px 1px rgba(255, 255, 255, 0.4)`) and a soft gold bloom (`box-shadow: 0 8px 24px -2px rgba(201, 162, 77, 0.35), 0 0 12px 0 rgba(223, 186, 104, 0.2)`).
- **Typography**: Label text in bold uppercase `Plus Jakarta Sans`, letter-spaced `0.08em`, colored in deep obsidian `#04100E`.

### Frosted Dark Glassmorphic Input Fields
- **Background**: `rgba(9, 32, 27, 0.55)` with `20px` background blur.
- **Border**: 1px gradient stroke shifting from `#C9A24D` (30% opacity) at the top to `#0E2F29` (50% opacity) at the bottom.
- **States**: On focus, the border intensifies to `#DFBA68` (100% opacity) accompanied by an inner golden haze (`inset 0 0 12px rgba(223, 186, 104, 0.1)`).
- **Text & Placeholders**: Input text rendered in `#FBF8EE`; placeholder text in `#5E736D` with standard kerning.

### Elegant Pill Toggle (Membership / Authentication Selector)
- **Container**: Slim `44px` pill with recessed glass fill (`rgba(4, 16, 14, 0.6)`) and an antique bronze hairline perimeter.
- **Indicator**: Active choice slides a floating pill pane (`rgba(223, 186, 104, 0.15)`) bounded by a delicate 1px `#DFBA68` rim and a micro gold glow.
- **Typography**: Active option in `#DFBA68`; inactive options in `#B8C4BF`.

### Biometric Vault Key (Alternative Login)
- **Form**: Circular `56px` frosted disc paired with a fine gold hairline border.
- **Iconography**: FaceID or fingerprint glyph stroked in `#DFBA68` with subtle pulse animation when awaiting authorization.

### Login Container Card
- **Structure**: Frosted floating monolithic panel framing the entry form.
- **Backdrop**: Layered radial gradient (`rgba(14, 47, 41, 0.65)` to `rgba(7, 26, 23, 0.85)`), saturated blur of `24px`, bound by a bespoke multi-layer metallic bevel.