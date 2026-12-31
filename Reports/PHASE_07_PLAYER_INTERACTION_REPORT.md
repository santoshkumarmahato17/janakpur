# Phase 07 Player Interaction & Camera Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Phase:** Phase 7 — Vehicle System, Driving & Physics

---

## 1. Enter / Exit Flow

1. **Approach & Prompt:** When the on-foot player is within `4.2m` of `PrototypeCar`, `benchmark_hud.gd` sets `player.nearby_vehicle = car` and displays `>>> Press [E] to Enter Vehicle <<<`.
2. **Enter (`E`):**
   - `car.enter_vehicle(player)` sets `is_occupied = true`.
   - `player.set_vehicle_occupied(true)` hides the player mesh, disables `CollisionShape3D`, pauses on-foot `_physics_process`, and deactivates `player_camera`.
   - `car.vehicle_camera.current = true` activates the vehicle's `CameraPivot` (`third_person_camera.gd`).
3. **Exit (`E`) with Safe-Exit Obstacle Check:**
   - `_find_safe_exit_position()` runs a `PhysicsShapeQueryParameters3D` check (matching the player's `CapsuleShape3D` against `collision_mask = 1` buildings/obstacles) across 5 candidate local offsets: Left (`-2.3m`), Right (`+2.3m`), Behind (`+3.2m`), Front (`-3.2m`), and Above (`+2.4m`) fallback.
   - Places the player at the first clear spot (preventing exiting inside buildings), re-enables visibility/collision/physics, and switches the camera back to `player_camera`.

---

## 2. Vehicle Camera Behavior

- Reuses modular `scripts/third_person_camera.gd` with vehicle-tuned defaults: `camera_distance = 7.0m` (`4.0m–13.0m` zoom), `camera_height = 2.0m`, `follow_smoothness = 10.0`, and `SpringArm3D` (`collision_mask = 1`, `margin = 0.3`) to prevent clipping through buildings.
