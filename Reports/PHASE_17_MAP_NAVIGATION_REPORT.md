# Phase 17 Open World Map, GPS & Navigation System Report — JANAKPUR OPEN WORLD

**Date:** 2027-01-01  
**Phase:** Phase 17 — Open World Map, GPS & Navigation System  
**Renderer:** Godot 4.8 Standard Edition — Compatibility (`gl_compatibility`)  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB RAM, Integrated AMD Radeon Graphics)

---

## 1. Backup & Architecture

- **Backup Created:** `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_17_PreMapNavigation\` (`37` files from `scripts/` and `scenes/`).

### New & Modified Files
| File | Purpose |
| :--- | :--- |
| `scripts/navigation/map_marker.gd` | Lightweight `MapMarker` data container (`LANDMARK`, `POND`, `POLICE`, `DISTRICT`, `MISSION`, `WAYPOINT`, `PLAYER`). |
| `scripts/navigation/navigation_manager.gd` | 18-node Janakpur road-graph Dijkstra router (`active_route`), straight-line fallback (`< 35m`), `NavigationBeacon` 3D waypoint marker, `10.0m` arrival detection, compass & distance HUD readout, and Phase 16 mission integration. |
| `scripts/navigation/world_map_manager.gd` | Manages full-screen map toggling (`M` / `Escape`), cursor visibility, and pausing player/vehicle movement & camera controls while the map is open. |
| `scenes/ui/world_map.tscn` & `scripts/navigation/world_map.gd` | Top-down illustrated Janakpur map using verified road, pond, landmark, market, and residential coordinates. Only updates/redraws while visible. |
| `scenes/main_test.tscn`, `scripts/benchmark_hud.gd`, `scripts/player_controller.gd` | Integrated `NavigationManager`, `WorldMapManager`, `WorldMap`, `[GPS]` HUD line, `--auto-phase17-test`, and `--auto-phase17-visuals`. |

---

## 2. Verified Landmark & District Coordinates Used

| Name | World Coordinate (`X, Y, Z`) |
| :--- | :--- |
| Janak Chowk | `(0, 0, 0)` |
| Janaki Mandir | `(-179, 0, -100)` |
| Vivah Mandap | `(-215, 0, -70)` |
| Ram Mandir | `(99, 0, 66)` |
| Dhanush Sagar | `(80, 0, 155)` |
| Ganga Sagar | `(268, 0, 133)` |
| Police Station | `(-155, 0, 32)` |
| Market Area | `(-72, 0, -45)` |
| Residential Area | `(-125, 0, 95)` |

---

## 3. Controls & Integration

- **`M`:** Open / close full-screen World Map (pauses player & vehicle movement/camera while open).
- **`Escape`:** Close World Map when open.
- **Left-Click:** Set GPS destination (snaps to nearby landmarks within `18px` or sets a custom waypoint).
- **Right-Click:** Clear selected GPS destination.
- **Scroll Wheel:** Zoom in / out (`60%` to `260%`).
- **Mission & Vehicle Integration:** Active Phase 16 mission objectives display automatically on the map and `[GPS]` HUD; manual waypoints coexist without breaking the active mission, and player position/yaw updates seamlessly across walking, Sedan, Motorcycle, and E-Rickshaw.

---

## 4. Visual Inspection (`Reports/Screenshots_Phase17/`)

- `01_world_map_ganga_sagar_route.png`: Full-screen top-down map with all roads, ponds, landmarks, player arrow, gold `MISSION` marker, and cyan road-graph route to `Ganga Sagar` (`[GPS] Ganga Sagar — 292m SE`).
- `02_world_map_zoomed_janaki.png`: `165%` zoomed view showing the road route to `Janaki Mandir`.
- `03_gps_hud_in_world.png`: In-world view at Janak Chowk displaying `[GPS] Janaki Mandir — 214m NW` on the top-left HUD alongside the top-right Mission HUD.

---

## 5. Automated Test & Performance Results (Actual)

- **Phase 17 Map & Navigation Test (`--auto-phase17-test`, solo run):**
  - `P17_MAP_TOGGLE_PAUSE: true`, `P17_MAP_ZOOM: true`, `P17_DEST_SET: true`, `P17_ROAD_ROUTE: true`, `P17_DEST_CLEAR: true`, `P17_MISSION_INTEGRATION: true`, `P17_VEHICLE_NAV: true`, `P17_ARRIVAL_DETECT: true`, `P17_CONTROLS_RESTORED: true`, `0` script errors.
  - `52.0 FPS` avg (short `1.6s` harness including map open/close and multi-vehicle mount/dismount), `541` max draws, `25.91 ms` last frame, `73.3 MB` static RAM.
- **Regression Suites (All `0` script errors):**
  - `--auto-phase16-test` (Missions): PASS — `77.0 FPS` avg, `678` max draws, `73.7 MB` RAM.
  - `--auto-phase15-test` (Police/Wanted): PASS — `113.5 FPS` avg, `472` max draws, `73.5 MB` RAM.
  - `--auto-phase9-test` (Traffic AI): `10/10` PASS — `158.2 FPS` avg, `537` max draws, `73.6 MB` RAM.
  - `--auto-phase13-test` (Moto/E-Rickshaw): `11/11` PASS — `153.2 FPS` avg, `709` max draws, `73.9 MB` RAM.
  - `--auto-phase14-test` (Pedestrians): `8/8` PASS — `133.9 FPS` avg, `517` max draws, `73.3 MB` RAM.
  - `--auto-phase12-test` (Day/Night/Rain): `5/5` PASS — `109.3 FPS` avg, `517` max draws, `73.2 MB` RAM.
  - `--auto-phase95-gameplay` (Car Drive): `8/8` PASS — `114.0 FPS` avg, `759` max draws, `73.7 MB` RAM.

---

## 6. Known Limitations

- The map uses a fixed-center zoomable canvas (`60%–260%`) rather than click-and-drag panning.
- The 18-node road graph routes along major intersections and connects straight-line from the nearest intersection to off-road points.
