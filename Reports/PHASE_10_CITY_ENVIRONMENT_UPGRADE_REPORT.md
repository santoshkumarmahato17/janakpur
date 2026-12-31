# Phase 10 City Environment Upgrade Report — JANAKPUR OPEN WORLD

**Date:** 2027-01-01  
**Phase:** Phase 10 — Realistic Janakpur City Environment & Architecture Upgrade  
**Renderer:** Godot 4.8 Standard Edition — Compatibility (`gl_compatibility`)  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB RAM, Integrated AMD Radeon Graphics)

---

## 1. Existing Environment Audit & Backup

- **Backup Created:** `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_10_PreUpgrade\` (`janakpur_world_builder.gd`, `main_test.tscn`, `benchmark_hud.gd`).
- **Preserved Coordinates & Systems:** Kept exact landmark coordinates, road/sidewalk bounds, `NPCManager` routes, `TrafficManager` routes/signals, `Player`, and `PrototypeCar` intact.

---

## 2. Files Created & Modified

| File | Action | Purpose |
| :--- | :--- | :--- |
| `scripts/janakpur_materials.gd` | **Created** | Shared realistic materials + procedural `64×64` `ImageTexture`s (asphalt grain, stone ghat grid, Mithila geometric pattern) and 6 shop + 4 residential palettes. |
| `scripts/janakpur_landmark_builder.gd` | **Created** | Detailed landmark & pond builder (`JanakiMandir`, `VivahMandap`, `RamMandir`, `JanakChowk`, `DhanushSagar`, `GangaSagar`) using `MultiMeshInstance3D` for repeated pillars and pond railings. |
| `scripts/janakpur_world_builder.gd` | **Upgraded** | Upgraded roads (`MultiMeshInstance3D` lane dashes, crosswalks, drainage covers), 6 shop categories, 4 residential house styles, streetlights, overhead wires, street stalls, and trees. |
| `scripts/player_controller.gd` & `scripts/benchmark_hud.gd` | **Updated** | Added `--auto-phase10-visuals` 10-view screenshot capture. |
| `Reports/Screenshots_Phase10/` | **Created** | 10 actual rendered views (`01_main_avenue.png` – `10_ganga_sagar.png`). |

---

## 3. Architectural, Landmark & Cultural Improvements

- **Janaki Mandir (`-179, 0, -100`):** Stepped cream plinth + south entrance stairs, 2-tier white/cream palace massing, gold cornices, Mithila-patterned frieze, `MultiMeshInstance3D` colonnade pillars, upper balconies & glass windows, central drum/dome/gold spire + 2 flanking domes + 4 corner *chhatri* towers, and ornate south gate with marigold/crimson garland accents *(inspired silhouette, not claimed an exact replica)*.
- **Vivah Mandap (`-215, 0, -70`):** 2-tier stepped plaza platform, 8 pillars, Mithila frieze, marigold trim, 2-tier gold/white roof, dome, and finial.
- **Ram Mandir (`99, 0, 66`):** Stepped stone plinth, brick-red sanctum, carved wood entrance & pillars, marigold garland, 3-tiered gold-trimmed Nepali pagoda roofs, and gold *gajur* spire.
- **Janak Chowk (`0, 0, 0`):** Stepped circular stone pedestal, Mithila-patterned ring, white pillar, gold capital & finial.
- **Dhanush Sagar (`80, 0, 155`) & Ganga Sagar (`268, 0, 133`):** Deep teal-blue water surfaces, 3-step descending stone *ghats*, `MultiMeshInstance3D` perimeter railings, corner *diya* lamp pedestals, and surrounding Peepal/Banyan trees.
- **Market Buildings (12 blocks, 6 categories):** Grocery, Clothing, Tea Shop, Restaurant, Electronics, and General Store with ground-floor shutters, glass storefronts, colored awnings, signboards, 1–2 upper residential floors with windows, balconies, rooftop parapets, and alternating exterior staircases.
- **Residential Buildings (10 houses, 4 palettes):** 1–3 story concrete houses with doors, windows, balconies, flat rooftop parapets, black/blue rooftop water tanks, and walled front courtyards on select homes.
- **Roads & Cultural Details:** Textured asphalt, stone curbs, `MultiMeshInstance3D` dashed lane lines, zebra crosswalks, drainage covers, curved streetlights, concrete utility poles with overhead wires, and 4 street stalls with Mithila awning trims.

---

## 4. Visual Inspection (10 Actual Screenshots)

All 10 views in `D:\JANAKPUR_OPEN_WORLD\Reports\Screenshots_Phase10\` were rendered and visually inspected:
- `01_main_avenue.png`, `02_janaki_mandir_front.png`, `03_janaki_mandir_side.png`, `04_vivah_mandap.png`, `05_ram_mandir.png`, `06_janak_chowk.png`, `07_market_street.png`, `08_residential_area.png`, `09_dhanush_sagar.png`, `10_ganga_sagar.png`.
- **Verified:** Zero floating buildings, zero missing materials, clean alignment of landmarks/roads/ghats, and active AI traffic/pedestrians visible on streets and ghats.

---

## 5. Automated Tests & Performance Comparison (Actual)

### Gameplay & Traffic Preservation
- **Traffic & Signals (`--auto-phase9-test`):** 10/10 PASS (`TEST_TRAFFIC_COUNT: 5`, `TEST_TRAFFIC_MOVE: true`, `TEST_TRAFFIC_TURN: true`, `TEST_SIGNAL_RED_STOP: true`, `TEST_SIGNAL_GREEN_GO: true`, `TEST_OBSTACLE_STOP: true`, `TEST_PLAYER_CAR_BLOCK: true`, `TEST_PEDESTRIAN_BLOCK: true`, `TEST_STUCK_RECOVERY: true`, `TEST_TRAFFIC_DESPAWN: true`), `0` errors.
- **Player & Vehicle (`--auto-phase95-gameplay`):** 8/8 PASS (`GP_ENTER: true`, `GP_ACCEL_KMH: 38.16`, `GP_STEER: true`, `GP_BRAKE: true`, `GP_REVERSE: true`, `GP_COLLISION: true`, `GP_RESET: true`, `GP_EXIT: true`), `0` errors.

### Performance Comparison (1280×720, Compatibility Renderer, VSync Off)

| Phase | Avg FPS | Frame Time | Max Draw Calls | Static RAM | Peak Process RAM |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Phase 6** (Greybox City) | `430.8 FPS` | `3.52 ms` | `111` | `59.2 MB` | `268.45 MB` |
| **Phase 9** (+ Car, 10 NPCs, 5 Traffic) | `393.5 FPS` | `5.15 ms` | `159` | `61.4 MB` | `274.05 MB` |
| **Phase 9.5** (+ Detailed Vehicles) | `176.6–329.7 FPS` | `5.32–20.33 ms` | `426–466` | `64.8 MB` | `292.18–588.96 MB` |
| **Phase 10** (+ Detailed Janakpur City) | **`126.1–165.1 FPS`** | **`8.49–14.69 ms`** | **`632–709`** | **`69.4–69.5 MB`** | **`630.54 MB`** |

---

## 6. Known Limitations

- Shop signboards use distinct category-colored panels rather than rendered text labels (can be upgraded with `Label3D` or texture atlases in a future polish pass).
- Draw calls reached `632–709` due to individual window/balcony/door sub-meshes on 22 buildings; frame rate remains `126–165 FPS` on the HP 255 G8, and static building meshes can be batch-merged later if needed for Android.
