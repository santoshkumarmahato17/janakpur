# Phase 14 Realistic Pedestrians & Janakpur Street Life Report — JANAKPUR OPEN WORLD

**Date:** 2027-01-01  
**Phase:** Phase 14 — Realistic Pedestrians & Janakpur Street Life  
**Renderer:** Godot 4.8 Standard Edition — Compatibility (`gl_compatibility`)  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB RAM, Integrated AMD Radeon Graphics)

---

## 1. Existing NPC Audit & Backup

- **Backup Created:** `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_14_PreStreetLife\` (`pedestrian_npc.tscn`, `pedestrian_npc.gd`, `npc_manager.gd`, `player_controller.gd`, `benchmark_hud.gd`).
- **Audit Findings:** Phase 8 NPCs used basic box limbs with a 5-state machine and 2 material arrays. Phase 14 upgrades character proportions, clothing variety, animations, road-crossing/vehicle-yielding safety, day/night/rain adaptation, and multi-line dialogue while keeping `max_active_npcs = 10`.

---

## 2. Character Variations & Janakpur-Inspired Clothing

Created `scripts/npc_mesh_builder.gd` (`NPCMeshBuilder`) with grounded feet (`y = 0.0`), neck, head pivot, sleeves/forearms/hands, shoes, hair styles (`short_crop`, `bun_updo`, `long_back`), optional **Mithila Paag** headgear, and **6 everyday & cultural clothing styles**:
1. `CASUAL_SHIRT` — Everyday shirt, trousers, and shoes.
2. `KURTA_PAJAMA` — Knee-length kurta tunic and pajama trousers.
3. `SAREE` — Draped saree skirt, gold hem border, and diagonal *pallu* sash.
4. `SALWAR_SUIT` — Long tunic (*kameez*), trousers, and *dupatta* scarf drape.
5. `SHOPKEEPER` — Shirt/trousers with front shop apron near market stalls.
6. `FESTIVE_MITHILA` — Festive kurta with Mithila-patterned trim and Mithila Paag.

---

## 3. Animations & Street-Life Behavior

- **8-State Machine (`pedestrian_npc.gd`):** `WALKING`, `IDLE`, `WAITING`, `TALKING`, `SHOPPING`, `LOOKING_AROUND`, `CROSSING_ROAD`, `INTERACTING`.
- **Procedural Animations (Throttled > `75m`):**
  - `WALKING` / `CROSSING_ROAD`: Natural leg/arm swing, torso sway, and vertical stride bob (`RUNNING` in rain).
  - `LOOKING_AROUND`: Smooth head yaw scan (`head_pivot.rotation.y`).
  - `TALKING` / `INTERACTING`: Expressive forearm/hand gestures and head nod.
  - `SHOPPING`: Facing market stall with inspect gesture.
- **Traffic & Environmental Integration:**
  - `3.2m` forward `RayCast3D` (`collision_mask = 5`) detects approaching vehicles and pauses in `WAITING` before crossing or continuing.
  - `10` active NPCs distributed across Janaki Mandir Plaza, Vivah Mandap, Main Avenue North/South sidewalks, Janak Chowk zebra crosswalk, Ram Mandir perimeter, Dhanush Sagar & Ganga Sagar ghats, Residential street, and Market stall.
  - **Rain Umbrellas:** Umbrella-carrying NPCs automatically open `UmbrellaRoot` in `LIGHT_RAIN` / `HEAVY_RAIN`.
  - **Varied Dialogue (`E`):** Context-aware multi-line local greetings, landmark tips, directions, and weather/night remarks (disabled while driving).

---

## 4. Visual Inspection (6 Actual Screenshots)

Inspected all 6 rendered views in `D:\JANAKPUR_OPEN_WORLD\Reports\Screenshots_Phase14\`:
1. `01_pedestrians_janaki_mandir.png` — Festive kurta-pajama + Mithila Paag walking cleanly on Janaki Mandir Plaza.
2. `02_market_street_activity.png` — Shopkeeper with apron gesturing beside the market stall.
3. `03_pedestrians_janak_chowk.png` — Pedestrian in purple salwar suit & dupatta crossing near Janak Chowk with sedan & e-rickshaw.
4. `04_pond_side_activity.png` — Pedestrian in emerald saree walking along Dhanush Sagar stone ghat.
5. `05_residential_street.png` — Pedestrian walking past walled residential courtyard houses.
6. `06_nighttime_street_activity.png` — Nighttime market stall & street activity.
- **Verified:** Feet grounded at `y = 0`, natural clothing silhouettes, zero broken body parts, zero NPCs inside buildings or water.

---

## 5. Regression Tests & Performance (Actual)

| Test Suite | Result | Avg FPS | Max Draw Calls | Static RAM | Errors |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Phase 14 Street Life** (`--auto-phase14-test`) | **8/8 PASS** | **`234.2 FPS`** | `425` | `69.7 MB` | `0` |
| **Traffic & Signals** (`--auto-phase9-test`) | **10/10 PASS** | **`227.7 FPS`** | `456` | `69.6 MB` | `0` |
| **Motorcycle & E-Rickshaw** (`--auto-phase13-test`) | **11/11 PASS** | **`120.7 FPS`** | `541` | `69.8 MB` | `0` |

---

## 6. Known Limitations

- Shopkeeper and pedestrians use procedural primitive/cylinder silhouettes rather than rigged skeletal meshes; faces do not have individual facial features.
