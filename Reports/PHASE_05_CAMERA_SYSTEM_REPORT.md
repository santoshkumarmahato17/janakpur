# Phase 05 Camera System Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Phase:** Phase 5 — Player Controller and Camera Systems  
**Script:** `D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype\scripts\third_person_camera.gd`

---

## 1. Camera Architecture

The camera rig (`CameraPivot` → `SpringArm3D` → `Camera3D`) is separated into its own modular script (`third_person_camera.gd`) so camera logic stays independent of player physics.

### Implemented Features
- **Mouse-Controlled Orbit:** Horizontal yaw (`rotation.y`) and clamped vertical pitch (`spring_arm.rotation.x`, `-45°` to `+35°`) controlled by mouse motion when captured.
- **Smooth Camera Movement:** Uses `lerp_angle()` (`rotation_smoothness = 16.0`) and `lerpf()` (`follow_smoothness = 12.0`) so camera turns, height changes, and zoom transitions feel smooth rather than snappy/jerky.
- **Adjustable Sensitivity:** Exposed `@export var mouse_sensitivity: float = 0.0025` in the Inspector.
- **Adjustable Distance & Zoom:** Exposed `camera_distance` (`5.5m` default), clamped between `min_distance` (`2.5m`) and `max_distance` (`10.0m`), adjustable live with the **Mouse Wheel** or `set_camera_distance()`.
- **Adjustable Height:** Exposed `camera_height` (`1.4m` default), adjustable via Inspector or `set_camera_height()` (`0.5m`–`3.5m`).
- **Building Collision Prevention:** `SpringArm3D` uses `collision_mask = 1` (buildings and ground) and `margin = 0.25`, while the Player sits on `collision_layer = 2`. This guarantees the camera pulls inward automatically near walls/buildings and never clips through them or collides with the player's own capsule.

---

## 2. Performance Notes

- Uses Godot's built-in `SpringArm3D` single-arm sweep rather than multiple custom raycasts per frame.
- `Camera3D.far` is conservatively capped at `400.0m` for the `800m × 800m` Compatibility-renderer prototype.
