# Phase 15 Police AI, Emergency Vehicles & Wanted System Report — JANAKPUR OPEN WORLD

**Date:** 2027-01-01  
**Phase:** Phase 15 — Police AI, Emergency Vehicles & Wanted System  
**Renderer:** Godot 4.8 Standard Edition — Compatibility (`gl_compatibility`)  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB RAM, Integrated AMD Radeon Graphics)

---

## 1. Existing System Audit & Backup

- **Backup Created:** `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_15_PrePolice\` (`main_test.tscn`, `janakpur_world_builder.gd`, `janakpur_materials.gd`, `vehicle_mesh_builder.gd`, `npc_mesh_builder.gd`, `prototype_car.gd`, `motorcycle.gd`, `erickshaw.gd`, `benchmark_hud.gd`).

---

## 2. New Files & System Architecture

| File | Purpose |
| :--- | :--- |
| `scripts/wanted_manager.gd` | 5-level Wanted System (`0`–`5`), `PhysicsRayQueryParameters3D` line-of-sight detection (`collision_mask = 1` blocked by buildings), `last_known_player_pos`, and `8.0s` escape cooldown. |
| `scenes/police_vehicle.tscn` & `scripts/police_vehicle.gd` | Modular Police & Emergency AI vehicle (`POLICE_CAR`, `POLICE_MOTO`, `AMBULANCE`, `FIRE_TRUCK`) with 7-state AI (`PATROLLING`, `OBSERVING`, `INVESTIGATING`, `PURSUING`, `SEARCHING`, `RETURNING`, `RESPONDING_TO_INCIDENT`), alternating red/blue light bar, signal compliance, and obstacle avoidance. |
| `scripts/police_manager.gd` | Spawns & manages 5 emergency units (`2` Police Cars, `1` Police Motorcycle, `1` Ambulance, `1` Fire Truck) and `3` Police Officer NPCs across Janakpur patrol zones. |
| `Reports/Screenshots_Phase15/` | 4 rendered screenshots (`01_police_station_vehicles.png` – `04_police_pursuit_wanted.png`). |

---

## 3. Police Station, Vehicles & Officers

- **Janakpur Police Chowki (`PoliceStation` at `-155, 0, 32`):** 2-story cream/navy building, entrance steps, blue signboard, and paved parking lot (`28×14m`).
- **Vehicles:**
  - `PoliceCar` (white/navy sedan livery + red/blue roof light bar)
  - `PoliceMoto` (navy police motorcycle + rear red/blue beacon)
  - `Ambulance` (white/red emergency van + light bar, dispatches at Wanted Level `4–5`)
  - `FireTruck` (red/white fire truck + light bar, dispatches at Wanted Level `4–5`)
- **Police Officers (`ClothingStyle.POLICE_OFFICER`):** Navy uniform, peaked police cap with badge, utility belt with buckle, boots; greets player with `E` when `wanted_level == 0`.

---

## 4. Wanted System & Detection

- **Triggers:** Hitting traffic/police vehicles while driving `PrototypeCar` (`> 4.0 m/s`), or dev hotkey `F9` (`0→1→2→3→4→5→0`). Normal walking and driving never trigger wanted levels.
- **LOS & Escape:** Buildings block police LOS (`has_line_of_sight_to_player`). Breaking LOS switches pursuing units to `SEARCHING` at `last_known_player_pos` and starts the escape cooldown timer.

---

## 5. Visual Inspection & Regression Results (Actual)

- **Visual Inspection (`Reports/Screenshots_Phase15/`):** Inspected `01_police_station_vehicles.png`, `02_police_patrol_officer.png`, `03_emergency_vehicles.png`, and `04_police_pursuit_wanted.png`.
- **Phase 15 Tests (`--auto-phase15-test`):**
  - `P15_UNITS_COUNT: 5`, `P15_OFFICERS_COUNT: 3`, `P15_OFFICER_INTERACT: true`, `P15_LOS_BLOCKED_BY_BLDG: true`, `P15_PURSUIT_ACTIVE: true`, `P15_EMERGENCY_DISPATCH: true`, `P15_SEARCH_MODE: true`, `P15_ESCAPE_COOLDOWN: true`, `0` errors.
  - **`179.4 FPS` avg**, `471` max draws, `71.9 MB` static RAM, `583.2 MB` peak RAM.
- **Traffic Regression (`--auto-phase9-test`):** 10/10 PASS, `0` errors — **`73.1 FPS` avg**, `535` max draws, `71.9 MB` static RAM.
- **Motorcycle & E-Rickshaw Regression (`--auto-phase13-test`):** 11/11 PASS, `0` errors — **`63.5 FPS` avg**, `719` max draws, `72.2 MB` static RAM.

---

## 6. Known Limitations

- Police pursuit navigates directly toward the player/last-known position with forward `RayCast3D` obstacle avoidance rather than a full citywide A* road-graph pathfinder.
- `PoliceStation` signboard uses a clean colored panel without rendered text (`Label3D`).
