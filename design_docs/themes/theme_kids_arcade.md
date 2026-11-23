---
name: Whimsical Cosmic Arcade
colors:
  surface: '#050c3f'
  surface-dim: '#050c3f'
  surface-bright: '#2e3566'
  surface-container-lowest: '#01063b'
  surface-container-low: '#0f1647'
  surface-container: '#131a4b'
  surface-container-high: '#1f2556'
  surface-container-highest: '#2a3062'
  on-surface: '#dfe0ff'
  on-surface-variant: '#d5c4ab'
  inverse-surface: '#dfe0ff'
  inverse-on-surface: '#252c5d'
  outline: '#9e8f78'
  outline-variant: '#514532'
  surface-tint: '#ffba20'
  primary: '#ffdca1'
  on-primary: '#412d00'
  primary-container: '#ffb800'
  on-primary-container: '#6b4c00'
  inverse-primary: '#7c5800'
  secondary: '#43ffbb'
  on-secondary: '#003825'
  secondary-container: '#00e2a0'
  on-secondary-container: '#005f41'
  tertiary: '#f2d7ff'
  on-tertiary: '#4d007a'
  tertiary-container: '#e1b3ff'
  on-tertiary-container: '#7d00c2'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#ffdea8'
  primary-fixed-dim: '#ffba20'
  on-primary-fixed: '#271900'
  on-primary-fixed-variant: '#5e4200'
  secondary-fixed: '#43ffbb'
  secondary-fixed-dim: '#00e2a0'
  on-secondary-fixed: '#002114'
  on-secondary-fixed-variant: '#005138'
  tertiary-fixed: '#f3daff'
  tertiary-fixed-dim: '#e2b6ff'
  on-tertiary-fixed: '#2f004d'
  on-tertiary-fixed-variant: '#6d00ab'
  background: '#050c3f'
  on-background: '#dfe0ff'
  surface-variant: '#2a3062'
typography:
  headline-xl:
    fontFamily: Plus Jakarta Sans
    fontSize: 48px
    fontWeight: '800'
    lineHeight: 56px
  headline-xl-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '800'
    lineHeight: 40px
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 36px
    fontWeight: '800'
    lineHeight: 44px
  headline-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 26px
    fontWeight: '800'
    lineHeight: 32px
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 32px
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 20px
    fontWeight: '700'
    lineHeight: 28px
  body-lg:
    fontFamily: Nunito Sans
    fontSize: 18px
    fontWeight: '700'
    lineHeight: 26px
  body-md:
    fontFamily: Nunito Sans
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 24px
  body-sm:
    fontFamily: Nunito Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
  label-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '800'
    lineHeight: 20px
  label-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '800'
    lineHeight: 18px
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '800'
    lineHeight: 16px
rounded:
  sm: 0.5rem
  DEFAULT: 1rem
  md: 1.5rem
  lg: 2rem
  xl: 3rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-tablet: 1.5rem
  gutter-desktop: 2rem
  margin: 1rem
  margin-tablet: 2rem
  margin-desktop: 3rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2.5rem
---

## Brand & Style

This design system targets young language learners (ages 4–10) and their parents. It creates an encouraging, magical playground where English acquisition feels like an interplanetary arcade quest rather than homework. The emotional response is pure delight, high agency, and curiosity without frustration or cognitive overload.

The aesthetic fuses **Playful Tactile Skeuomorphism** with **Chunky 3D Cartoon Toy Design**:
- Surfaces resemble smooth, squishable vinyl and polished acrylic resin toys.
- Interactive controls feel clicky, extruded, and physical—inviting immediate touch exploration.
- The universe is anchored in an immersive deep indigo celestial night sky, allowing vibrant candy-colored rewards, characters, and vocabulary badges to pop with vivid contrast.

## Colors

The palette revolves around high-luminance, high-saturation accents against an infinite night sky. 

- **Primary (`#FFB800` Amber Gold):** The beacon color for primary actions, stars, experience points, and progression milestones.
- **Secondary (`#00E5A3` Mint Green):** The validation color for correct answers, audio playbacks, streak counters, and positive feedback loops.
- **Tertiary (`#B54DFF` Candy Purple):** Discovery hubs, magical quest portals, bonus levels, and special inventory items.
- **Neutral (`#12194A` Deep Indigo Night):** Serves as the canvas foundation, blending seamlessly down to `#1D2B7B` via vertical gradients to replicate a soft celestial twilight.
- **Supporting Accents:**
  - Sky Blue (`#2AD4FF`): Listening prompts, helper tooltips, audio wave indicators.
  - Neon Lime (`#76FF03`): Super-streaks, high-speed multipliers, and instant-completion celebratory FX.

Surfaces use layered tints of indigo (`rgba(255, 255, 255, 0.08)` to `rgba(255, 255, 255, 0.16)`) to preserve nocturnal immersion while keeping touch targets readable.

## Typography

Typography prioritizes legibility, warm curved terminals, and open counters suited for emerging readers.

