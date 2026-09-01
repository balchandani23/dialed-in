# Dialed In ☕
---
<p align="center">
  <img src="assets/icon/app_logo.png" width="120" height="120" alt="Dialed In. Icon" />
</p>

<p align="center">
  <b>**Dialed In** is an aesthetic, all-in-one specialty coffee companion and brewing journal built with Flutter. Whether dialing in single-origin pour-overs at home or collecting stamps across specialty cafes, Dialed In offers sensory taste profiling, extraction chronographs, barista conversion tools, and exportable share cards.</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Hive-Local%20Storage-orange?style=for-the-badge" alt="Hive" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" alt="License" />
</p>

---

## ✨ Features

### 📖 1. Extraction Journal & Coffee Memory
* **Multi-Recipe Tracking**: Group multiple extractions under a single coffee bean (e.g., V60 vs. AeroPress vs. Espresso).
* **Sensory Spider Radar Chart**: Visualize acidity, sweetness, body, clarity, and aftertaste for every extraction.
* **Comparative Radar Overlay**: Compare two brewing methods side-by-side on an interactive comparative taste pentagon.
* **Aesthetic PNG Share Cards**: Export high-resolution recipe share sheets directly to social platforms or messaging apps.

### 🫘 2. Bean Stash & Inventory
* **Roast Freshness Tracker**: Track days off roast with visual indicators for optimal degassing windows.
* **Auto-Dose Deduction**: Automatically deducts gram weights from your active bean bags whenever a new brew is logged.
* **Roast Profile & Processing Metadata**: Track origin, process (Washed, Natural, Anaerobic), roast level, and price.

### 🧭 3. Cafe Passport & Wishlist
* **Perforated Passport Stamp UI**: Log cafe visits on custom-clipped postage stamp cards.
* **Visited vs. Wishlist**: Bookmark spots you want to explore with independent city filtering.
* **Order & Ambiance Breakdown**: Record coffee drinks, bakery items, vibe presets, or custom ambiance tags.
* **Stamp Card PNG Exporter**: Share your passport stamp reviews with one tap.

### 🔬 4. Brew Lab & Barista Tools
* **Extraction Chrono Dial**: Clean brewing stopwatch with method presets (V60, AeroPress, Chemex, French Press, Espresso) and overtime extraction alerts.
* **Grinder Click Converter**: Convert click/dial settings across popular grinders (Comandante C40, Timemore C2/C3, Fellow Ode 2, Baratza Encore, 1Zpresso K-Ultra, Kingrinder K6) into universal particle size ($\mu m$).
* **Bypass & Dilution Calculator**: Calculate hot water bypass ratios for Americanos, Long Blacks, and Cold Brew concentrates.
* **Coffee Compass**: Instant diagnostic dial-in guide for eliminating sourness or bitterness.

### 💾 5. Data Sovereignty & Backup
* **Local-First Storage**: Fast, persistent offline storage powered by `shared_preferences`.
* **Full JSON Backup & Restore**: Export and restore your complete database (coffees, beans, cafes, custom recipes, settings) anytime.
* **CSV Export**: Export your extraction logs to spreadsheets.

---

## 🛠️ Tech Stack

* **Framework**: [Flutter](https://flutter.dev/) (Material 3)
* **Language**: [Dart](https://dart.dev/)
* **State & Persistence**: `shared_preferences`
* **File & Sharing**: `path_provider`, `share_plus`
* **Custom UI & Canvas**: `CustomPainter`, `CustomClipper` for radar charts & stamp borders

---

## 🚀 Getting Started

### Prerequisites

* [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.0.0 or higher)
* [Dart SDK](https://dart.dev/get-dart)
* Android Studio / VS Code with Flutter extension
* An active emulator or connected physical device

# App Images
<img width="1080" height="1080" alt="DialedIn-01" src="https://github.com/user-attachments/assets/efa9ea06-6968-4e31-8023-777aa8261f4c" />
<img width="1920" height="1080" alt="4" src="https://github.com/user-attachments/assets/defe4260-a7a7-4bf4-9f15-b6166c462e64" />
<img width="1920" height="1080" alt="2" src="https://github.com/user-attachments/assets/a27706b5-0f59-4df9-ab5e-3d7e82ffb4be" />
<img width="1920" height="1080" alt="1" src="https://github.com/user-attachments/assets/cc21c091-72c4-430c-8cc6-7f58b7b1bf7e" />
<img width="1920" height="1080" alt="3" src="https://github.com/user-attachments/assets/33d5e83e-e386-4eb8-a8cd-0e52c9824ab2" />
<img width="940" height="788" alt="DialedIn-02" src="https://github.com/user-attachments/assets/bdaee3c7-6ded-4486-9141-ae990da1146d" />

### Installation

1. **Clone the repository:**
   ```bash
   git clone [https://github.com/balchandani23/dialed-in.git](https://github.com/balchandani23/dialed-in.git)
   cd dialed-in
