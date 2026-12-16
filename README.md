# Bhojana (ഭോജന) — Decentralized Surplus Food Coordination Network

[![Flutter Version](https://img.shields.io/badge/Flutter-3.x-blue.svg)](https://flutter.dev)
[![Platform](https://img.shields.io/badge/Platform-Web%20%7C%20Android%20%7C%20iOS%20%7C%20Desktop-green.svg)](https://flutter.dev)
[![FSSAI & LSG Compliant](https://img.shields.io/badge/Compliance-FSSAI%20%26%20LSG%20Kerala-orange.svg)](https://fssai.gov.in)
[![License](https://img.shields.io/badge/License-MIT-purple.svg)](LICENSE)

> **"സമൃദ്ധി പങ്കുവെക്കാം, വിശപ്പകറ്റാം"**  
> *(Bridging Abundance, Sharing Dignity)*

**Bhojana** (ഭോജന) is a Kerala-first, decentralized food salvage and peer-coordination platform. It connects verified commercial food donors (wedding banquet halls, caterers, hotels, bakeries, and community kitchens) with authorized institutional recipients (registered shelters, orphanages, and community feeding programs) in real time.

---

## ⚠️ Core Architectural Philosophy: Direct Peer Coordination

Unlike conventional food delivery or courier platforms:
- **No In-House Delivery Fleets:** Bhojana operates zero delivery vehicles, drivers, or intermediate transit warehouses.
- **No Live Courier GPS Tracking:** The platform does not track delivery riders on a live map.
- **Direct Self-Pickup Model:** Verified recipient institutions arrange their own volunteers, staff, or community vehicles for collection.
- **Direct Communication Bridge:** Masked calling and encrypted WhatsApp channels unlock immediately upon batch claim.
- **Dual Verification Handshake:** Mutual physical handover is authenticated using a 4-digit cryptographic PIN and sensory quality checks.

---

## 🌟 Key Features

### 1. Geofenced Proximity Radar & Feed
- **Radial Distance Filtering:** Filter active surplus lots within **3 km**, **5 km**, **10 km**, or **All Kerala**.
- **District Targeting:** Instant filtering across Ernakulam, Thiruvananthapuram, Thrissur, Kozhikode, and other Kerala districts.
- **Live Inventory Counter:** Real-time visibility into available lots, ready portions, and dietary categories (Cooked Veg, Cooked Non-Veg, Bakery / Dry, Raw Produce).

### 2. Dual Donation Workflows
- **Quick Post (30s):** Camera-first expedited posting for restaurants and caterers with unexpected daily surplus. Captures portion count, preparation timestamp, and strict shelf-life cutoff.
- **Scheduled Event Pre-Notice (12–24h):** Advanced declaration for weddings, banquets, and temple/community feasts. Allows large shelters to pre-allocate high-capacity vessels and transport.

### 3. Direct Peer Coordination Bridge
- **Masked Telephony:** One-tap calling to the designated donor contact lead without exposing personal phone numbers publicly.
- **WhatsApp Bridge:** Instant channel creation for real-time pickup updates, gate directions, and loading bay coordination.
- **Vessel Exchange Guidelines:** Clear donor instructions on container requirements (e.g., food-grade stainless steel milk cans, thermal carriers, or corrugated dry boxes).

### 4. Strict 45-Minute Transit Timer
- Enforces strict food-safety guidelines to prevent temperature abuse and bacterial growth.
- Once an NGO claims a batch, a **45-minute countdown clock** starts. If collection is not verified via PIN within the window, the batch is automatically released back to the local radar.

### 5. Dual 4-Digit PIN Handshake & Sensory Check
- **Mutual Authentication:** A unique 4-digit PIN is issued for each batch.
- **Physical Handover:** The donor verifies the recipient's PIN on-site upon arrival.
- **Sensory Inspection:** Both parties verify smell, appearance, packaging integrity, and temperature before completing handover.

### 6. Institutional KYC & Trust Verification
- **NGO Darpan Registry:** Verified registration numbers (`KL-EKM-2022-XXXX`).
- **FSSAI Food Safety Declaration:** Digital Quality Pact adherence to FSSAI (Recovery & Distribution of Surplus Food) Regulations.
- **Local Self-Government (LSG) Alignment:** Ward-level accountability across municipalities and panchayats.
- **Volunteer Delegation:** Institutional leads can delegate collection to named staff or volunteer drivers with verification credentials.

### 7. Transparent Impact Ledger
- Immutable records tracking:
  - **Meals Salvaged & Portions Distributed**
  - **Kilograms of Landfill Waste Diverted**
  - **CO₂e Emissions Mitigated**
  - **Peer Trust & Reliability Ratings**

### 8. Full Malayalam & English Bilingual Support
- One-click toggle between Malayalam (`മലയാളം`) and English across all interfaces, labels, and forms.

---

## 🎨 Design System & Visual Language

Bhojana follows a modern split-view dashboard architecture inspired by high-density operational web apps:

| Design Element | Token / Value | Application |
| :--- | :--- | :--- |
| **Terracotta** | `#C85A32` | Primary calls to action, Quick Post triggers, active pins |
| **Elayila Green** | `#2E6F40` | Verified badges, WhatsApp actions, FSSAI compliance seals |
| **Dark Charcoal** | `#141814` | High-contrast operational sidebar navigation |
| **Cream Canvas** | `#FAF6F0` | Warm, low-strain background canvas |
| **Soft Sand** | `#E8DFD1` | Crisp 1px card borders and subtle dividers |

---

## 📱 Application Modules & Navigation

1. **Active Surplus Radar (Feed & Inspector):** Split-view desktop/tablet interface with real-time lot feed on the left and comprehensive coordination inspector on the right.
2. **Active Connections:** Live overview of currently claimed batches under active 45-minute transit countdowns.
3. **Impact Ledger:** Verified ledger of salvaged meals, averted methane emissions, and institutional feeding milestones.
4. **Verified NGOs Registry:** Transparent directory of verified local shelters, children's homes, and community kitchens with Darpan IDs and LSG wards.
5. **Trust, Safety & FSSAI Profile:** Institutional KYC credentials, hygiene audit scores, Good Samaritan legal guidelines, and FSSAI declarations.

---

## 🛠️ Technology Stack

- **Framework:** [Flutter](https://flutter.dev) (Channel stable, 3.x)
- **Language:** Dart 3.x
- **Target Platforms:** Web (Chrome, Edge, Safari), Android, iOS, Windows, macOS, Linux
- **Architecture:** Responsive split-screen desktop & adaptive single-column mobile view
- **State Model:** In-memory reactive state with model-driven coordination steps and validation

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (version 3.22.0 or newer)
- Git
- Google Chrome (for web deployment and testing)

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/fdapp.git
   cd fdapp
   ```

2. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app in Chrome (Web):**
   ```bash
   flutter run -d chrome
   ```

4. **Run tests & static analysis:**
   ```bash
   flutter test
   flutter analyze
   ```

5. **Build for production web:**
   ```bash
   flutter build web --release
   ```

---

## 📂 Project Structure

```text
fdapp/
├── lib/
│   ├── main.dart               # Main application entry, dashboard, split views, and theme tokens
│   └── models/
│       └── donation.dart       # Core data models: DonationListing, CoordinationStep, Enums
├── test/
│   └── widget_test.dart        # Unit and widget smoke tests
├── web/
│   ├── index.html              # Web entry point with Bhojana branding & viewport metadata
│   └── manifest.json           # PWA manifest configurations
└── pubspec.yaml                # Dependencies, assets, and project configurations
```

---

## ⚖️ Food Safety & Legal Protections

- **FSSAI Surplus Food Regulations (2019):** Donors must only donate clean, wholesome, untouched food kept within safe thermal limits (hot food ≥ 60°C, chilled food ≤ 5°C).
- **Good Samaritan Protections:** Under Section 317 of the Kerala Municipality Act and national legal frameworks, bona fide donors donating surplus food in good faith without commercial consideration are protected from civil and criminal liability.

---

## 🤝 Contributing & License

Contributions, feedback, and issue reports from civic tech developers, local self-governments, and food recovery networks are warmly welcomed.

Distributed under the **MIT License**. See `LICENSE` for more information.
