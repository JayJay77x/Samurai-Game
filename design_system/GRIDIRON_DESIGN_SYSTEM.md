# Gridiron Football — Shared UI Design System (v1)

Canonical visual design system for all Gridiron Football screens (**Home**, **Build Creator / Ratings**, **MyPlayer**, **Physical Store**, **Robux Shop**, **Season Pass**, **Settings**, **Modals**, and **HUD**).

- **Figma target**: `https://www.figma.com/design/llmHn7M10MHuhSlRi2r7xY/?node-id=5-2` (Starter-plan MCP tool call limit + View seat currently block remote writes; import `design_system/tokens.json` once upgraded).
- **Roblox runtime source of truth**: `StarterGui.GridironUI.GridironUIModules.DesignTokens` (installed by `f17_hub/00_design_tokens.luau`). Every screen chunk should `require(mods:WaitForChild("DesignTokens"))`.

---

## 1. Color Tokens

### Core Surfaces & Backgrounds
| Token | Hex | Transparency | Usage |
|---|---|---|---|
| `bg.canvas` | `#070A10` | `0.00` | Deepest backdrop / scrim base |
| `bg.charcoal` | `#0B0F17` | `0.08` | Primary translucent dark panels (`ActiveBuildCard`, `ContextPanel`, modals) |
| `bg.graphite` | `#121824` | `0.14` | Secondary surfaces, inactive pills, attribute rows, inputs |
| `bg.elevated` | `#182030` | `0.10` | Raised cards, badges, hover states, secondary buttons |
| `bg.scrim` | `#050811` | `0.04–0.96` | Card bottom readability gradient & stage vignette |

### Brand & Semantic Accents (Strict Discipline)
| Token | Hex | Usage |
|---|---|---|
| `accent.green` | `#22C55E` | **Primary action, active selection, completed step, progression, confirmation** (`PLAY`, `Next`, completed step badges) |
| `accent.greenBright` | `#4ADE80` | Green gradient highlight / active bar edge |
| `accent.greenDeep` | `#16A34A` | Green gradient base |
| `accent.greenInk` | `#052E16` | Dark ink on green buttons |
| `accent.gold` | `#FACC15` | **Currency, points left, OVR ratings, premium rewards, special content** (`Daily Rewards`, `OVR`, `Points Left`, `MAX`, `GD` crest) |
| `accent.goldBright` | `#FEF08A` | Gold highlight stroke / crest top |
| `accent.goldAmber` | `#D97706` | Gold gradient base |
| `accent.goldWash` | `#2A220A` | Contextual gold callout fill (e.g. `WHY IS 95 THE MAX?`) |
| `accent.red` | `#E11D48` | **Sparingly: Back navigation & destructive/important secondary actions** |
| `accent.redBorder` | `#FDA4AF` | Subtle red button rim |

### Text & Borders
| Token | Hex | Usage |
|---|---|---|
| `text.primary` | `#FFFFFF` | Headings, active values, primary labels |
| `text.secondary` | `#E2E8F0` | Body copy, inactive button labels |
| `text.muted` | `#94A3B8` | Descriptions, subtitles, metadata |
| `text.subtle` | `#64748B` | Captions, disabled states |
| `text.dark` | `#090D16` | Ink on white or gold pills/buttons |
| `border.subtle` | `#263145` | Default 1px panel/row hairline |
| `border.strong` | `#334155` | Elevated panel & divider stroke |
| `border.active` | `#FFFFFF` | Active card focus (`2px`) & active step/row (`1.5–2px`) |

### Gameplay Category Accents (Consistent Across Ratings & Badges)
| Category | Token | Hex |
|---|---|---|
| Athletics | `category.athletics` | `#A855F7` |
| Passing | `category.passing` | `#3B82F6` |
| Receiving | `category.receiving` | `#22C55E` |
| Ball Carrier | `category.ballCarrier` | `#F97316` |
| Defense | `category.defense` | `#EF4444` |

---

## 2. Typography Scale

All headings and hero numerals use athletic sports display typography (`GothamBlack`, uppercase, italic via `RichText = true` + `<i>...</i>`). Body and descriptions use clean modern sans (`GothamMedium`).

