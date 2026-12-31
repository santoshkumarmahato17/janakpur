# Janakpur Geographic Research — JANAKPUR OPEN WORLD

**Phase:** 2 — Geographic & Cultural Research  
**Rule:** Only verified facts are recorded as fact. Estimates and unknown/unverified details are explicitly labeled.

---

## 1. Geographic Location & Administrative Status (Verified)

| Attribute | Verified Fact |
| :--- | :--- |
| **Official Name** | Janakpurdham Sub-Metropolitan City (commonly called Janakpur) |
| **District** | Dhanusha District (headquarters) |
| **Province** | Madhesh Province (administrative capital) |
| **Country** | Nepal |
| **Physiographic Region** | Outer Terai (flat alluvial plains of southern Nepal; historically part of Mithila) |
| **Approximate City Center Coordinates** | `26°43′43″ N, 85°55′30″ E` (~`26.7286° N, 85.9250° E`) |
| **Municipal Area** | `91.97 km²` (35.51 sq mi) |
| **Elevation** | Approximately `74 m – 90 m` (~243–295 ft) above sea level; generally flat terrain |
| **Administrative Wards** | **25 wards** |

**Sources:**
- Wikipedia — Janakpur: https://en.wikipedia.org/wiki/Janakpur
- SuSanA City Profile (Janakpur): https://www.susana.org/en/knowledge-hub/resources-and-publications/library/details/
- EduSanjal — Janakpurdham Sub-Metropolitan City: https://edusanjal.com/

---

## 2. Municipal Boundaries & Wards

- **Verified:** Janakpurdham Sub-Metropolitan City covers `91.97 km²` and is divided into **25 administrative wards**.
- **Unknown / Needs Phase 2/3 GIS Verification:** Exact ward-by-ward polygon boundaries (`Ward 1` through `Ward 25`) and exact outer municipal boundary coordinates require inspecting OpenStreetMap boundary relations or official municipal ward maps (not downloaded in Phase 2 due to strict no-download rules).

---

## 3. Major Roads & Regional Connections (Verified)

- **Internal Ring Road:** **Parikrama Road** encircles major portions of the urban core and serves both daily commuters and the annual Mithila Madhya Parikrama pilgrimage.
- **Core Arterial Connectors:** Roads linking **Ramananda Chowk**, **Janak Chowk**, **Bhanu Chowk**, **Murali Chowk**, **Pidari Chowk**, **Sita Chowk**, and **Bidyapati Chowk** connect the temple core, commercial markets, **Janakpurdham Railway Station**, and **Janakpur Airport (JKR)**.
- **Highway Connection:** Connected northward toward the East-West Highway (Mahendra Highway, e.g., via Dhalkebar corridor) — *exact highway route numbers and lane widths outside the core are marked for OpenStreetMap verification.*

---

## 4. Residential, Commercial & Public Spaces

- **Commercial & Market Core:** Dense mixed-use commercial zones surround **Janak Chowk**, **Bhanu Chowk**, **Ramananda Chowk**, and the area near **Barhabigha (Rangabhumi Maidan)**, featuring ground-floor shops and multi-story residential/commercial upper floors.
- **Public & Open Spaces:**
  - **Barhabigha Rangabhumi Maidan** (`26.73656° N, 85.92324° E`) — Major open public ground used for gatherings, events, and markets.
  - Temple courtyards and *ghat* steps around the sacred ponds.
- **Residential & Peri-Urban Areas:** Outer wards transition from dense urban neighborhoods into lower-density residential settlements and surrounding agricultural Terai plains (paddy fields). *Exact residential ward densities are unknown without census/GIS layer inspection.*

---

## 5. Ponds, Lakes & Rivers (Verified)

Janakpur is widely known as the **"City of Ponds"** (*Pokhari* / *Sagar*):
- **Ganga Sagar** (`26°43′42″ N, 85°55′48″ E` / `26.7283° N, 85.9302° E`) — Major sacred and historical pond.
- **Dhanush Sagar** (`26°43′41″ N, 85°55′42″ E` / ~`26.7281° N, 85.9283° E`) — Major sacred pond immediately adjacent to Ram Mandir.
- **Other Notable Ponds:** **Maharaj Sagar** (and numerous smaller community ponds; exact total count and coordinates of all ponds are **unverified** pending OSM water-body extraction).
- **Dudhmati River:** Historically and religiously significant river flowing through Janakpurdham, subject to municipal/provincial corridor restoration and beautification projects.

---

## 6. Railway & Air Infrastructure (Verified)

- **Janakpurdham Railway Station:** `26°44′03″ N, 85°56′12″ E` (`26.734167° N, 85.936667° E`).
  - Part of the **Jayanagar–Bijalpura–Bardibas** broad-gauge railway line operated by **Nepal Railway Company** using DEMU trains.
  - Operational 52 km stretch (12 stations): Jayanagar (India) → Inarwa → Khajuri → Mahinathpur → Baidehi → Deuri Parbaha → **Janakpurdham** → Kurtha → Pipradhi → Loharpatti → Singyahi → Bijalpura (Bhangaha).
  - Originally built in 1937 (narrow gauge), closed in 2014 for broad-gauge conversion, reopened Jayanagar–Kurtha in April 2022 and Kurtha–Bijalpura in July 2023.
- **Janakpur Airport (IATA: JKR / ICAO: VNJP):** `26°42′31″ N, 85°55′20″ E` (`26.70861° N, 85.92222° E`), located south of the city core.

---

## 7. Game Development Takeaways (Low-End Hardware)

- **Flat Terrain Advantage:** `74 m – 90 m` elevation on flat alluvial plains means we do **not** need expensive mountain terrain meshes for the city core—simple flat/gently-sloped ground planes save significant RAM and GPU cost.
- **Water Bodies:** Ponds like Ganga Sagar and Dhanush Sagar can use lightweight flat water shaders (simple color + subtle normal scroll, no expensive real-time planar reflections).
