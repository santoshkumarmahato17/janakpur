# Phase 08 NPC Interaction Report — JANAKPUR OPEN WORLD

**Date:** 2026-12-31  
**Phase:** Phase 8 — NPC System & Pedestrian AI

---

## 1. Player-NPC Interaction Flow

- **Proximity Detection:** `benchmark_hud.gd` queries `NPCManager.find_nearest_interactable_npc(player.global_position, 2.8m)` when the player is on foot and not near `PrototypeCar`.
- **Prompt:** Displays `>>> Press [E] to Talk to <Name> <<<` on the HUD.
- **Dialogue (`E`):**
  - Calls `player.open_npc_dialogue(npc)` → NPC enters `INTERACTING` state, faces the player, and displays a culturally fitting Janakpur greeting on the HUD.
  - Pressing `E` again, pressing `Escape`, or walking `> 4.2m` away calls `player.close_npc_dialogue()` and returns the NPC to `WALKING`.

---

## 2. Conflict Prevention with Vehicle Controls

- Vehicle entry (`<= 4.2m`) always takes priority over NPC dialogue when pressing `E`.
- When `player.in_vehicle == true` (driving), `nearby_npc` is cleared and `open_npc_dialogue()` returns immediately—NPC interaction is completely disabled while driving.
