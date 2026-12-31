# Phase 07 Vehicle System Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Phase:** Phase 7 — Vehicle System, Driving & Physics  
**Vehicle Scene:** `D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype\scenes\prototype_car.tscn`  
**Vehicle Script:** `D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype\scripts\prototype_car.gd`

---

## 1. Modular Vehicle Architecture

- **Scene Isolation:** `PrototypeCar` is a standalone, reusable `.tscn` scene instanced inside `scenes/main_test.tscn` at `(18, 0.35, 3)` on `MainAvenue_EW` near Janak Chowk, facing West toward Janaki Mandir.
- **Original Placeholder Geometry:**
  - `ChassisMesh` (`1.95m × 0.60m × 4.30m` silver-white sedan body)
  - `CabinMesh` (`1.68m × 0.56m × 2.10m` dark-tinted cabin top)
  - `4 × Wheels` (`Wheel_FL`, `Wheel_FR`, `Wheel_RL`, `Wheel_RR` with `0.36m` radius `CylinderMesh` tires; front wheels steer visually and all 4 spin proportionally to speed)
  - `Headlight_L/R` (warm white emissive) and `Taillight_L/R` (red, brightens when braking/reversing)
  - `CollisionShape3D` (`1.95m × 1.25m × 4.30m` box on `collision_layer = 4`, `collision_mask = 5`)
  - `CameraPivot` (reusing modular `scripts/third_person_camera.gd`, distance `7.0m`, height `2.0m`, zoom `4.0m–13.0m`)
  - `InteractionArea` (`Area3D` sphere radius `3.8m` detecting Player on layer `2`)

---

## 2. Vehicle Controls & HUD

| Control | Action |
| :--- | :--- |
| `W` | Accelerate |
| `S` | Brake (when moving forward) / Reverse (when stopped) |
| `A / D` | Steer Left / Right |
| `Space` | Handbrake |
| `E` | Enter / Exit Vehicle |
| `R` | Reset Vehicle Position (uprights car) |
| `Mouse / Wheel` | Orbit / Zoom Vehicle Camera |
| `Escape` | Release / Capture Mouse Cursor |

**HUD (`scripts/benchmark_hud.gd`):** Displays speed in `km/h`, gear (`N`, `DRIVE`, `REVERSE`), vehicle state (`PARKED`, `IDLE`, `DRIVING`, `BRAKING`, `HANDBRAKE`), and driving instructions.
