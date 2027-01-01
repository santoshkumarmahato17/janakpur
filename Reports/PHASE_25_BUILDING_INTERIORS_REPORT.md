# PHASE 25 REPORT — BUILDING INTERIORS, ENTERABLE HOUSES & SHOPS

**Project:** JANAKPUR OPEN WORLD  
**Engine:** Godot 4.8 Standard Edition (GDScript, Compatibility Renderer)  
**Hardware:** HP 255 G8 Notebook PC (AMD Ryzen 5 5500U, 8 GB DDR4 RAM, Integrated AMD Radeon Graphics)  

---

## 1. Backup Created
- `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_25_PreInteriors\` (74 files verified).

---

## 2. Implemented Files & Architecture

### New Modular Interior Scripts (`scripts/interiors/`)
1. **[interior_door.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/interiors/interior_door.gd)**:
   - Hinged animated door (`DoorHinge`) with frame, handle, and `set_open(bool)` / `trigger()` / `get_prompt_text()`.
   - Supports both exterior entrances (`Enter <Building>`) and interior exits (`Exit <Building>`).
2. **[interior_furniture.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/interiors/interior_furniture.gd)**:
   - Interactive interior prop node with `setup(f_id, d_name, msg, shop_id)`, `interact() -> Dictionary`, and static `add_box()` helper.
3. **[interior_room.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/interiors/interior_room.gd)**:
   - Static procedural room shell builder (`build_shell()`) and interior partition builder (`add_partition_with_doorway()`).
4. **[interior_building.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/interiors/interior_building.gd)**:
   - Builds 4 distinct interior archetypes:
     - `SHOP`: Main retail floor, back storage room with crates, interactive `ShopCounter` & `Shopkeeper` (linked to `ShopUI`), display shelves, and warm `OmniLight3D` lighting.
     - `HOUSE_A`: Living room (`Dining Table`, `Wooden Chair`, `Mithila Wall Art`), Kitchen (`Kitchen Counter`), and Bedroom (`Bed`, `Wardrobe Cabinet`).
     - `HOUSE_B`: Open Living/Kitchen (`Living Room Sofa`, `Kitchen Counter`) + Side Bedroom (`Bed` with Mithila-inspired quilt).
     - `LANDMARK`: `Janaki Mandir Inner Hall` with 4 cream pillars, golden/marigold inner shrine altar (`Janaki Mandir Inner Shrine`), and warm overhead lighting.
5. **[building_interior_manager.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/interiors/building_interior_manager.gd)**:
   - Spawns 7 exterior doors at verified Phase 6/22 building coordinates:
     1. `grocery_01` — Mithila General Grocery (`-42.0, 0.0, 14.8`)
     2. `food_01` — Janakpur Chaat & Snacks (`36.0, 0.0, -14.8`)
     3. `drinks_01` — Maithili Tea & Lassi Corner (`-102.0, 0.0, 14.8`)
     4. `utility_01` — Bazaar Utility & Hardware (`96.0, 0.0, -14.8`)
     5. `house_01` — Residential House 1 (`-155.0, 0.0, 58.8`)
     6. `house_02` — Residential House 2 (`-125.0, 0.0, 58.3`)
     7. `janaki_mandir_hall` — Janaki Mandir Inner Hall (`-179.0, 0.5, -73.8`)
   - Lazy-loads **at most 1 active interior** at `INTERIOR_ORIGIN = Vector3(0.0, -80.0, 0.0)`, detaching and freeing any prior interior immediately on switch or exit.
   - Blocks entry while the player is inside a vehicle (`in_vehicle`).

### Modified Integration Files
- **[main_test.tscn](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scenes/main_test.tscn)**: Added `BuildingInteriorManager` node.
- **[player_controller.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/player_controller.gd)**: Added `E` door entry/exit and furniture interaction, indoor `ShopUI` counter opening (reusing existing `ShopManager`/`CurrencyManager`/`InventoryManager` with zero duplication), and `--auto-phase25-*` mouse-capture skip.
- **[save_manager.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/save/save_manager.gd)**: When saving indoors, stores `exterior_exit_pos` as `player_pos` so loading never spawns inside unloaded interior geometry.
- **[benchmark_hud.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/benchmark_hud.gd)**: Added door/furniture prompts, `--auto-phase25-test`, and `--auto-phase25-visuals`.

---

## 3. Automated Test & Performance Results

### Phase 25 Automated Verification (`--auto-phase25-test`)
- `P25_DOORS_OK: true` (7 exterior doors, 0 interiors loaded initially)
- `P25_DRIVE_BLOCK_OK: true` (entry blocked while driving)
- `P25_LAZY_LOAD_OK: true` (only 1 active interior loaded at a time; prior interior cleanly unloaded)
- `P25_SHOP_INTEGRATION_OK: true` (indoor counter opens `ShopUI` cleanly)
- `P25_HOUSES_OK: true` (both residential layouts + furniture interaction verified)
- `P25_LANDMARK_EXIT_OK: true` (Janaki Mandir Inner Hall + altar + safe exterior exit)
- `P25_SAVE_SAFETY_OK: true` (`SaveManager` saves safe exterior `y >= 0` coordinates while indoors)
- **Performance:** `P25_AVG_FPS: 90.4` | `P25_MAX_DRAWS: 542` | `P25_LAST_FRAME_MS: 13.93 ms` | `P25_STATIC_MEM_MB: 80.3 MB`

### Regression Suite (All Passed, Exit Code 0)
- `--auto-phase24-test`: PASS (`197.5` avg FPS, `594` max draws)
- `--auto-phase23-test`: PASS (`246.1` avg FPS, `495` max draws)
- `--auto-phase22-test`: PASS (`bal=710`, `542` max draws)
- `--auto-phase21-test`: PASS (`542` max draws)
- `--auto-phase20-test`: PASS (`542` max draws)
- `--auto-phase19-test`: PASS (`542` max draws)
- `--auto-phase18-soak`: PASS (`185.6` avg FPS, `807` max draws, `3527` samples)
- `--auto-phase17-test`: PASS (`75.2` avg FPS, `567` max draws)
- `--auto-phase16-test`: PASS (`133.3` avg FPS, `701` max draws, `score=250`)
- `--auto-phase15-test`: PASS (`222.7` avg FPS, `495` max draws)
- `--auto-phase13-test`: PASS (`200.0` avg FPS, `739` max draws)
- `--auto-phase14-test`: PASS (`202.2` avg FPS, `542` max draws)
- `--auto-phase9-test`: PASS (`213.9` avg FPS, `562` max draws)

---

## 4. Visual Verification (`Reports/Screenshots_Phase25/`)
All 10 screenshots captured via `--auto-phase25-visuals` and visually inspected:
1. `01_exterior_grocery_door.png`
2. `02_door_interaction_prompt.png`
3. `03_grocery_interior.png`
4. `04_indoor_shop_ui.png`
5. `05_chaat_shop_interior.png`
6. `06_house_a_living_room.png`
7. `07_house_a_bedroom.png`
8. `08_house_b_interior.png`
9. `09_janaki_mandir_hall.png`
10. `10_exit_back_to_city.png`
