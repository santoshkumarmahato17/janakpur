# Phase 08 Pedestrian AI Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Phase:** Phase 8 — NPC System & Pedestrian AI

---

## 1. AI State Machine

Implemented in `pedestrian_npc.gd` (`enum NPCState`):
- `IDLE`: Stationary, zero horizontal velocity.
- `WALKING`: Moves along waypoint segments at `1.65 m/s` toward the next waypoint.
- `TURNING`: Smoothly rotates (`lerp_angle`) when angle difference exceeds `0.65 rad` at corners/intersections.
- `WAITING`: Pauses occasionally at waypoints (`25%` chance, `1.2–2.8s`) before resuming `WALKING`.
- `INTERACTING`: Stops walking and turns to face the player during dialogue.

---

## 2. Pedestrian Routes (Separate from Vehicle Lanes)

All 8 routes in `npc_manager.gd` are placed on Phase 6 **sidewalks, plazas, and pond ghats**:
1. `JanakiMandir_Plaza_Loop` (open plaza clear of Janaki Mandir & Vivah Mandap)
2. `MainAvenue_North_Sidewalk` (`z = -9.0` raised sidewalk)
3. `MainAvenue_South_Sidewalk` (`z = +9.0` raised sidewalk along market shops)
4. `MainAvenue_NS_East_Sidewalk` (`x = +9.0` raised sidewalk)
5. `RamMandir_Perimeter` (walkway around Ram Mandir)
6. `DhanushSagar_Ghat_Walk` (stepped ghats along Dhanush Sagar)
7. `GangaSagar_Ghat_Walk` (stepped ghats along Ganga Sagar)
8. `VivahMandap_Plaza_Edge` (plaza edge near Vivah Mandap)

---

## 3. Obstacle Avoidance & Safety

- Forward `RayCast3D` (`1.6m`, `collision_mask = 5`) detects buildings and vehicles ahead and steers sideways.
- Anti-stuck timer (`2.2s`) reverses route direction if an NPC is blocked.
- `collision_mask = 1` prevents walking through buildings while avoiding expensive NPC-to-NPC physics solving.
