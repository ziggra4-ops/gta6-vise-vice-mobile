# Vice Mobile — Multi-Smartphone Store & Custom UI

![Vice Mobile Cover](cover.jpg)

**Author:** Ziggra4 (`ziggra4-ops`)  
**Version:** `1.0.1`  
**Platform:** GTA VI (build `1.0.2.1`) · **VISE** (`v1.2.1+` with `vise-textures.asi`)  
**Type:** Multi-Smartphone 3D Models, PBR Textures & Isolated Storefront Simulation Mod

---

## Preview

| iPhone 7 Plus (Silver) — Storefront | Galaxy S23 Ultra (Burgundy) — Storefront | Pixel 8 Pro (Obsidian) — Storefront |
|---|---|---|
| ![iPhone 7 Plus Storefront](screenshots/01_store_iphone7p.jpg) | ![Galaxy S23 Ultra Storefront](screenshots/02_store_s23_ultra.jpg) | ![Pixel 8 Pro Storefront](screenshots/03_store_pixel8pro.jpg) |

| Pixel 8 Pro — Material You Dock | Galaxy S23 Ultra — One UI 7 Dock | iPhone 7 Plus — White Glass & iOS Style |
|---|---|---|
| ![Pixel 8 Pro In-Hand](screenshots/04_hand_pixel8pro.jpg) | ![Galaxy S23 Ultra In-Hand](screenshots/05_hand_s23_ultra.jpg) | ![iPhone 7 Plus In-Hand](screenshots/06_hand_iphone7p.jpg) |

### Map Integration
Matching native pastel-pink store markers with a crisp dark smartphone icon placed at every electronics & pawn shop purchase point:

![Vice Mobile Map Icons](screenshots/07_map_icons.jpg)

---

## Overview

**Vice Mobile** replaces GTA VI's single stock phone with a full **multi-smartphone system** and an **isolated first-person 3D storefront simulation**. Walk into any electronics or pawn shop in Vice City, hold **`R`** next to the headphones display, inspect phones from every angle in real 3D, buy them with your in-game money, and switch between them **instantly with no restart required**.

Every smartphone comes with custom **3D geometry**, full **2K PBR textures** (BaseColor, Normal, Metallic/Roughness/AO ORM, and flat optical glass normal maps with zero donor-text artifacts), **device-specific OS app labels**, and custom **live bottom docks** tailored to each brand's design language.

---

## Included Smartphones (v1.0.0)

| Model | Finish | Price | Screen & Body | UI / Dock |
|---|---|---|---|---|
| **Apple iPhone 7 Plus** | Silver | **Free (Default)** | 5.5" Retina HD · Pure ceramic-white 4-side glass bezel, Touch ID ring, FaceTime HD cam, Dual 12MP Wide + Telephoto, U-shaped antenna bands, Apple logo | Live stock screen + **iOS Style** labels (`Apple Pay`, `iMessage`) |
| **Samsung Galaxy S23 Ultra** | Burgundy Titanium | **$1,199** | 6.8" 19.0:9 AMOLED · Razor-sharp corners, 5-module rear camera array, matte burgundy glass with Samsung logo & decals | **One UI 7** dual-RT dock (live weather, bank/cash balance, HP/armor/pulse ring, nav bar) + **87 One UI themed textures** |
| **Google Pixel 8 Pro** | Obsidian Black | **$999** | 6.7" Super Actua OLED · Slim rounded bezels, signature horizontal aluminum camera visor & `G` logo | **Pixel UI / Material You** expressive pebble, scallop & clover widgets + seamless extended wallpapers |

> **Ready Catalog Slots:** `iPhone 18 Pro (Slot)` and `Galaxy Z Flip (Slot)` are already listed in the storefront UI as `SOON` placeholders for upcoming updates.

---

## Features

- **Isolated First-Person 3D Storefront Simulation:**
  - Triggered exclusively by holding the native circular **`[R]`** prompt (`0x0CEBE815`) inside shops — **zero interference** with the vanilla **`[F]`** headphones menu.
  - Dedicated scripted inspection camera inside the store (your playable phone is blocked during preview so stock prompts never leak in).
  - Smoothly isolates the player while browsing and restores exact position/visibility/collision cleanly on exit.
  - Sleek vertical right-side frosted-glass panel showing swatches, `ACTIVE` / `OWNED` / `SOON` badges, device specs, and live wallet/bank balance.
- **Instant Hot-Swap (No Restart):** Purchase or equip any unlocked smartphone directly in the shop — the 3D model, screen dock, and app labels update immediately in your hand.
- **True Seamless Extended Wallpapers:** Both `One UI 7` and `Pixel UI` bottom docks extend supported wallpapers smoothly below the main screen (falling back cleanly to dark gray for custom user wallpapers).
- **Zero Donor Glass Artifacts:** Custom flat `1024×1024` BC5 optical glass normal map (`phone_glass_flat_normal.dgtex`) removes the embossed text reflections inherited from the donor prop across all three phones.
- **Custom Map Icons:** Pastel-pink rounded-square blips with a dark smartphone glyph positioned at the exact purchase spot of every electronics & pawn shop, matching GTA VI's native store icons on both the minimap and pause map.
- **Automatic Multi-Language Localization:** Automatically detects GTA VI's active language via its JOAAT32 ISO hash and translates the entire storefront UI, prompts, and map tooltips into **English, French, German, Italian, Spanish (EU/MX), Portuguese (PT/BR), Polish, Russian, Ukrainian, Korean, Japanese, Simplified Chinese, and Traditional Chinese**.
- **Permanent Saves:** Purchased models, currently equipped phone, and custom shop coordinates persist across sessions via `vise.storage`.
- **Safe Unload & Cleanup:** Automatically purges preview entities, restores the camera and player, and removes prompts/blips on reload or unload (zero floating ghost phones).

