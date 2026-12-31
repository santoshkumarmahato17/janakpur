# Development Roadmap — JANAKPUR OPEN WORLD

This roadmap breaks the project into **8 clear phases**. Because the project is built by a beginner on an 8 GB RAM laptop with \$0 budget, each phase is small, testable, and produces a concrete result before moving on.

> **Rule:** Never jump ahead to building the full city before the core systems (movement, camera, vehicles, streaming) work smoothly in a small prototype.

---

## Phase 1: Project Foundation & Initial Setup *(Current Phase)*
- **Goal:** Establish the workspace, folder structure, design rules, hardware constraints, and modular architecture.
- **Outputs:** Directory tree at `D:\JANAKPUR_OPEN_WORLD`, `README.md`, `DEVELOPMENT_ROADMAP.md`, `HARDWARE_LIMITATIONS.md`, `GAME_DESIGN_DOCUMENT.md`, `TECHNICAL_ARCHITECTURE.md`, `PHASE_01_REPORT.md`.
- **Exit Criteria:** All 6 core documents validated and consistent; user approves moving to Phase 2.

---

## Phase 2: Geographic & Cultural Research (No Code Yet)
- **Goal:** Gather **verified, real-world facts** about Janakpur without inventing any geography.
- **Activities:**
  - Collect real boundary, ward, and road-network data from open sources (e.g., OpenStreetMap, official Nepal municipal/survey sources).
  - Document key landmarks (e.g., major temples, squares, markets, railway/bus hubs) with exact locations and source URLs/citations in `Research/`.
  - Define **Zone Slices** (e.g., starting with a 1 km × 1 km "Core Prototype Zone" around one central landmark and connecting roads).
- **Outputs:** Verified geographic notes, road hierarchy tables, and source logs inside `Research/`.
- **Exit Criteria:** Every planned road and landmark in the Phase 2 slice has a documented real-world source.

---

## Phase 3: Engine Selection & Hardware Benchmarking
- **Goal:** Choose the best free game engine for the HP 255 G8 laptop and PC/Android targets.
- **Activities:**
  - Evaluate **Godot 4**, **Unity (Personal)**, and **Unreal Engine 5** (plus any lightweight alternatives) against 8 GB RAM, integrated Radeon GPU, and Android export requirements.
  - Install **only the winning engine** (and free supporting tools like Blender/Git) after user approval.
  - Run a lightweight "empty city block + 100 simple boxes + 1 moving camera" benchmark to measure FPS and RAM usage on the HP 255 G8.
- **Outputs:** Final Engine Decision Record + benchmark numbers in `Reports/`.
- **Exit Criteria:** Stable 30+ FPS and comfortable RAM headroom (< 5 GB total system usage) in the editor and exported build.

---

## Phase 4: Core Player & Camera Prototype
- **Goal:** Build a playable character in a simple greybox test area inside `Prototype/`.
- **Activities:**
  - Implement basic character movement (walk, sprint, jump, collision).
  - Implement seamless **First-Person (FPP)** and **Third-Person (TPP)** camera switching with wall-collision avoidance.
  - Build a unified **Input Abstraction Layer** supporting PC (Keyboard + Mouse) and Android (On-screen virtual joystick + touch buttons).
- **Exit Criteria:** Player can walk around a flat test block in both FPP and TPP on PC, and touch UI layout is testable.

---

## Phase 5: Vehicle System & First Janakpur Greybox Slice
- **Goal:** Add vehicles and test the first small real-geography slice of Janakpur.
- **Activities:**
  - Implement enter/exit vehicle mechanics and 2 vehicle types (e.g., motorcycle/scooter and car) using lightweight raycast or simplified wheel physics.
  - Import the Phase 2 road layout for **one small 500m × 500m–1 km × 1 km Janakpur slice** using simple placeholder blocks (greybox buildings).
  - Test **world chunk loading/unloading** (streaming) so memory stays low.
- **Exit Criteria:** Smooth driving across a real-scale Janakpur street layout at 30+ FPS with < 5 GB total RAM usage.

---

## Phase 6: Living City — Traffic, Pedestrians & Police AI
- **Goal:** Bring the greybox slice to life without overloading the CPU/RAM.
- **Activities:**
  - Add spline/waypoint-based **Traffic AI** with object pooling (reuse a small pool of active vehicles near the player).
  - Add **Pedestrian AI** with simple sidewalk paths and distance-based detail reduction.
  - Implement **Police AI & Wanted System** (patrol, spot player, chase, search, lose wanted level).
- **Exit Criteria:** 10–20 active NPCs/vehicles around the player with stable frame times and working police chases.

---

## Phase 7: Missions, Combat, Inventory, Weather & Day/Night
- **Goal:** Turn the sandbox into a structured game.
- **Activities:**
  - Build a modular **Mission System** (reach location, deliver item, escape police, talk to NPC).
  - Add basic **Inventory & Combat** (melee + basic ranged/interaction).
  - Add lightweight **Day/Night Cycle** and **Weather** (clear, rain, fog) using simple sky/fog/particle swaps.
  - Build **Save/Load** (money, mission progress, player position) and core **UI/HUD** (minimap, health, wanted stars, pause menu).
- **Exit Criteria:** Complete playable gameplay loop (accept mission → drive/fight/evade police → complete mission → save game).

---

## Phase 8: Art Pass, Audio, Optimization & PC/Android Release Prep
- **Goal:** Replace greybox placeholders with original, optimized Janakpur assets and package builds.
- **Activities:**
  - Model low-to-mid poly Janakpur buildings, temples, shops, and props in Blender using **texture atlases** (512px–1024px) and **LODs**.
  - Add original/free-licensed ambient city audio, vehicle sounds, and UI audio.
  - Profile and optimize draw calls, memory, and APK size for **Android** and **Windows PC**.
  - Expand city chunks gradually, testing performance after every new zone.
- **Exit Criteria:** Playable, packaged demo/release builds for Windows PC and Android.
