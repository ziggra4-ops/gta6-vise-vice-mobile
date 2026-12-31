# Vice Mobile — Multi-Smartphone Store, Cases & Custom UI

![Vice Mobile Cover](cover.jpg)

**Author:** Ziggra4 (`ziggra4-ops`)  
**Version:** `1.5`  
**Platform:** GTA VI (build `1.0.2.1`) · **VISE** (`v1.2.2+` recommended, `vise-textures.asi`)  
**Type:** Multi-Smartphone 3D Models, PBR Textures, Silicone Cases, NPC Phones, Minigame & Storefront Simulation Mod

---

## Preview

| HTC One M7 — In-Hand (`I18` Bezels & Pure Glass) | HTC One M7 — Rear (`beatsaudio` & Sapphire Lens) | Pixel 8 Pro — 3D Recessed Visor |
|---|---|---|
| ![HTC One M7 In-Hand](screenshots/01_hand_htc_m7.jpg) | ![HTC One M7 Rear](screenshots/02_store_htc_m7.jpg) | ![Pixel 8 Pro Rear](screenshots/03_store_pixel8pro.jpg) |

| Galaxy S23 Ultra — 3D 5-Camera Array | iPhone 7 Plus — 3D Dual 12MP | 15 Silicone Cases — `[Q/E] Cases` Tab |
|---|---|---|
| ![Galaxy S23 Ultra Rear](screenshots/04_store_s23_ultra.jpg) | ![iPhone 7 Plus Rear](screenshots/05_store_iphone7p.jpg) | ![Silicone Cases Storefront](screenshots/06_store_cases.jpg) |

| Vise Duck Minigame (16:9 + Top Score Bar) | Map Integration (12 Stores + Filter Row) |
|---|---|
| ![Vise Duck Minigame](screenshots/07_vise_duck.jpg) | ![Vice Mobile Map Icons](screenshots/08_map_icons.jpg) |

---

## Overview

**Vice Mobile** replaces GTA VI's single stock phone with a full **multi-smartphone ecosystem**, an **isolated first-person 3D storefront simulation**, **15 soft-touch silicone cases** for the iPhone 7 Plus, **real 3D recessed parallax rear cameras**, **custom OS bottom docks**, the built-in **Vise Duck** arcade minigame, and **diverse smartphones carried by Vice City NPCs**.

Walk into any of the **12 electronics & pawn shops**, hold **`R`** beside the headphones display, inspect phones and cases from every angle in real 3D, buy them with in-game cash, and hot-swap them **instantly with no restart required**.

---

## Included Smartphones

| Model | Finish | Price | Screen, Body & Cameras | UI / Dock |
|---|---|---|---|---|
| **Apple iPhone 7 Plus** | Silver | **Free (Default)** | 5.5" Retina HD · Ceramic-white bezel, Touch ID ring, FaceTime HD cam, **3D Dual 12MP Wide + Telephoto** behind sapphire glass, U-shaped antenna bands, Apple logo, **15 silicone cases** | Live stock screen + **iOS Style** labels (`Apple Pay`, `iMessage`) |
| **Samsung Galaxy S23 Ultra** | Burgundy Titanium | **$1,199** | 6.8" 19.0:9 AMOLED · **3D 5-module recessed rear camera array**, matte burgundy glass with Samsung logo & decals | **One UI 7** dual-RT dock (weather, bank/cash balance, HP/armor/pulse ring, nav bar) + **87 One UI themed textures** |
| **Google Pixel 8 Pro** | Obsidian Black | **$999** | 6.7" Super Actua OLED · Signature horizontal polished aluminum visor with **3D recessed 5x Periscope, UW & Main lenses**, temp sensor & flash, `G` logo | **Pixel UI / Material You** expressive pebble, scallop & clover widgets + seamless extended wallpapers |
| **HTC One M7** *(NEW in v1.5)* | Silver | **$599** | 4.7" Super LCD3 · Clean original unibody aluminum chassis, natural BoomSound grilles, `< htc ⌂` capacitive chin, **`beatsaudio`** rear logo, **pure physical dielectric glass** (zero fake diagonal streaks), UltraPixel camera + LED flash | Live stock screen + Android / One UI labels |

