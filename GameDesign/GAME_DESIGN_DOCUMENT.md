# Game Design Document (GDD) — JANAKPUR OPEN WORLD

**Version:** 0.1 (Phase 1 Foundation)  
**Genre:** Third-Person / First-Person Open-World Action-Adventure  
**Platforms:** Windows PC & Android  

---

## 1. Game World (Real Janakpur Foundation)

- **Setting:** Based on the real city of **Janakpur (Janakpurdham), Nepal**.
- **Geographic Integrity Rule:** All roads, intersections, neighborhoods, and landmarks must be grounded in verified real-world geographic data (documented in Phase 2 under `Research/`). No fictional landmarks or invented geography will be mixed in as real facts.
- **World Structure:** Divided into modular **districts/zones** and **streamed grid chunks** so players can seamlessly travel between busy market streets, temple precincts, residential lanes, and outer connector roads without loading screens.
- **Visual Style:** **Optimized Realism** — accurate real-world scale, colors, signage style, and architecture, built with clean low-to-mid poly geometry so it runs smoothly on integrated GPUs and Android devices.

---

## 2. Player Mechanics

### On-Foot Movement
- **Walk & Sprint:** Smooth analog/directional movement with stamina management for sprinting.
- **Jump & Vault:** Basic jump and low-obstacle vaulting to navigate curbs, walls, and alleys.
- **Interact:** Context-sensitive button to enter vehicles, talk to NPCs, pick up items, or start missions.

### Controls (PC & Android Parity)
- **PC:** WASD movement, Mouse look, Shift to sprint, Space to jump, E/F to interact/enter vehicle, Left/Right Mouse for combat/aim, V to toggle camera.
- **Android:** Left virtual thumbstick, right-side touch look area, context-sensitive action buttons (only show "Enter Vehicle" when near a vehicle, "Aim/Attack" when armed, etc.) to keep the small screen clean.

---

## 3. Camera Systems

Players can toggle between two primary camera views at any time (plus vehicle modes):
1. **Third-Person Perspective (TPP):**
   - Over-the-shoulder / behind-character follow camera.
   - Automatic wall-collision pull-in so the camera never clips inside buildings.
   - Slight zoom-out at high vehicle speeds for better road visibility.
2. **First-Person Perspective (FPP):**
   - Eye-level camera for immersive walking through temples, markets, and narrow streets, plus dashboard/hood view in vehicles.
   - Smooth head-bob option (toggleable for comfort).

---

## 4. Vehicles

Vehicles reflect everyday Janakpur transport and open-world variety, grouped into lightweight classes:
- **Two-Wheelers:** Motorcycles and scooters (nimble, fast, great for narrow lanes).
- **Passenger Cars & Taxis:** Standard sedans/hatchbacks for main roads.
- **Local / Utility Transport:** Auto-rickshaws / tempos, vans, or small trucks (planned as modular vehicle presets).

**Vehicle Mechanics:**
- Simplified arcade-simulation physics (responsive steering, handbrake drift, basic suspension) tuned for low CPU usage and fun keyboard/touch driving.
- Vehicle health/damage states (smoke → disabled) without expensive real-time mesh deformation.

---

## 5. Traffic & Pedestrian NPCs

- **Traffic AI:**
  - Vehicles follow real-world road lanes and intersections defined by spline/waypoint graphs.
  - Stop for red lights/obstacles and yield to sirens or player blockages.
  - **Population Budget:** Dynamically capped (e.g., 8–15 active vehicles near player) using object pooling.
- **Pedestrian AI:**
  - Walk along sidewalks and cross at designated points.
  - Basic reactions: look at commotion, flee from danger/gunfire, or step aside for honking vehicles.
  - **LOD Behavior:** Distant pedestrians use ultra-simple movement and animations; nearby ones have full pathfinding.

---

## 6. Police AI & Wanted System

A classic escalating **Wanted Level** (1 to 4 Stars):
- **Level 1 (Minor Offense):** Nearby foot patrol or bike officer investigates and attempts arrest/pursuit.
- **Level 2 (Active Pursuit):** Police cars/bikes chase the player using road navigation; sirens active.
- **Level 3 (Roadblocks & Reinforced Units):** Coordinated interceptors and temporary roadblocks on main avenues.
- **Level 4 (High Alert):** Heavy pursuit units and tighter search radius.

**Evasion:**
- Breaking **Line of Sight (LOS)** switches police from *Chase* to *Search (Last Known Position)*.
- Staying hidden outside the search radius for a cooldown timer clears the wanted level.

---

## 7. Missions & Activities

- **Main Story Missions:** Structured narrative missions tied to specific Janakpur zones (e.g., courier runs, investigations, escorts, turf disputes).
- **Side Activities (Repeatable):**
  - Delivery / courier jobs across real streets.
  - Taxi / passenger drop-off challenges.
  - Exploration / landmark discovery checklist.
- **Mission Architecture:** Event-driven state machine (Start → Objectives → Checkpoints → Success/Fail → Rewards) so new missions can be added as data files without rewriting core code.

---

## 8. Inventory & Combat

- **Inventory:** Lightweight quick-slot wheel/bar (Melee, Sidearm, Utility/Phone, Consumables/First-Aid) plus cash/reputation counters.
- **Combat:**
  - **Melee:** Quick punch/dodge/block for close encounters.
  - **Ranged:** Aim-down-sights / auto-assist option (especially helpful on Android touchscreens) with simple raycast hit detection for low CPU cost.
  - **Health & Recovery:** Health bar regenerates partially or via food/first-aid items bought at local stalls/shops.

---

## 9. Weather & Day/Night Cycles

- **Day/Night Cycle:** Continuous 24-hour clock (e.g., 1 real minute = 1 in-game hour, configurable).
  - Shifts sun/moon angle, sky color, and streetlamp/headlight activation at dusk.
- **Weather States:**
  - **Clear / Sunny**
  - **Overcast / Cloudy**
  - **Rain** (lightweight screen/particle rain + wet road specular tweak)
  - **Morning Fog / Mist** (also helps performance by naturally hiding distant chunks!)

---

## 10. Progression & Save System

- **Progression:** Earn money, unlock new vehicles/clothing/equipment, and open new mission arcs as reputation grows.
- **Saving:**
  - Auto-save after mission completion.
  - Manual save via safe-house/menu.
  - Stores player position, money, inventory, unlocked zones, and mission states in lightweight local save files.