- **Headlines & Interactive Labels:** **Plus Jakarta Sans** in heavy weights (Bold `700`, ExtraBold `800`). Its geometric foundations paired with friendly, curved letterforms keep instructions punchy, confident, and joyful.
- **Body & Phonics Instruction:** **Nunito Sans** in semi-bold and bold (`600`, `700`). Its rounded terminals emulate friendly handwriting while maintaining strictly clear distinctions between letters like lowercase `l`, uppercase `I`, and digit `1`.
- **Text Readability:** Avoid all thin and regular font weights. On deeply saturated backgrounds, child eye movement requires extra stroke weight and increased line height to absorb phonetic spelling comfortably.

## Layout & Spacing

The layout operates on an adaptable fluid grid with oversized, child-safe touch zones.

- **Rhythm & Grid:** 
  - **Mobile (<768px):** Single-column layout with 4-column sub-grids for multiple-choice tiles, 16px margins, and 16px gutters. Minimal target height for any touchpoint is 56px.
  - **Tablet (768px–1024px):** 8-column layout with split-screen split tasks (mascot/visual narrative on the left, interaction board on the right) with 24px gutters and 32px margins.
  - **Desktop/Web (>1024px):** Centered max-width container (1080px) on 12 columns to prevent hyper-wide horizontal scanning, anchored by prominent side quest sidebars.
- **Dynamic Breathing Room:** Generous vertical spacing (`space-xl`) isolates challenge stages so early learners focus on one phonics or word challenge at a time.

## Elevation & Depth

Depth is tactile, physical, and toy-like. Rather than fuzzy, realistic drop shadows, the system employs **3D extruded baseline shadows**, **top edge gloss highlights**, and **luminous neon ambient glows**.

1. **The 3D Extrusion (Chunky Shadow):**
   - Interactive elements feature a solid base drop of 4px to 8px in a darker shade of the surface color (e.g., `#CC9300` underneath `#FFB800`).
   - When pressed, the element translates down vertically by the exact extrusion distance (`translateY(4px)` or `translateY(6px)`), flattening the extrusion to create a satisfying mechanical button click.
2. **Gloss Specular Highlights:**
   - Pill and card headers use a subtle internal top border highlight (`box-shadow: inset 0 2px 0 rgba(255, 255, 255, 0.45)`) that mimics light glinting off molded plastic or jelly candy.
3. **Cosmic Ambient Glows:**
   - Active, unlocked, or winning elements emit soft neon halos: `0 8px 24px rgba(0, 229, 163, 0.45)` for green success states or `0 8px 24px rgba(255, 184, 0, 0.45)` for star rewards.

## Shapes

Shapes are bubbly, hyper-rounded, and organic. Sharp corners and harsh right angles are completely excluded to convey safety and warmth.

- **Base Radius (Pill & Ultra-Round):** Micro-actions, badge chips, and buttons use full pill rounding (`roundedness: 3` / `9999px`). 
- **Cards & Modals:** Containers use extra-large radii (24px to 32px) with plump silhouettes.
- **Visual Punches:** Character dialog bubbles, challenge flashcards, and sound triggers use soft asymmetrical curvature (e.g., top-left corner pinched at 16px while others remain 32px) to signify whimsical conversation and dynamic play.

## Components

### 3D Chunky Action Buttons
- **Structure:** Pill-shaped (`rounded-full`), min-height 56px, bold all-caps labels.
- **Styles:**
  - *Primary (Yellow):* `#FFB800` surface, `#CC9300` 5px bottom extrusion border, white text with dark outline (`text-shadow`), top inner specular highlight (`inset 0 2px 0 rgba(255,255,255,0.6)`).
  - *Success (Mint):* `#00E5A3` surface, `#00B37E` bottom extrusion border.
  - *Magic/Portal (Purple):* `#B54DFF` surface, `#8E24D9` bottom extrusion border.
- **Interactions:** On `:active`, remove bottom border offset and apply `transform: translateY(5px)` with an accompanying click pop sound effect.

### Challenge Cards & Word Tiles
- **Structure:** Rounded container (24px radius), dual-layered with a 4px dark indigo rim.
- **Default State:** Translucent deep blue surface (`rgba(255, 255, 255, 0.08)`) with a 2px stroke of `rgba(255, 255, 255, 0.15)`.
- **Selected State:** Shifts to sky blue border with bright sky blue fill, slight scale bounce (`scale: 1.04`), and 4px 3D bottom extrusion.
- **Answer Validation:**
  - *Correct:* Flashes Mint Green (`#00E5A3`), pops star particles.
  - *Incorrect:* Gentle cartoon wobble animation, shifts border to soft coral candy (`#FF5252`), extrusion remains tactile to encourage trying again.

### Phonics Audio Chips & Pills
- Compact pill containers with an icon slot for a speakerphone or phonetic pronunciation symbol.
- Background uses Candy Purple or Sky Blue with high-contrast white typography.
- Tap triggers an animated sound-wave expansion ring emanating from the chip's perimeter.

### Checkboxes & Toggle Bubbles
- Replace conventional flat boxes with 36px circular bubbles.
- Unchecked: Translucent pill well with an indented inner shadow.
- Checked: Snaps with a bouncy spring animation into a 3D yellow star or green checkmark featuring specular gloss.

### Vocabulary Badges & Star Progress Trackers
- Rounded capsule badges holding an SVG mascot icon, level badge, and numeric count.
- Glowing border rings that fill cyclically with neon lime gradient as lessons are completed.
- Floating physics for earned badges, rocking subtly on hover or tap.