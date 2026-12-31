# Phase 07 Driving Physics Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Phase:** Phase 7 — Vehicle System, Driving & Physics

---

## 1. `VehicleBody3D` Evaluation vs. Chosen Alternative

During Phase 7, we first implemented and tested Godot 4.8's built-in `VehicleBody3D` + `VehicleWheel3D` in `Janakpur_PC_Prototype`:
- **Actual Test Result with `VehicleBody3D`:** Even after tuning (`mass = 650 kg`, `max_engine_force = 3400`, raised chassis clearance), `VehicleBody3D` only reached **`4.02 – 4.79 km/h`** in 2.2 seconds on flat `BoxShape3D` ground and failed to steer or reverse reliably in `GodotPhysics3D`.
- **Decision (Documented Alternative):** Replaced `VehicleBody3D` with a **deterministic `CharacterBody3D` arcade-simulation vehicle controller** (`prototype_car.gd`), keeping `move_and_slide()`, gravity, floor detection (`floor_max_angle = 45°`), and visual wheel spin/steering.

---

## 2. Implemented Physics Behavior

- **Acceleration & Top Speed:** Smooth acceleration (`12.0 m/s²`) capped at `75.0 km/h` forward and `35.0 km/h` in reverse (`9.0 m/s²`).
- **Braking & Coasting:** Dedicated `brake_deceleration` (`24.0 m/s²`), `handbrake_deceleration` (`34.0 m/s²`), and natural `coast_friction` (`5.5 m/s²`) when throttle is released.
- **Steering & Stability:** Speed-scaled turning (`turn_rate_rad = 2.2`, `max_steer_deg = 32°`) that only steers while moving and reverses steering direction in reverse gear—preventing spinouts and curb-flipping on `0.12m` sidewalks.
- **Building & Obstacle Collision:** `move_and_slide()` cleanly stops and damps speed (`_forward_speed *= 0.25`) on wall impacts without tunneling or physics explosions.
- **Reset (`R`):** Zeros velocity and uprights pitch/roll (`global_rotation.x = 0, z = 0`).

---

## 3. Known Limitations

- Uses simplified arcade-sim physics rather than per-wheel physical spring compression (intentional trade-off for 100% stability on low-end hardware and future Android).
- Only one 4-wheeled car prototype is implemented so far (bikes/e-rickshaws/traffic are reserved for future phases).