| Style | Font | Size (Desktop / Mobile) | Case / Treatment | Usage |
|---|---|---|---|---|
| `display.brand` | `GothamBlack` | `23 / 21` | `UPPERCASE` italic | `GRIDIRON` wordmark |
| `display.pageTitle` | `GothamBlack` | `22 / hidden` | `UPPERCASE` italic | `WHAT ARE WE PLAYING?`, `SPEND YOUR POINTS` |
| `display.cardTitle` | `GothamBlack` | `23 / 19` | `UPPERCASE` italic | `PLAY NOW`, `MYPLAYER`, `STORE`, `SEASON PASS` |
| `display.statHero` | `GothamBlack` | `26–28` | Italic numerals | `1100`, `60`, `79` OVR / Ratings |
| `heading.section` | `GothamBlack` | `18 / 16` | `UPPERCASE` italic | `CREATE YOUR BUILD`, `CATCHING`, `CARRYING` |
| `label.nav` | `GothamBlack` | `11 / 10` | `UPPERCASE` | Top nav pills & step pills |
| `label.pill` | `GothamBlack` | `9` | `UPPERCASE` | Status pills (`LIVE · PLAY NOW`, `TIER 1 / 50`) |
| `label.button` | `GothamBlack` | `12 / 11` | Title / Uppercase | `PLAY`, `Switch`, `Next`, `Back`, `Daily Rewards` |
| `body.default` | `GothamMedium` | `11–12 / 10` | Sentence case | Card subtitles, attribute descriptions |
| `body.meta` | `GothamBold` | `10` | `UPPERCASE` | `ROOKIE · 0 REP`, `NEW PLAYER · NO BUILD`, `MAX 95` |

---

## 3. Surfaces, Radii & Spacing

Avoid giant uniform rounded rectangles; match radius to hierarchy:
- `radius.sm = 10` — crests, small badges, inner callout boxes
- `radius.md = 14` — attribute rows, locker bays, compact info panels
- `radius.lg = 18` — hero navigation cards, main side panels, `ActiveBuildCard`, modals
- `radius.pill = 999` (or `height / 2`) — nav tabs, status pills, action buttons, OVR circle, avatar

Strokes always use `Enum.ApplyStrokeMode.Border` (never outline text):
- Default panel/card hairline: `1.1px`, `#263145` or `#FFFFFF` at `0.78–0.84` transparency
- Active focus card (`PLAY NOW` / selected rating row): `2.0px`, `#FFFFFF` at `0.04` transparency
- Pill accent stroke: `1.15px`, accent hex at `0.25` transparency

Spacing scale: `4 / 8 / 12 / 16 / 18 / 24 / 32` (`pad = 32` desktop, `16` portrait mobile).

---

## 4. Shared Component Contracts (For All Screen Owners)

1. **Header (`Header`)**: Top-left brand crest + wordmark + page title/subtitle; top-right currency pills + gold-ringed `ProfileChip`. On portrait (`vp.X < vp.Y`), hide divider/page title/subtitle so brand + currency + profile never collide.
2. **Primary Nav / Step Bar (`NavBar` / `StepBar`)**: Horizontal pill row (`ScrollingFrame` with `AutomaticCanvasSize = X` for safety). Active = `#FFFFFF` fill + `#090D16` ink; completed step = `#22C55E` dot/badge; inactive = `#0E1420` (`0.14` transparency) + `#263145` border.
3. **Hero Visual Card (`PlayNowCard`, etc.)**: 3-stop dark-tinted gradient backdrop + dedicated artwork layer + 4-stop bottom readability scrim + top-left status pill (6px accent dot) + bottom-left italic `Title` & wrapped `Sub` + optional bottom-right green pill CTA.
4. **Attribute Row (Ratings)**: `#121824` translucent surface (`radius.md`), active row gets subtle category-color left wash + `2px #FFFFFF` border, horizontal progress bar in category accent color, italic current numeral + gold `MAX` value, circular `-` / `+` buttons.
5. **Contextual Info Panel (Ratings / Store)**: `#0B0F17` (`0.08` transparency, `radius.lg`, `#334155` border), category kicker, bold italic title, description, `#2A220A` gold callout box (`radius.sm`), and badge/effect rows.
6. **Bottom Action Bar (`BottomBar`)**: Left utility pills (`Update Logs`, gold `Daily Rewards`, `Codes`; or `Auto Spend`, `Reset` in Creator), center/right red `Back` (`#E11D48`), and green `Next` (`#22C55E`) where applicable.

---

## 5. Motion & Responsive Rules

- **Restrained transitions**: `TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)` for hover border/scale (`1.018` max on hero cards), tab transitions, and progress bar fills. No bouncy springs or distracting loops.
- **Responsive targets**: Desktop `1280x720`–`1920x1080` (`scale = clamp(min(vp.X/1280, vp.Y/720), 0.56, 1.12)`) and Portrait Mobile `390x844` (`scale = clamp(vp.X/540, 0.42, 0.92)`), inverse-scaled `Root` (`1/s`) with `GuiService:GetGuiInset().Y` top clearance and live 3D character unobstructed.
