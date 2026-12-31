# Phase 09 Vehicle AI Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Phase:** Phase 9 — Vehicle Traffic System & Road AI

---

## 1. AI State Machine (`traffic_vehicle.gd`)

Implemented deterministic states (`enum AIState`):
- `IDLE`: No route assigned.
- `ACCELERATING`: Smoothly ramping speed (`6.5 m/s²`) toward target speed.
- `CRUISING`: Maintaining route cruise speed on straight roads.
- `TURNING`: Automatically reduces target speed to `55%` when steering angle exceeds `0.32 rad`.
- `BRAKING`: Decelerating (`14.0 m/s²`) for an obstacle or red/yellow signal; activates brake lights.
- `STOPPED`: Halted at safe distance (`< 5.5m` from obstacle or at stop line); brake lights active.
- `WAITING`: Timed wait state.

---

## 2. Distance, Obstacle & Pedestrian Safety

- **Single Forward `RayCast3D` (`9.5m`, `collision_mask = 15`):**
  - Detects World/Buildings (`1`), Player (`2`), Player Car & AI Vehicles (`4`), and Pedestrian NPCs (`8`).
  - Slows to `40%` at `< 9.5m` and brakes to full stop at `< 5.5m`.
  - Resumes automatically once `PrototypeCar`, pedestrian, or ahead AI vehicle clears.
- **Stuck Detection & Recovery:** If supposed to move (`target_speed > 1.0`) but stationary (`< 0.002 m²` delta) for `> 4.0s`, advances to the next waypoint to prevent permanent deadlocks.

---

## 3. Known Limitations

- Traffic routes are **approximate prototype loops** on Phase 6 roads, not yet derived from real-world Janakpur one-way/lane data.
- Vehicles follow deterministic waypoint loops rather than dynamic lane-changing.
