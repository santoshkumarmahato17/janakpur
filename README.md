# JANAKPUR OPEN WORLD

**Current Status:** Phase 1 — Project Foundation and Initial Setup (Complete, awaiting Phase 2 approval)  
**Target Platforms:** PC (Windows) and Android  
**Budget:** \$0 (Free and open-source tools only)

---

## 1. Project Vision

**JANAKPUR OPEN WORLD** is a realistic, GTA-inspired open-world action-adventure game set in the real city of **Janakpur (Janakpurdham), Nepal**. The goal is to let players explore a believable, respectful, and recognizable digital recreation of Janakpur—its roads, neighborhoods, temples, markets, and landmarks—while experiencing open-world gameplay on everyday, affordable hardware.

Because this project is being built from scratch by a beginner using **Antigravity** on a modest laptop (**HP 255 G8**, AMD Ryzen 5 5500U, 8 GB RAM, integrated Radeon Graphics), the project follows a **performance-first, modular, step-by-step engineering approach**. Rather than trying to build an entire photorealistic city all at once (which would crash low-end hardware), we will build the game in small, testable slices.

---

## 2. Core Objectives

1. **Authentic Geography:** Base the city layout, road network, and landmarks on real-world Janakpur geographic data and verified references—never invent geographic facts.
2. **Original Content:** Create or use original/properly licensed free assets rather than ripping copyrighted content.
3. **Cross-Platform from Day One:** Design controls, rendering, and memory budgets so the game runs smoothly on both **low-end Windows PCs** and **mid-range Android phones**.
4. **Modular Architecture:** Keep world chunks, vehicles, AI, missions, and UI independent so each system can be built, tested, and improved without breaking the rest of the game.
5. **Zero-Cost Toolchain:** Rely exclusively on free and open-source software (such as Blender, GIMP/Krita, Audacity, QGIS/OpenStreetMap, Git, and a free game engine selected in Phase 3).

---

## 3. Gameplay Concept

Players step into a living open-world version of Janakpur with:
- **Exploration:** On-foot traversal (walking, sprinting, climbing/jumping) and seamless **First-Person (FPP)** and **Third-Person (TPP)** cameras.
- **Vehicles:** Motorcycles, cars, and local/regional transport with responsive, fun handling.
- **Living City:** Road traffic and pedestrian NPCs that react to the player and surroundings.
- **Police AI:** A wanted-level system with patrols, chases, and evasion mechanics.
- **Missions & Activities:** Story missions, side jobs (deliveries, transport, exploration), and free-roam activities.
- **Dynamic Atmosphere:** Day/night cycle and weather states (clear, cloudy, rain, fog) optimized for low-end GPUs.

---

## 4. Target Platforms & Hardware Reality

| Target | Minimum / Baseline Profile | Key Constraint |
| :--- | :--- | :--- |
| **Development Laptop** | HP 255 G8 (Ryzen 5 5500U, 8 GB RAM, Integrated Radeon, ~181 GB free on D:) | Shared system/video memory; ~4–5 GB usable for engine + game |
| **PC Release** | Low-end / Integrated-GPU laptops & desktops (Windows) | Must hold 30+ FPS at 720p–1080p with low draw calls |
| **Android Release** | Mid-range Android devices (4–6 GB RAM) | Strict thermal, battery, touch-UI, and APK size limits |

*(See [HARDWARE_LIMITATIONS.md](Documentation/HARDWARE_LIMITATIONS.md) for full details.)*

---

## 5. Project Folder Structure

```text
JANAKPUR_OPEN_WORLD/
├── Documentation/        # Roadmap, hardware limits, and process guides
├── Research/             # Verified real-world Janakpur data & sources
│   ├── Geography/        # Maps, coordinates, elevation, zone boundaries
│   ├── Landmarks/        # Verified temple, square, and building notes
│   ├── Roads/            # Real road hierarchy, intersections, street names
│   └── Reference_Images/ # Visual references & source logs
├── GameDesign/           # Game Design Document (GDD) & mechanics specs
├── Architecture/         # Technical architecture & engine evaluation
├── Assets/               # Original game assets (created in later phases)
│   ├── Models/
│   ├── Textures/
│   └── Audio/
├── Prototype/            # Small, playable test builds & experiments
├── Reports/              # Phase completion & validation reports
└── Backups/              # Local snapshots before major changes
```

---

## 6. Key Documents

- [DEVELOPMENT_ROADMAP.md](Documentation/DEVELOPMENT_ROADMAP.md) — Step-by-step plan from Phase 1 to PC/Android release.
- [HARDWARE_LIMITATIONS.md](Documentation/HARDWARE_LIMITATIONS.md) — Laptop specs, bottlenecks, risks, and free optimization strategies.
- [GAME_DESIGN_DOCUMENT.md](GameDesign/GAME_DESIGN_DOCUMENT.md) — Complete gameplay, world, AI, vehicle, and mission design.
- [TECHNICAL_ARCHITECTURE.md](Architecture/TECHNICAL_ARCHITECTURE.md) — Modular system design and open game engine evaluation.
- [PHASE_01_REPORT.md](Reports/PHASE_01_REPORT.md) — Phase 1 completion record, validation, and next steps.
