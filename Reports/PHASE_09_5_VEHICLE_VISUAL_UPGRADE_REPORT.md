# Phase 09.5 Vehicle Visual Upgrade Report — JANAKPUR OPEN WORLD

**Date:** 2027-01-01  
**Phase:** Phase 9.5 — Vehicle Visual Upgrade & Realistic Design  
**Renderer:** Godot 4.8 Standard Edition — Compatibility (`gl_compatibility`)  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB RAM, Integrated AMD Radeon Graphics)

---

## 1. Files Inspected, Backed Up & Modified

- **Backup Created:** `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_09_5_PreUpgrade\` (`prototype_car.tscn`, `prototype_car.gd`, `traffic_vehicle.tscn`, `traffic_vehicle.gd`, `traffic_manager.gd`).
- **Created:**
  - `scripts/vehicle_mesh_builder.gd` — Procedural `SurfaceTool`/`ArrayMesh` automotive lofting & component builder.
  - `Reports/Screenshots_Phase09_5/` — 7 rendered inspection screenshots (`01_front.png` through `07_driving_cam.png`).
- **Modified:**
  - `scripts/prototype_car.gd` — Populates detailed silver-white sedan visuals and drives brake + reverse light states.
  - `scripts/traffic_vehicle.gd` — Populates distinct `SEDAN`, `HATCHBACK`, and `DELIVERY` procedural silhouettes.
  - `scripts/traffic_manager.gd` — Uses metallic automotive paint materials from `VehicleMeshBuilder`.
  - `scripts/player_controller.gd` & `scripts/benchmark_hud.gd` — Added `--auto-phase95-visuals` screenshot capture and `--auto-phase95-gameplay` verification.

---

## 2. Vehicle Components & Materials Implemented

### Player Sedan (`PrototypeCar`, Silver-White `#DBE0E8`)
1. **Sculpted, Tapered Body (`ArrayMesh`):** Sloped hood, raked windshield slope, curved roof crown, beltline shoulders, and tapered trunk.
2. **Front & Rear Bumpers + Rocker Skirts:** Dark matte plastic (`roughness = 0.72`).
3. **Front Grille & Neutral Badge:** Dark slat grille, chrome upper trim, and manufacturer-neutral chrome emblem.
4. **Headlights & Rear Lights:** Dark housings, warm emissive headlights, red tail/brake lights (`1.6` energy when braking, `0.35` idle), white reverse lights (active in reverse), and amber front/rear indicators.
5. **Glass Windows:** Tinted semi-transparent glass (`alpha = 0.62`, `roughness = 0.08`, `metallic = 0.35`) for front windshield, rear glass, and 4 side windows.
6. **Four Doors & Side Mirrors:** Chrome door handles (front & rear), B-pillar door seams, and left/right angled side mirrors.
7. **Wheel Arches & Detailed Wheels:** 4 curved fender arch trims, matte rubber tires (`0.36m` radius, grounded at `y = 0`), metallic alloy rim discs (`metallic = 0.82`), center hubcaps, and 5-spoke star rims.
8. **Number Plates:** Front & rear Janakpur-style off-white plates.
9. **Interior Silhouette:** Dashboard, tilted steering wheel, front bucket seats, and rear bench visible through the tinted windows.

### Traffic Vehicle Variants (`TrafficVehicle`)
- **`SEDAN`:** 3-box profile (`4.3m` long) with sloped hood and trunk.
- **`HATCHBACK`:** Compact 2-box profile (`3.56m` long) with steep rear hatch and shorter overhang.
- **`DELIVERY`:** Commercial van/truck profile (`4.6m` long) with steep cab windshield and tall cargo body.

---

## 3. Visual Inspection (Actual Rendered Screenshots)

All 7 views were captured from Godot 4.8 and visually inspected:
- `01_front.png`, `02_rear.png`, `03_left.png`, `04_right.png`, `05_3q_front.png`, `06_3q_rear.png`, `07_driving_cam.png`
- **Issues Caught & Fixed During Inspection:**
  1. Initial `SurfaceTool` quad winding was inverted (inside-out faces); fixed to Godot clockwise front-face winding.
  2. Initial windshield/rear-glass tilt angles were inverted; fixed to slope cleanly along the A/C-pillars.
  3. Added a `0.03m` proud offset on windshield and rear glass to eliminate minor z-fighting on the sloped body.
- **Verified:** All 4 wheels sit cleanly on the road (`y = 0`) with zero floating, lights and materials render cleanly, and `PrototypeCar` collision shape (`1.95 × 1.25 × 4.3`) remains unchanged.

---

## 4. Gameplay Preservation & Performance Results (Actual)

### Player Vehicle Gameplay (`--auto-phase95-gameplay`)
- `GP_ENTER: true`, `GP_ACCEL_KMH: 38.16`, `GP_STEER: true`, `GP_BRAKE: true`, `GP_REVERSE: true`, `GP_COLLISION: true`, `GP_RESET: true`, `GP_EXIT: true`, `0` script errors.
- **FPS & RAM:** **`329.7 FPS` avg**, `5.32 ms` last frame, `466` max draw calls, `64.8 MB` static RAM, **`292.18 MB`** peak process RAM.

### Traffic AI Preservation (`--auto-phase9-test`)
- `TEST_TRAFFIC_COUNT: 5`, `TEST_TRAFFIC_MOVE: true`, `TEST_TRAFFIC_TURN: true`, `TEST_SIGNAL_RED_STOP: true`, `TEST_SIGNAL_GREEN_GO: true`, `TEST_OBSTACLE_STOP: true`, `TEST_PLAYER_CAR_BLOCK: true`, `TEST_PEDESTRIAN_BLOCK: true`, `TEST_STUCK_RECOVERY: true`, `TEST_TRAFFIC_DESPAWN: true`, `0` script errors.
- **FPS & RAM:** **`176.6 FPS` avg**, `426` max draw calls, `64.4 MB` static RAM.

---

## 5. Known Limitations

- Draw calls increased from `159` to `426–466` because each detailed vehicle creates separate `MeshInstance3D` primitives for spokes, handles, and lights. Performance remains very high (`176–330 FPS`) on the HP 255 G8, though future optimization could merge static body sub-meshes into 1–2 `ArrayMesh` surfaces if vehicle counts grow.
- Wheel arches use straight dark trim bars above the fenders rather than curved boolean cutouts.
