# Phase 08 NPC System Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Phase:** Phase 8 — NPC System & Pedestrian AI  
**NPC Scene:** `D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype\scenes\pedestrian_npc.tscn`  
**NPC Script:** `D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype\scripts\pedestrian_npc.gd`  
**NPC Manager:** `D:\JANAKPUR_OPEN_WORLD\Prototype\Janakpur_PC_Prototype\scripts\npc_manager.gd`

---

## 1. Modular NPC Architecture

- **Reusable Character Scene (`PedestrianNPC`):**
  - `CharacterBody3D` (`collision_layer = 8`, `collision_mask = 1`) with `CapsuleShape3D` (`radius = 0.32m`, `height = 1.7m`).
  - Procedural human-shaped geometry under `VisualRoot`: `Torso`, `Head`, `LeftArmPivot/LeftArm`, `RightArmPivot/RightArm`, `LeftLegPivot/LeftLeg`, `RightLegPivot/RightLeg`.
  - Variations via `configure_appearance()`: subtle height scaling (`0.93`–`1.05`), diverse names, and a shared pool of Maithili/Janakpur-inspired clothing materials (white kurta, saffron/ochre, sky blue, maroon, olive, mustard).
- **NPC Manager (`NPCManager`):**
  - Pre-allocates and pools `max_active_npcs = 10` (configurable `8–12+`) across 8 pedestrian routes.
  - Checks player distance every `0.5s`; deactivates NPCs beyond `220m` (`visible = false`, physics & collision disabled) and reactivates them when the player approaches.

---

## 2. Procedural Animation System

- **No External Animation Files:** Driven in `_update_procedural_animation(delta)` inside `pedestrian_npc.gd`:
  - `WALKING` / `TURNING`: Sinusoidal alternating leg swing (`±0.55 rad`), opposite arm swing (`±0.38 rad`), and subtle vertical stride bob (`0.04m`).
  - `IDLE` / `WAITING` / `INTERACTING`: Smooth return of limbs to neutral and gentle breathing bob (`0.015m`).
- **Distance Throttling:** Limb animations are skipped for NPCs farther than `70m` from the player to save CPU.
