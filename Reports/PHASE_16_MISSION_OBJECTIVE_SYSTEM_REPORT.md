# Phase 16 Open World Mission & Objective System Report — JANAKPUR OPEN WORLD

**Date:** 2027-01-01  
**Phase:** Phase 16 — Open World Mission & Objective System  
**Renderer:** Godot 4.8 Standard Edition — Compatibility (`gl_compatibility`)  
**Hardware:** HP 255 G8 (AMD Ryzen 5 5500U, 8 GB RAM, Integrated AMD Radeon Graphics)

---

## 1. Backup & Architecture

- **Backup Created:** `D:\JANAKPUR_OPEN_WORLD\Backups\Phase_16_PreMissionSystem\` (`31` files from `scripts/` and `scenes/`).

### New & Modified Files
| File | Purpose |
| :--- | :--- |
| `scripts/missions/mission_objective.gd` | Reusable `MissionObjective` container supporting `TALK_TO_NPC`, `COLLECT_ITEM`, `GO_TO_LOCATION`, `DELIVER_TO_NPC`, `VEHICLE_DELIVERY`, `TIMED_CHALLENGE`, and `POLICE_EVENT`. |
| `scripts/missions/mission_data.gd` | Reusable `MissionData` state machine (`LOCKED`, `AVAILABLE`, `ACTIVE`, `COMPLETED`, `FAILED`, `CANCELLED`), reward tracking, duplicate-reward guard, and optional area bounds. |
| `scripts/missions/mission_trigger.gd` | Lightweight depth-tested 3D objective marker (ground ring + floating beacon + optional `PackageProp`) with `140–180m` distance culling and zero building bleed-through. |
| `scripts/missions/mission_manager.gd` | Event-driven `MissionManager` enforcing 1 active main mission, `0.2s` proximity checks, cancel/fail/restart support, and signal broadcasts. |
| `scenes/ui/mission_hud.tscn` & `scripts/missions/mission_hud.gd` | Signal-driven GTA-inspired Mission HUD (top-right mission panel, objective progress, score readout, and auto-fading center-top notification banner). |
| `scripts/player_controller.gd` | Integrated `E` mission offer/accept dialogue, package pickup, and destination delivery without conflicting with vehicle entry/exit. |
| `scripts/benchmark_hud.gd` & `scenes/main_test.tscn` | Integrated `MissionManager`, `MissionHUD`, package pickup prompt, `F10` cancel/restart hotkey, `--auto-phase16-test`, and `--auto-phase16-visuals`. |

---

## 2. First Playable Mission: "A Helpful Neighbour"

1. **Offer (`AVAILABLE`):** Yellow marker highlights **Deepak** (`NPC_09`) at the Janak Chowk market stall `(-24, 0.1, 12.2)`. Press `E` to talk, then `E` again to accept.
2. **Collect Package:** Lightweight parcel prop + marker ring spawns beside Deepak's stall `(-21.5, 0.1, 13.5)`. Walk in or press `E` on foot to collect.
3. **Travel to Destination:** Marker tracks **Kavita** (`NPC_08`) on Residential Street (`-160..-95, 0.1, 52`). Players can travel on foot or enter/exit `PrototypeCar`, `PrototypeMotorcycle`, or `PrototypeERickshaw` freely without losing mission progress.
4. **Deliver & Complete:** Interact (`E`) with Kavita on foot to deliver the parcel, award `+250 Score` (with duplicate-reward prevention), and display `MISSION PASSED!`.
5. **Cancel / Restart / Failure:** `F10` cancels an active mission or restarts `"helpful_neighbour"`. Leaving the `450m` mission area fails the mission cleanly without triggering wanted levels.

---

## 3. Visual Inspection (`Reports/Screenshots_Phase16/`)

- `01_mission_offer_deepak.png`: Deepak at Janak Chowk stall with marker, offer dialogue, and `AVAILABLE: A HELPFUL NEIGHBOUR` HUD panel.
- `02_package_pickup_marker.png`: Parcel prop + yellow ground ring + floating beacon beside the stall, `MISSION STARTED` banner, and `Objective (2/4)` HUD.
- `03_mission_completed_kavita.png`: Kavita on Residential Street, `MISSION PASSED! (+250 Score)` banner, `Score: 250`, and thank-you dialogue.

---

## 4. Automated Test & Performance Results (Actual)

- **Phase 16 Mission Test (`--auto-phase16-test`):**
  - `P16_INIT_AVAILABLE: true`, `P16_MISSION_START: true`, `P16_DUP_PREVENT: true`, `P16_HUD_UPDATE: true`, `P16_PKG_COLLECT: true`, `P16_VEH_PRESERVE: true`, `P16_DELIVER_COMPLETE: true (score=250)`, `P16_CANCEL_RESTART: true`, `0` script errors.
  - **`130.4 FPS` avg**, `678` max draws, `7.49 ms` last frame, `72.7 MB` static RAM.
- **Regression Suites (All `0` script errors):**
  - `--auto-phase15-test` (Police/Wanted): PASS — **`255.5 FPS`** avg, `472` max draws, `72.6 MB` RAM.
  - `--auto-phase9-test` (Traffic AI): `10/10` PASS — **`222.9 FPS`** avg, `537` max draws, `72.6 MB` RAM.
  - `--auto-phase13-test` (Moto/E-Rickshaw): `11/11` PASS — **`200.6 FPS`** avg, `709` max draws, `72.9 MB` RAM.
  - `--auto-phase14-test` (Pedestrians): `8/8` PASS — **`234.8 FPS`** avg, `517` max draws, `72.7 MB` RAM.
  - `--auto-phase12-test` (Day/Night/Rain): `5/5` PASS — **`156.4 FPS`** avg, `517` max draws, `72.6 MB` RAM.
  - `--auto-phase95-gameplay` (Car Drive): `8/8` PASS — **`184.6 FPS`** avg, `759` max draws, `72.7 MB` RAM.

---

## 5. Known Limitations

- The transient `BannerPanel` in `mission_hud.tscn` (`offset_top = 24.0`) briefly overlaps the top-left debug `StatsLabel` text while a 3.6s notification banner is visible.
- Future mission types (`VEHICLE_DELIVERY`, `TIMED_CHALLENGE`, `POLICE_EVENT`) have enum/data scaffolding in `MissionObjective` and `MissionData` but only `"helpful_neighbour"` is registered in Phase 16.