> **Ready Catalog Slots:** `iPhone 18 Pro (Slot)` and `Galaxy Z Flip (Slot)` remain listed as `SOON` placeholders for future updates.

---

## What's New in `v1.5`

### Added
- **HTC One M7 (`Silver`, $599):** Brand-new 3D smartphone with custom PBR textures (`BaseColor`, `Normal`, `ORM`), natural aluminum BoomSound grilles, clean `< htc ⌂` chin bezel framing full clock & weather, `beatsaudio` rear emblem, and **pure physical dielectric glass** that reflects the real GTA VI world with no painted diagonal streaks.
- **Real 3D Recessed Parallax Rear Cameras:** Upgraded **Galaxy S23 Ultra**, **Pixel 8 Pro**, and **iPhone 7 Plus** with smooth shared-vertex parabolic optical bowls, matte-black inner lens barrels, periscope prism tunnels, and flush sapphire glass covers.
- **15 Soft-Touch Silicone Cases (iPhone 7 Plus Exclusive):** 7 classic solid colors + 8 abstract/gradient art designs (`Midnight Black`, `Chalk White`, `Product RED`, `Ocean Blue`, `Sage Green`, `Flamingo Pink`, `Sunshine Yellow`, `Vice Sunset`, `Cyber Waves`, `Liquid Marble`, `Pastel Aurora`, `Retro Memphis`, `Electric Acid`, `Terracotta Boho`, `Ocean Ripples`) selectable directly inside the new **`[Q / E] → Cases`** tab with live 3D spin preview (cases automatically disabled for all other phones).
- **Diverse Vice City NPC Smartphones (`01a..07a`):** All 7 common NPC phone props now use real Vice Mobile 3D models & cases natively (zero Luau overhead or entity scanning!):
  - `prop_am_smartphone_01a.zft` → Galaxy S23 Ultra (Burgundy)
  - `prop_am_smartphone_02a.zft` → Pixel 8 Pro (Obsidian Black)
  - `prop_am_smartphone_03a.zft` → iPhone 7 Plus (Silver)
  - `prop_am_smartphone_04a.zft` → HTC One M7 (Silver)
  - `prop_am_smartphone_05a.zft` → iPhone 7 Plus + Case `#03` (Product RED)
  - `prop_am_smartphone_06a.zft` → iPhone 7 Plus + Case `#08` (Vice Sunset)
  - `prop_am_smartphone_07a.zft` → iPhone 7 Plus + Case `#11` (Pastel Aurora)
- **Vise Duck Minigame:** Built-in Vice City–themed Flappy Bird arcade game right inside the phone — 16:9 layout, multi-frame wing-flap duck animation, seamless ocean continuation on dual-RT phones with live top score bar, INI persistent high score, 8-bit synthwave chiptune theme + SFX, full input isolation while playing, and localized text.

### Fixed
- **Collision & Map-Clipping Fix (Issue `#1`):** Added bidirectional `ENTITY::SET_ENTITY_NO_COLLISION_ENTITY` on attached phones, silicone cases, and dual-RT screen overlays, plus a `+0.05 m` Z-lift when restoring player collision after exiting the shop.
- **Double Burgundy S23 Ultra Fix:** `S23Deck` now spawns a dedicated `prop_am_smartphone_01a_prologue.zft` screen-only overlay instead of `prop_am_smartphone_01a`, eliminating overlapping phone bodies behind S23 Ultra and Pixel 8 Pro.
- **HTC One M7 Transparent Screen Fix:** Added a standalone unshared obsidian-black screen backing (`Y = +0.50 mm`, behind the live screen plane) so the 3D shop preview renders a solid black Super LCD3 display with no see-through hole, while keeping the `< htc ⌂` chin 100% flat and unwarped.
- **Bare Floating Screen Flash & Camera Mode Fix:** Equipped phones/cases stay pinned in streaming memory (preventing bare-screen flashes on draw/stow), and hiding is debounced to active camera mode only (`p_st == 13` / `_IS_CELL_CAM_ACTIVE`).
- **VISE `1.2.2` Compatibility:** All 6 `.luau` scripts pass the `VISE 1.2.2` validator with `0 error(s), 0 warning(s)`. Updating to **VISE `1.2.2+`** raises the `.dgtex` cap from `1 GiB` to `2 GiB` and enables early texture hooking for much more reliable startup textures.

