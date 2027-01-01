# PHASE 26 REPORT — JANAKPUR RAILWAY SYSTEM, TRAIN AI & STATION INTEGRATION

**Project:** JANAKPUR OPEN WORLD  
**Engine:** Godot 4.8 Standard Edition (GDScript, Compatibility Renderer)  
**Hardware:** HP 255 G8 Notebook PC (AMD Ryzen 5 5500U, 8 GB DDR4 RAM, Integrated AMD Radeon Graphics)  

---

## 1. Backup Created
- `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_26_PreRailway\` (79 files verified).

---

## 2. Files Created & Modified

### New Modular Railway Scripts (`scripts/railway/`)
1. **[railway_track.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/railway/railway_track.gd)**:
   - Builds the 660 m East–West railway corridor along `z = -235.0` (`x = -330.0` to `+330.0`), clear of all landmarks, ponds, airport, and buildings.
   - Uses `MultiMeshInstance3D` for instanced timber sleepers, shared steel/ballast materials, `StaticBody3D` trackbed collision, a road-level crossing deck at `MainAvenue_NS` (`x = 0`), and trackside signal posts.
   - Supports rain wetness roughness adjustments.
2. **[railway_station.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/railway/railway_station.gd)**:
   - Builds the procedural **Janakpur Dham Railway Station** at `Vector3(120.0, 0.0, -248.0)` with cream/terracotta/gold locally inspired architecture, central dome & spire, `JANAKPUR DHAM RAILWAY STATION` signboard, animated railway clock, ticket counter, info kiosk, raised 58 m platform with yellow safety line, canopy roof with pillars, benches, and 3 night-controlled `OmniLight3D` platform lights.
3. **[railway_crossing.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/railway/railway_crossing.gd)**:
   - Placed at `MainAvenue_NS` × track (`Vector3(0.0, 0.0, -235.0)`).
   - Animates dual crossing barriers (`78°` open to `0°` closed), flashes red warning lamps, plays 3D crossing bell chimes when the player is nearby, and exposes `get_state_for_direction()` / `is_closed` for road traffic and pedestrians.
4. **[passenger_train.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/railway/passenger_train.gd)**:
   - Builds 1 locomotive + 2 passenger coaches with bogies, rotating wheelsets, couplings, windows, animated platform-side doors, night `SpotLight3D` headlight, tail light, and a `TrainRideCamera`.
   - Implements a 5-state AI (`ACCELERATING`, `CRUISING`, `BRAKING`, `STOPPED_AT_STATION`, `DEPARTING`) serving `STATION_STOP_X = 132.0` (`Coach 1` aligned with `x = 117.2` on the `x = 120.0` platform) with push-pull shuttle turnaround at corridor ends.
   - Enforces safe boarding only while `STOPPED_AT_STATION` with `doors_open` and on foot, and safe exit onto `PLATFORM_SPAWN_POS = Vector3(120.0, 1.35, -240.5)`.
5. **[railway_manager.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/railway/railway_manager.gd)**:
   - Coordinates `RailwayTrack`, `RailwayStation`, `RailwayCrossing`, and 1 active `PassengerTrain`, plus `DayNightManager`, `WeatherManager`, and `AudioManager` integration.

### Modified Integration Files
- **[main_test.tscn](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scenes/main_test.tscn)**: Added `RailwayManager` node.
- **[traffic_manager.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/traffic_manager.gd)**: Registered `RailwayCrossing` as a signal so AI traffic stops cleanly before `z = -235` when barriers are closed and resumes when reopened.
- **[pedestrian_npc.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/pedestrian_npc.gd)**: Pedestrians near `Vector3(0, 0, -235)` yield (`NPCState.WAITING`) while `RailwayManager.is_crossing_closed()` is true.
- **[navigation_manager.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/navigation/navigation_manager.gd)** & **[world_map.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/navigation/world_map.gd)**: Added road-graph nodes `18` (`Railway Crossing`) and `19` (`Janakpur Railway Station`), track/station rendering, and live `TRAIN` position marker on the World Map.
- **[player_controller.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/player_controller.gd)** & **[benchmark_hud.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/benchmark_hud.gd)**: Added `E` station schedule / train boarding / train exit handling, HUD prompts, `--auto-phase26-test`, and `--auto-phase26-visuals`.
- **[save_manager.gd](file:///D:/JANAKPUR_OPEN_WORLD/Prototype/Janakpur_PC_Prototype/scripts/save/save_manager.gd)**: Saves `Vector3(120.0, 1.35, -240.5)` if the player saves while riding the train.

---

## 3. Automated Test & Performance Results

### Phase 26 Automated Verification (`--auto-phase26-test`)
- `P26_STATION_TRACK_OK: true`
- `P26_TRAIN_MOVE_OK: true`
- `P26_COACHES_FOLLOW_OK: true`
- `P26_STATION_STOP_DOORS_OK: true`
- `P26_DEPARTURE_OK: true`
- `P26_CROSSING_SAFETY_OK: true`
- `P26_BOARD_EXIT_RESTRICT_OK: true`
- `P26_MAP_GPS_OK: true`
- `P26_AUDIO_ENV_SAVE_OK: true`
- **Performance:** `P26_AVG_FPS: 51.4` | `P26_MAX_DRAWS: 667` | `P26_LAST_FRAME_MS: 23.50 ms` | `P26_STATIC_MEM_MB: 82.7 MB`

### Regression Suite (All Passed, Exit Code 0)
- `--auto-phase25-test`: PASS (`28.7` avg FPS, `645` max draws, `82.8 MB` static RAM)
- `--auto-phase24-test`: PASS (`95.7` avg FPS, `598` max draws, `83.1 MB` static RAM)
- `--auto-phase23-test`: PASS (`101.1` avg FPS, `598` max draws, `82.7 MB` static RAM)
- `--auto-phase22-test`: PASS (`bal=710`, `645` max draws, `82.6 MB` static RAM)
- `--auto-phase21-test`: PASS (`645` max draws, `82.9 MB` static RAM)
- `--auto-phase20-test`: PASS (`645` max draws, `82.9 MB` static RAM)
- `--auto-phase19-test`: PASS (`645` max draws, `82.9 MB` static RAM)
- `--auto-phase18-soak`: PASS (`96.9` avg FPS, `863` max draws, `1865` samples, `82.7 -> 83.6 MB`)
- `--auto-phase17-test`: PASS (`32.2` avg FPS, `669` max draws, `83.0 MB` static RAM)
- `--auto-phase16-test`: PASS (`64.6` avg FPS, `803` max draws, `score=250`)
- `--auto-phase15-test`: PASS (`101.3` avg FPS, `598` max draws, `82.9 MB` static RAM)
- `--auto-phase13-test`: PASS (`88.1` avg FPS, `812` max draws, `83.3 MB` static RAM)
- `--auto-phase14-test`: PASS (`93.0` avg FPS, `645` max draws, `83.1 MB` static RAM)
- `--auto-phase9-test`: PASS (`97.8` avg FPS, `665` max draws, `83.0 MB` static RAM)

---

## 4. Visual Verification (`Reports/Screenshots_Phase26/`)
All 10 screenshots captured via `--auto-phase26-visuals` and inspected:
1. `01_station_exterior.png` — Janakpur Dham Railway Station exterior, dome, clock, signboard, canopy, and tracks
2. `02_station_platform.png` — Platform deck, safety line, canopy pillars, benches
3. `03_railway_tracks.png` — Instanced sleepers, steel rails, ballast, crossing deck
4. `04_train_locomotive.png` — Crimson/gold locomotive with cab windshield, headlight, and bogies
5. `05_passenger_coaches.png` — Coupled passenger coaches with windows and platform-side doors
6. `06_train_at_station.png` — Full train stopped cleanly along the station platform
7. `07_train_moving.png` — Train cruising along the track approaching the crossing
8. `08_railway_crossing_warning.png` — Barriers lowered horizontally across `MainAvenue_NS` with red warning lights active
9. `09_night_station.png` — Nighttime station platform lighting and illuminated train headlight
10. `10_train_rainy_weather.png` — Train operating in heavy rain weather

---

## 5. Known Issues & Limitations
- The railway uses a single straight East–West 660 m shuttle corridor (`z = -235.0`) with push-pull turnaround at corridor ends rather than a full-city loop, keeping it clear of all existing Phase 6–25 roads, landmarks, ponds, and airport.
- Station building and train use lightweight procedural geometry and shared materials to remain within the HP 255 G8 integrated graphics budget.
