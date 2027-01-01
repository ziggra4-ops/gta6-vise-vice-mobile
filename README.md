# Vice Mobile — True 19.5:9 Full-Screen Smartphones, Custom UI & Minigames

![Vice Mobile Cover](cover.jpg)

**Author:** Ziggra4 (`ziggra4-ops`)  
**Current Version:** **`v2.0a (test)`** *(Pre-release / Test Build)*  
**License:** **All Rights Reserved** — see [LICENSE](LICENSE)  
**Platform:** GTA VI (build `1.0.2.1`) · **VISE** (`v1.2.2+` recommended)

> **Download:** Grab **`ViceMobile-v2.0a-test.zip`** from the **[Releases](https://github.com/ziggra4-ops/gta6-vise-vice-mobile/releases)** page. This repository contains only the documentation, screenshots, installer, and license — compiled release binaries are distributed exclusively through **GitHub Releases**.

---

## Preview — `v2.0a (test)` Full-Screen `19.5:9`

| Pixel 8 Pro — Material You Home (`19.5:9`) | Pixel 8 Pro — App Drawer (`19.5:9`) |
|---|---|
| ![Pixel 8 Pro Home 19.5:9](screenshots/09_pixel8pro_home_19x9.jpg) | ![Pixel 8 Pro App Drawer 19.5:9](screenshots/10_pixel8pro_drawer_19x9.jpg) |

| Pixel 8 Pro — `Vice Jump` Full-Screen (`19.5:9`) | Galaxy S23 Ultra — One UI 7 Home (`19.5:9`) |
|---|---|
| ![Vice Jump Full-Screen 19.5:9](screenshots/11_pixel8pro_vice_jump_19x9.jpg) | ![Galaxy S23 Ultra One UI 7 19.5:9](screenshots/12_s23_ultra_oneui_19x9.jpg) |

### Classic Storefront, Hardware & `v1.5` Gallery

| HTC One M7 — In-Hand | HTC One M7 — Rear | Pixel 8 Pro — 3D Visor |
|---|---|---|
| ![HTC One M7 In-Hand](screenshots/01_hand_htc_m7.jpg) | ![HTC One M7 Rear](screenshots/02_store_htc_m7.jpg) | ![Pixel 8 Pro Rear](screenshots/03_store_pixel8pro.jpg) |

| Galaxy S23 Ultra — 5-Camera Array | iPhone 7 Plus — Dual 12MP | 15 Silicone Cases |
|---|---|---|
| ![Galaxy S23 Ultra Rear](screenshots/04_store_s23_ultra.jpg) | ![iPhone 7 Plus Rear](screenshots/05_store_iphone7p.jpg) | ![Silicone Cases Storefront](screenshots/06_store_cases.jpg) |

| Vise Duck Minigame | Map Integration (12 Stores) |
|---|---|
| ![Vise Duck Minigame](screenshots/07_vise_duck.jpg) | ![Vice Mobile Map Icons](screenshots/08_map_icons.jpg) |

---

## What's New in `v2.0a (test)` *(All Changes Since `v1.5`)*

### Added
- **True Native Full-Screen `19.5:9` Display (`516×1118`):** Powered by the new protected D3D12 bridge plugin (`plugins/vice_screen.asi`). Bypasses GTA VI's hardcoded `16:9` phone viewport, single dynamic render-target (`32767`) cap, and `400`-sprite limit — giving **edge-to-edge full-screen rendering** with zero black chin and zero duplicated bottom band!
- **Full-Screen One UI 7 Launcher (`Galaxy S23 Ultra`):** Custom `19.5:9` home screen with ambient wallpaper, status bar clearing the punch-hole camera, crisp squircle icons, bottom dock, and integrated `Vise Duck` / `Vice Jump` app tiles.
- **Full-Screen Material You Launcher & App Drawer (`Pixel 8 Pro`):** Custom `19.5:9` Pixel home screen featuring At a Glance, scalloped analog clock, tilted weather pebble, Google search bar, circular themed icons, and a full **App Drawer** with all apps and games.
- **New Minigame — `Vice Jump`:** Classic graph-paper Doodle Jump arcade game running natively across the full `19.5:9` screen! Includes green solid, blue moving, brown breaking, and white vanishing platforms, springs, propeller hat, jetpack, winged monsters, black holes, shooting, pause menu, persistent Top-5 high scores, and full sound effects.
- **Full-Screen `Vise Duck` Upgrade:** Adapted to native `19.5:9` edge-to-edge rendering with seamless ocean continuation, top frosted score bar clearing the selfie camera punch-hole, looping synthwave soundtrack, and SFX.
- **Interactive Touch & Seamless App Return:** Passive cursor interaction support inside the custom launcher, clean transition/return flow when launching stock GTA VI apps from the `19.5:9` launcher, and automatic game-control locking while playing minigames.
- **Protected Plugin Build (`vice_screen.asi`):** Compiled with Release whole-program optimization (`/GL /LTCG`), zero debug/PDB symbols, stripped diagnostic logs, compile-time XOR string obfuscation, asset key binding (`s23_live_scr.dgtex` / `s23_live_scr.zdr`), and a 32-bit handshake signature with `s23_deck.luau`.

### Changed & Fixed
- **Installer Updated for `v2.0a (test)`:** `Install-ViceMobile.cmd` / `.ps1` now deploys, selectively backs up, and cleanly uninstalls **`plugins\`**, **`scripts\`**, and **`mods\`** (fixing `v1.5`'s `scripts`/`mods`-only handling and avoiding unnecessary `.zft` conflict moves).
- **Performance Optimization:** Off-thread double-buffered rendering (`THREAD_PRIORITY_BELOW_NORMAL`), dirty-cached static launcher screens, and pre-scaled full-screen backgrounds eliminate main D3D12 thread stutter.
- **Storefront Model Registration Guard:** Added clear in-game warning if `VISE VFS` fails to register add-on phone models (preventing empty previews or unintended stock fallback behavior).
- **License Changed to All Rights Reserved:** Proprietary license explicitly prohibits unauthorized redistribution, decompilation, reverse engineering, or reuse of `vice_screen.asi`, scripts, 3D models, textures, and audio.

---

## Test Build Notice (`v2.0a`)

This is a **public test pre-release (`2.0a (test)`)** showcasing the brand-new `19.5:9` full-screen architecture. Please test and report any visual alignment quirks, app-switching edge cases, or FPS behavior via GitHub Issues!

- **Upgrading from `v1.5`:** Close GTA VI completely before running the installer. If you had an older `mods\stream\vice_mobile\` folder from `v1.5`, remove it to avoid duplicate `.zft` files.
- **Do NOT delete or rename** `mods\textures\phone_shop\s23_live_scr.dgtex` or `mods\stream\addon\s23_live_scr.zdr` — `vice_screen.asi` requires these authentic assets to activate.

---

## Included Smartphones

| Model | Finish | Price | Screen & Body | UI Mode |
|---|---|---|---|---|
| **Apple iPhone 7 Plus** | Silver | **Free (Default)** | 5.5" Retina HD · Ceramic-white bezel, Touch ID, **3D Dual 12MP**, **15 silicone cases** | Live stock screen + iOS labels |
| **Samsung Galaxy S23 Ultra** | Burgundy Titanium | **$1,199** | 6.8" **19.5:9** AMOLED · **5-module 3D rear cameras** | **Full-screen `19.5:9` One UI 7** + games |
| **Google Pixel 8 Pro** | Obsidian Black | **$999** | 6.7" **19.5:9** Super Actua · **3D visor cameras** | **Full-screen `19.5:9` Material You** + App Drawer + games |
| **HTC One M7** | Silver | **$599** | 4.7" Super LCD3 · BoomSound, `beatsaudio`, pure dielectric glass | Live stock screen + Android labels |

---

## Installation

1. Download **`ViceMobile-v2.0a-test.zip`** from **[Releases](https://github.com/ziggra4-ops/gta6-vise-vice-mobile/releases/latest)** and extract it.
2. Close GTA VI completely.
3. Run **`Install-ViceMobile.cmd`**.
4. Choose **`[1] Install / Update Vice Mobile`** (or **`[2] Uninstall`** to cleanly remove and restore any replaced originals).
5. Drag and drop your GTA VI / VISE root folder (containing `.exe`, `ViceHook.dll` / `vise_core.dll`, `plugins\`, `mods\`, `scripts\`) and press **Enter**.
6. Launch the game!

---

## Controls

### Storefront (`[R]` Hold Inside Any of the 12 Shops)
| Action | Keyboard / Mouse | Controller |
|---|---|---|
| Open Smartphone Store | Hold **`R`** | Hold prompt button |
| Switch `Phones` / `Cases` *(iPhone 7 Plus)* | **`Q` / `E`** | — |
| Switch phone / case | **`W` / `S`** | **`D-Pad`** |
| Rotate 360° | **`Mouse`** | **`LB` / `RB`** |
| Toggle auto-spin | **`T`** | — |
| Buy / Equip | **`Enter`** | **`A` / Cross** |
| Exit | **`Esc`** | **`B` / Circle** |

### In-Hand `19.5:9` Controls & Minigames
| Action | Key |
|---|---|
| Move / Menu Navigate | **`W / A / S / D`** or **Arrows** / **Mouse** |
| Select / Launch / Confirm | **`Enter`** / **Left Click** |
| `Vise Duck` Flap / `Vice Jump` Shoot | **`Space`** |
| Back / Pause / Menu | **`Ctrl`** / **`Esc`** |

---

## Known Notes (`v2.0a test`)
1. Some NPCs share the player's `prop_am_smartphone_01a_case_01a` prop (screen-only base), so a small subset of NPCs may show a bare screen while the other 7 NPC phone variants use full 3D models & cases.
2. Silicone cases (`[Q/E] → Cases`) remain exclusive to **iPhone 7 Plus**.
3. Requires **VISE `1.2.2+`** (`vise-vfs.asi`, `vise-textures.asi`, `vise-luau.asi`).

---

## License

Copyright (c) 2027 **Ziggra4 (`ziggra4-ops`)**. **All Rights Reserved.**  
See [LICENSE](LICENSE). No redistribution, re-uploading, decompilation, reverse engineering, or reuse in other mods is permitted without written permission.
