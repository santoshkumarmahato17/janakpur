# PHASE 29 REPORT — ADVANCED TRAFFIC REALISM, PUBLIC TRANSPORT & DYNAMIC CITY LIFE

**Project:** JANAKPUR OPEN WORLD  
**Engine:** Godot 4.8 Standard Edition (GDScript, Compatibility Renderer)  
**Hardware:** HP 255 G8 Notebook PC (AMD Ryzen 5 5500U, 8 GB DDR4 RAM, Integrated AMD Radeon Graphics)  

---

## 1. Backup Created
- `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_29_PreDynamicCityLife\` (84 files verified).

---

## 2. New Public Transport Vehicles & Traffic AI Upgrades

1. **Original Procedural Public Transport ([vehicle_mesh_builder.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/vehicle_mesh_builder.gd))**:
   - Added `populate_public_transport()` supporting two locally inspired public transport vehicles:
     - `CITY_BUS` (`7.4 m` long, `2.3 m` wide, saffron/blue livery, panoramic windshield, side passenger windows, front/rear passenger doors, roof rack & vent, headlights, brake/reverse lights, number plates, and 4 animated wheels, merged via `_merge_static_parts`).
     - `MINIBUS` (`5.0 m` long, `1.98 m` wide, green/blue livery, side windows, sliding passenger door, roof carrier, lights, and 4 animated wheels).
2. **Traffic AI & Corridor Upgrades ([traffic_vehicle.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/traffic_vehicle.gd), [traffic_manager.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/traffic_manager.gd))**:
   - Added `CITY_BUS` (`9.2 m/s`) and `MINIBUS` (`10.2 m/s`) configurations, scaled `CollisionShape3D` bounds, front-bumper `ForwardRay` offsets (`-3.7` / `-2.55`), and vehicle-specific following/stopping distances (`stop_gap = 7.2 m` / `5.8 m`, `slow_gap = 12.5 m` / `10.0 m`).
   - Added **Route 3: MainAvenue_NS Public Transport Corridor** (`z = -210..+215`, crossing Janak Chowk and the Phase 26 Railway Crossing) and expanded active traffic pool to `7` vehicles (`Sedan`, `E-Rickshaw`, `Motorcycle`, `Hatchback`, `Delivery`, `City Bus`, `Minibus`) with `260 m` distance-based activation/deactivation.
3. **Pedestrian & Market Activity ([npc_manager.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/npc_manager.gd), [pedestrian_npc.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/pedestrian_npc.gd))**:
   - Expanded NPC pool from `10` to `12` with `Bikash` (Railway Station platform commuter) and `Sunita` (Market Bazaar shopper).
   - Added crosswalk intersection pause (`0.7–1.3 s` `NPCState.WAITING`) alongside vehicle yielding and closed railway-crossing yielding.
4. **Test & Visual Hooks ([player_controller.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/player_controller.gd), [benchmark_hud.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/benchmark_hud.gd))**:
   - Added `--auto-phase29-test` and `--auto-phase29-visuals` (4 screenshots in `Reports/Screenshots_Phase29/`).

---

## 3. Automated Test & 30-Second Benchmark Results

### Phase 29 Automated Verification (`--auto-phase29-test`)
- `P29_CITY_BUS_ACTIVE_MOVE: true`
- `P29_MINIBUS_ACTIVE_MOVE: true`
- `P29_TRAFFIC_COUNT: 7 (active=5) ok=true`
- `P29_NPC_COUNT: 12 (active=9) ok=true`
- `P29_AVG_FPS: 36.8` | `P29_MAX_DRAWS: 718` | `P29_LAST_FRAME_MS: 56.57 ms` | `P29_STATIC_MEM_MB: 84.5 MB`

### 30-Second Post-Warmup Benchmark (`--auto-phase27-5-test`)

| Preset | Phase 28 (Avg FPS / 1% Low / Max Draws) | Phase 29 (Avg FPS / 1% Low / Max Draws) |
|---|---|---|
| **LOW** | `216.8` / `83.0` / `388` | `203.4` / `80.0` / `413` |
| **MEDIUM** | `93.8` / `52.0` / `761` | `74.9` / `51.0` / `812` |
| **HIGH** | `78.9` / `69.0` / `798` | `78.9` / `67.0` / `906` |

- **Final Frame Time & Static RAM:** `27.53 ms` | `85.5 MB`

---

## 4. Visual Verification (`Reports/Screenshots_Phase29/`)
All 4 Phase 29 screenshots captured and inspected:
1. `01_city_bus.png` — Saffron-and-crimson City Bus on Main Avenue
2. `02_minibus.png` — Blue-and-green Minibus on Main Avenue
3. `03_janak_chowk_traffic.png` — Multi-vehicle Janak Chowk traffic (City Bus, Minibus, Sedan, E-Rickshaw, Motorcycle, Police Car, Pedestrians)
4. `04_market_street_activity.png` — Market sidewalk pedestrian activity

---

## 5. Regression Suite (All Passed, Exit Code 0)
- `--auto-phase27-test`: PASS (`17.6` avg FPS, `981` max draws, `84.6 MB`)
- `--auto-phase26-test`: PASS (`34.9` avg FPS, `740` max draws, `84.8 MB`)
- `--auto-phase25-test`: PASS (`70.2` avg FPS, `746` max draws, `84.7 MB`)
- `--auto-phase24-test`: PASS (`97.1` avg FPS, `674` max draws, `84.6 MB`)
- `--auto-phase23-test`: PASS (`125.8` avg FPS, `674` max draws, `84.9 MB`)
- `--auto-phase22-test`: PASS (`bal=710`, `718` max draws, `84.5 MB`)
- `--auto-phase21-test`: PASS (`15.7` avg FPS, `718` max draws, `84.5 MB`)
- `--auto-phase20-test`: PASS (`11.6` avg FPS, `718` max draws, `84.8 MB`)
- `--auto-phase19-test`: PASS (`4.8` avg FPS, `718` max draws, `84.8 MB`)
- `--auto-phase18-soak`: PASS (`72.9` avg FPS, `47.0` 1% low, `1032` max draws, `1401` samples, `84.5 -> 85.6 MB`)
- `--auto-phase17-test`: PASS (`28.9` avg FPS, `727` max draws, `84.9 MB`)
- `--auto-phase16-test`: PASS (`68.8` avg FPS, `935` max draws, `score=250`)
- `--auto-phase15-test`: PASS (`150.2` avg FPS, `674` max draws, `84.8 MB`)
- `--auto-phase13-test`: PASS (`72.8` avg FPS, `943` max draws, `85.4 MB`)
- `--auto-phase14-test`: PASS (`130.2` avg FPS, `718` max draws, `85.0 MB` — `12` NPCs)
- `--auto-phase9-test`: PASS (`82.2` avg FPS, `723` max draws, `84.9 MB` — `7` traffic vehicles)

---

## 6. Remaining Limitations
- Public transport buses and minibuses operate as AI traffic rather than player-boardable buses (only the Phase 26 Passenger Train and Phase 7–24 player vehicles are enterable).
- Traffic and NPC counts (`7` vehicles + `12` pedestrians + `5` police/emergency units) are capped to maintain `74+` avg FPS on `MEDIUM` for the HP 255 G8 integrated Radeon Graphics.