---

## Known Issues

1. **Some NPCs may still hold a bare screen (`prop_am_smartphone_01a_case_01a`):** A small subset of NPCs spawn with the exact same `case_01a` prop that the player holds. Because GTA VI `1.0.2.1` lacks `ENTITY::SET_ENTITY_ALPHA` and `ENTITY::SET_ENTITY_VISIBLE(parent, false)` also hides attached child objects, `prop_am_smartphone_01a_case_01a.zft` must remain screen-only to avoid a second phone sticking out behind the player's equipped device.
2. **Gray/untextured phone on very first launch (older VISE):** On first install (especially on VISE `< 1.2.2` or large texture packs near `1 GiB`), custom textures may occasionally fail to load until you restart the game once. After restarting, textures load consistently — updating to **VISE `1.2.2+`** is strongly recommended.
3. **Playing as Jason without a case (`01a`):** Because `prop_am_smartphone_01a.zft` now carries the NPC Galaxy S23 Ultra chassis, if you switch to a character holding bare `01a` (instead of `case_01a`), that Burgundy chassis can peek out behind other models. Equipping a phone case slot (using `case_01a`) keeps all 4 models clean.
4. **Silicone cases use Vice Mobile's own menu:** Cases are selected in `[R] → [Q / E] → Cases` (iPhone 7 Plus only). GTA VI's native case shop keeps its tint index stuck on one preset and is intentionally replaced by the custom 3D tab.
5. **Minor angle/lighting nuances:** Under direct sunlight some silicone cases may show a slightly satin sheen; extreme camera tilt on HTC One M7 may show slight edge parallax due to the fixed stock screen plane.

---

## Controls

### Storefront Preview
| Action | Keyboard / Mouse | Controller |
|---|---|---|
| Open Smartphone Store *(hold inside shop)* | Hold **`R`** | Hold prompt button |
| Switch tab (`Phones` / `Cases`) | **`Q` / `E`** | — |
| Switch phone / case | **`W` / `S`** | **`D-Pad`** |
| Rotate phone 360° freely | **`Mouse`** *(move)* | **`LB` / `RB`** |
| Toggle auto-spin | **`T`** | — |
| Buy / Equip phone or case | **`Enter`** | **`A` / Cross** |
| Exit storefront | **`Esc`** | **`B` / Circle** |

### Vise Duck Minigame
| Action | Key |
|---|---|
| Flap / Jump | **`Space`** / **`W`** |
| Back / Menu | **`Ctrl`** |

### In-Hand Extra
| Action | Key |
|---|---|
| Cycle bottom wallpaper continuation *(S23 Ultra / Pixel 8 Pro)* | **`Alt + W`** |

---

## Shop Locations (12 Stores)

