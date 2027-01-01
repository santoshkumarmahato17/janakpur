# Phase 24 Helicopter System, Flight Physics & Landing Mechanics Report — JANAKPUR OPEN WORLD

**Date:** 2027-01-01  
**Phase:** Phase 24 — Helicopter System, Flight Physics & Landing Mechanics  
**Renderer:** Godot 4.8 Standard Edition — Compatibility (`gl_compatibility`)  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB RAM, Integrated AMD Radeon Graphics)

---

## 1. Backup & Architecture

- **Backup Created:** `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_24_PreHelicopter\` (`70` files).

### New & Modified Files
| File | Purpose |
| :--- | :--- |
| `scripts/helicopter_mesh_builder.gd` | Procedural civilian helicopter (`CabinLower`, `CabinUpper`, `NosePod`, `EngineHousing`, `TailBoom`, `TailFin`, `TailHoriz`, grounded `Skids`, `Windshield`/side windows, interior seats/dash, 4-blade `MainRotorPivot`, 2-blade `TailRotorPivot`, nav & landing lights). |
| `scripts/audio/helicopter_audio.gd` & `scripts/audio/audio_manager.gd` | Spatial 3D `heli_rotor`, `heli_tail`, wind rush (`plane_wind`), touchdown (`plane_touchdown`), and engine shutdown. |
| `scenes/helicopter.tscn` & `scripts/helicopter.gd` | `CharacterBody3D` arcade helicopter controller with rotor spool-up/down, collective climb/descend, hover stabilization, forward/backward/strafe flight, yaw, visual pitch/roll tilt, ground-only `E` exit, `R` reset, airspace keep-in, and collision-protected 3D camera. |
| `scripts/janakpur_world_builder.gd` | Added 3 safe open helipads: `Helipad_Airport` (`(35, 0.055, 282)`), `Helipad_JanakChowk` (`(32, 0.03, -48)`), and `Helipad_PondGhats` (`(175, 0.03, 185)`). |
| `scenes/main_test.tscn`, `scripts/save/save_manager.gd`, `scripts/benchmark_hud.gd`, `scripts/player_controller.gd` | Placed `PrototypeHelicopter` at `Helipad_Airport`, clamped saved player spawn height to ground (`y = 0.8`) when saving inside aircraft, added `JANAKPUR HELICOPTER HUD`, and added `--auto-phase24-test` + `--auto-phase24-visuals`. |

---

## 2. Helicopter Controls

- **`W` / `S`:** Forward / backward flight
- **`A` / `D`:** Strafe left / right
- **`Arrow Up` / `Arrow Down`:** Climb / descend
- **`Arrow Left` / `Arrow Right`:** Yaw left / right
- **`Space`:** Landing brake / hover stabilize
- **`E`:** Enter / exit (ground-only when stopped)
- **`R`:** Reset to Airport Helipad when safe

---

## 3. Visual Inspection (`Reports/Screenshots_Phase24/`)

All 10 screenshots were captured and inspected:
1. `01_helicopter_parked_airport.png` — Helicopter parked on `Helipad_Airport` apron with terminal & runway visible.
2. `02_helicopter_front.png` — Front view showing nose pod, windshield, skids, and 4-blade rotor.
3. `03_helicopter_side.png` — Side profile showing grounded skids, gold accent stripe, tail boom, and tail rotor.
4. `04_helicopter_cockpit.png` — Cockpit view over dashboard & windshield toward Ram Mandir.
5. `05_helicopter_rotor_spinning.png` — `JANAKPUR HELICOPTER HUD` (`Rotor: 100% | LANDED`) with spinning rotors.
6. `06_helicopter_vertical_takeoff.png` — Vertical climb at `6.5m` altitude above `Helipad_Airport`.
7. `07_helicopter_hovering.png` — Stable hover (`0.0 km/h`, `18.0m` altitude, `+0.0 m/s` V/S).
8. `08_helicopter_flying_janakpur.png` — Flying at `58.5 km/h`, `42.0m` altitude over Janak Chowk, Ram Mandir, and `Helipad_JanakChowk`.
9. `09_helicopter_landing.png` — Descending onto `Helipad_JanakChowk` (`2.9m` altitude).
10. `10_helicopter_parked_after_landing.png` — Landed cleanly on `Helipad_JanakChowk` (`0.0 km/h`).

---

## 4. Automated Test & Regression Results (Actual)

### Phase 24 Helicopter Tests (`--auto-phase24-test`, `0` Script Errors)
- `P24_ENTER_CTRL_SWITCH: true`
- `P24_ROTORS_SPIN: true`
- `P24_TAKEOFF_CLIMB: true (max_alt=15.9m)`
- `P24_HOVER_STAB: true`
- `P24_MOVE_YAW: true`
- `P24_LAND_EXIT_RESET: true`
- `P24_AUDIO_OK: true`
- **`204.8 FPS` avg**, `559` max draws, `6.57 ms` last frame, `79.2 MB` static RAM.

### Regression Suites After Phase 24 (All `0` Script Errors)

| Test Suite | Avg FPS | Max Draws | Last Frame (ms) | Static RAM | Status |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `--auto-phase23-test` (Airplane) | `260.4` | `485` | `8.98` | `79.1 MB` | PASS |
| `--auto-phase22-test` (Economy/Shops) | `13.0` | `527` | `19.13` | `79.0 MB` | PASS |
| `--auto-phase21-test` (Visuals/Sky) | `29.7` | `527` | `16.87` | `79.0 MB` | PASS |
| `--auto-phase20-test` (Audio) | `31.7` | `527` | `17.69` | `79.0 MB` | PASS |
| `--auto-phase19-test` (Save/Load) | `2.0` | `527` | `360.83` | `79.0 MB` | PASS |
| `--auto-phase17-test` (Map/GPS) | `88.6` | `547` | `15.38` | `79.1 MB` | 9/9 PASS |
| `--auto-phase16-test` (Missions) | `131.2` | `676` | `9.71` | `79.2 MB` | 8/8 PASS |
| `--auto-phase15-test` (Police/Wanted) | `204.9` | `485` | `6.73` | `79.0 MB` | 8/8 PASS |
| `--auto-phase13-test` (Moto/E-Rickshaw) | `153.8` | `709` | `7.65` | `79.4 MB` | 11/11 PASS |
| `--auto-phase14-test` (Pedestrians) | `194.1` | `527` | `17.38` | `79.5 MB` | 8/8 PASS |
| `--auto-phase9-test` (Traffic AI) | `204.5` | `547` | `6.81` | `79.1 MB` | 10/10 PASS |
| `--auto-phase95-gameplay` (Car Drive) | `180.1` | `773` | `9.05` | `79.2 MB` | 8/8 PASS |

---

## 5. Known Limitations

- Helicopter flight uses a stable arcade collective/hover model (`CharacterBody3D`) rather than full cyclic/swashplate aerodynamics.
- When saving while flying an aircraft, `SaveManager` safely restores the player on the ground beside the parked aircraft rather than mid-air.
