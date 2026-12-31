# Phase 09 Traffic Signal Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Phase:** Phase 9 — Vehicle Traffic System & Road AI  
**Scene & Script:** `scenes/traffic_signal.tscn`, `scripts/traffic_signal.gd`

---

## 1. Controlled Intersections

Two reusable `TrafficSignal` instances are placed at main `MainAvenue_EW` intersections (clear of `JanakChowk` monument):
1. `Signal_JanakiApproach` at `(-135, 0, 0)`
2. `Signal_PondRingWest` at `(45, 0, 0)`

---

## 2. Signal States & Occupancy Logic

- **States:** `GREEN` (`7.0s`), `YELLOW` (`2.0s`), `RED` (`9.0s`), alternating cleanly between East-West (`ew_state`) and North-South (`ns_state`) axes with emissive `RedLight`, `YellowLight`, and `GreenLight` bulbs.
- **Approach & Stop Check (`_should_stop_for_signal`):** Vehicles approaching within `8.5m–17.0m` along the signal axis stop on `RED` or `YELLOW` and proceed on `GREEN`.
- **Occupied-Intersection Check:** `OccupancyArea` (`13m × 3m × 13m` `Area3D` on `collision_mask = 4`) tracks vehicles inside the intersection; approaching vehicles wait if another vehicle is already inside.