---

## Shop Locations

Available at **all 6 electronics & pawn shops** across Vice City:

1. **Electric Boulevard** *(Electronics)* — `-383.68, 1560.87, 3.05`
2. **Cell Phone Zone** *(Electronics)* — `-724.17, 908.72, 2.05`
3. **Easy Electronics** *(Electronics)* — `1834.07, 1203.01, 3.79`
4. **Gadget Jim's Electronics** *(Electronics)* — `-2834.17, 767.57, 2.85`
5. **Vice City Pawn** *(Pawn Shop)* — `-663.22, 1170.38, 3.96`
6. **Pawn Stash** *(Pawn Shop)* — `-625.19, 1665.92, 3.86`

> **Custom Shop Spots (Modder Hotkey):** Stand anywhere and press **`Shift + I`** to pin an extra Vice Mobile storefront spot permanently.

---

## Controls (Storefront Preview)

| Action | Keyboard / Mouse | Controller |
|---|---|---|
| Open Smartphone Store *(hold inside shop)* | Hold **`R`** | Hold prompt button |
| Switch smartphone model | **`W` / `S`** | **`D-Pad`** |
| Rotate phone 360° freely | **`Mouse`** *(move)* | **`LB` / `RB`** |
| Toggle auto-spin | **`T`** | — |
| Buy / Equip phone | **`Enter`** | **`A` / Cross** |
| Exit storefront | **`Esc`** | **`B` / Circle** |

---

## Requirements

- **GTA VI** (PC build `1.0.2.1`)
- **VISE** (`v1.2.1+`) with Luau scripting enabled and `vise-textures.asi` installed

---

## Installation

1. **Close the game completely** before installing.
2. Download the latest release zip from the **Releases** page (or clone/download this repository).
3. Copy the **`scripts`** and **`mods`** folders directly into your GTA VI / VISE root directory (e.g. `D:\vodka-continued-win64\`), merging folders if prompted:
   ```text
   <GTA VI folder>\
   ├── scripts\
   │   ├── phone_shop.luau
   │   ├── phone_shop_icon_glyph.png
   │   ├── lib\
   │   │   ├── phone_catalog.luau
   │   │   ├── phone_preview.luau
   │   │   ├── phone_shop_i18n.luau
   │   │   ├── s23_deck.luau
   │   │   └── ober_glyphs.luau
   │   └── media\
   │       ├── px_shape_*.png
   │       ├── s23_wp_ext_*.png
   │       └── ober_*.png
   └── mods\
       ├── stream\
       │   ├── addon\
       │   │   ├── iphone_7_plus.{zdr,ztyp}
       │   │   ├── pixel_8_pro.{zdr,ztyp}
       │   │   └── s23_ultra.{zdr,ztyp}
       │   └── vice_mobile\
       │       ├── prop_am_smartphone_01a.zft          (screen-only base mesh)
       │       └── prop_am_smartphone_01a_case_01a.zft (screen-only case override)
       └── textures\
           ├── phone_shop\   (16 PBR & flat-glass .dgtex files)
           └── s23_oneui\    (87 One UI themed icon & wallpaper .dgtex files)
   ```
4. Launch the game and visit any electronics or pawn shop (marked with the pink smartphone icon on your map).

> [!IMPORTANT]
> **v1.0.1 Hotfix (Double/Glitched Phone in Hand Fixed):** `v1.0.0` was missing the two stripped screen-only `.zft` files (`mods/stream/vice_mobile/prop_am_smartphone_01a.zft` and `prop_am_smartphone_01a_case_01a.zft`). Without them, GTA VI's bulky vanilla phone body/case stayed visible and clipped straight through the custom phone in hand. Installing `v1.0.1` fixes this completely! Also, if you have another phone chassis mod installed, make sure it does not overwrite those two `.zft` files.

> [!IMPORTANT]
> **First-Launch Texture Note (Known Issue):** For some reason, **after the very first installation the game may fail to load custom phone textures** (the phones can appear plain white/untextured on the first launch). **Simply close and restart the game once** — after restarting, all textures load properly every single time!

---

## Roadmap — Upcoming Updates

This mod is **actively maintained and will continue to receive updates** adding:

- **More Smartphones:** New flagship, foldable, and retro models (including **iPhone 18 Pro**, **Galaxy Z Flip**, and additional community-requested phones — the modular catalog in `phone_catalog.luau` makes adding new devices seamless).
- **Phone Accessories:** Upcoming **cases, screen protectors, camera lens frames, and charms/accessories** customizable right inside the shop simulation.
- **More Custom UI Themes:** Expanded OS docks, widgets, and app-label packs for future devices.

---

## Credits

- **Vice Mobile (mod, 3D storefront, custom PBR texture suites, UI docks & localization):** Ziggra4 (`ziggra4-ops`)
- **Built for:** VISE / `vodka-continued`
- **Bundled Glyph Atlas Helper:** `ober_glyphs.luau` & `media/ober_*.png` (used by `s23_deck.luau` to render crisp icons on the One UI 7 & Pixel UI docks).
- *Brand names and logos belong to their respective owners and are used strictly for fan-made modding purposes.*