1. **Electric Boulevard** *(Electronics)* — `-383.68, 1560.87, 3.05`
2. **Cell Phone Zone** *(Electronics)* — `-734.93, 893.53, 3.57`
3. **Easy Electronics** *(Electronics)* — `1835.70, 1204.90, 4.56`
4. **Gadget Jim's Electronics** *(Electronics)* — `-2841.56, 769.44, 3.79`
5. **Vice City Pawn** *(Pawn Shop)* — `-663.22, 1170.38, 3.96`
6. **Pawn Stash** *(Pawn Shop)* — `-621.95, 1661.56, 3.19`
7. **Bayfront Tech** *(Electronics)* — `-772.95, -279.77, 3.06`
8. **Downtown Mobile** *(Electronics)* — `-857.59, 102.10, 2.94`
9. **Metro Wireless** *(Electronics)* — `-1244.22, 286.25, 0.94`
10. **Ocean Drive Tech** *(Electronics)* — `1774.55, 905.89, 4.16`
11. **Palm Coast Mobile** *(Electronics)* — `1572.73, 522.46, 3.45`
12. **Northside Electronics** *(Electronics)* — `-1314.02, 2904.19, 11.36`

---

## Requirements

- **GTA VI** (PC build `1.0.2.1`)
- **VISE** (`v1.2.2+` strongly recommended) with Luau scripting enabled and `vise-textures.asi` installed

---

## Installation

### Recommended: Automatic Installer (VISE-style)
1. **Close the game completely** before installing or updating.
2. Download and extract **`ViceMobile-v1.5.zip`** to any temporary folder.
3. Run **`Install-ViceMobile.cmd`**.
4. Choose **`[1] Install / Update Vice Mobile`** (or **`[2] Uninstall Vice Mobile`**).
5. **Drag & drop** your GTA VI / VISE launcher folder (the folder containing `.exe`, `vise_core.dll` / `ViceHook.dll`, `mods\`, and `scripts\`) into the window and press **`Enter`**.
   - Any existing files that are actually overwritten — plus any conflicting `mods\stream\real-iphone\prop_am_smartphone_*.zft` files — are **automatically backed up** to `mods\.vice_mobile_backup\` (nothing is backed up if no files are replaced).
   - Running **Uninstall** removes all Vice Mobile files and **restores every backed-up original file** automatically.

### Manual Installation
1. **Close the game completely** before installing or updating.
2. **Remove any older conflicting `real-iphone` smartphone `.zft` files** if you already have another phone chassis mod installed in `mods/stream/` (so only one copy of `prop_am_smartphone_*.zft` is active).
3. Download **`ViceMobile-v1.5.zip`** from the **Releases** page (or clone this repository).
4. Copy the **`scripts`** and **`mods`** folders into your GTA VI / VISE root directory (e.g. `D:\vodka-continued-win64\`), merging folders if prompted:
   ```text
   <GTA VI folder>\
   ├── scripts\
   │   ├── phone_shop.luau
   │   ├── phone_shop_icon_glyph.png
   │   ├── lib\
   │   │   ├── ober_glyphs.luau
   │   │   ├── phone_catalog.luau
   │   │   ├── phone_preview.luau
   │   │   ├── phone_shop_i18n.luau
   │   │   ├── s23_deck.luau
   │   │   └── vise_duck.luau
   │   └── media\                (UI shapes, extended wallpapers, Vise Duck assets)
   └── mods\
       ├── stream\
       │   ├── addon\            (s23_ultra, pixel_8_pro, iphone_7_plus, htc_m7, ip7p_case_01..15)
       │   └── vice_mobile\      (prop_am_smartphone_01a..07a, _case_01a, _prologue .zft)
       └── textures\
           ├── phone_shop\       (38 PBR .dgtex files)
           └── s23_oneui\        (One UI 7 themed textures)
   ```
5. **Important:** On first launch after installing or updating, textures may occasionally fail to load for unknown streaming reasons — **simply restart the game once and everything loads consistently every time after.**

---

## Planned Updates

- **More Smartphones:** **iPhone 18 Pro**, **Galaxy Z Flip**, and additional community-requested models (modular `phone_catalog.luau`).
- **More Accessories:** Additional case packs (including cases for other phone models), lens frames, screen protectors, and phone charms.
- **Shop Display Cases:** Placing Vice Mobile models on the physical display stands (`Prop_Am_Smartphone_Disp_01a..09a`).
- **Expanded Localization:** Full 13-language coverage across upcoming apps & minigames.
