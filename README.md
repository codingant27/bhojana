# Bhojana (ഭോജന) — Surplus Food Coordination Prototype

[![Stage](https://img.shields.io/badge/Stage-Interactive%20Prototype-F59E0B.svg)](#prototype-status)
[![Framework](https://img.shields.io/badge/Framework-Flutter%203.x-blue.svg)](https://flutter.dev)
[![Data](https://img.shields.io/badge/Data-Local%20in--memory%20sample%20data-orange.svg)](#prototype-status)

> **"സമൃദ്ധി പങ്കുവെക്കാം, വിശപ്പകറ്റാം"**  
> *(Bridging Abundance, Sharing Dignity)*

**Bhojana** (ഭോജന) is an interactive Flutter prototype exploring how an India-wide food-rescue network could connect commercial food donors (banquet halls, caterers, hotels, bakeries, community kitchens) with community receivers (citizens, volunteers, shelters, and feeding programmes) for direct self-pickup.

---

## Prototype status

> **This is a UI/UX prototype — not a production or pilot-ready app.**
>
> - All listings, organisations, people, phone numbers, IDs, ratings, and impact figures are **local sample data**.
> - There is **no backend, database, authentication, geolocation, telephony, WhatsApp integration, file storage, or push notifications**.
> - App state lives in memory for the current session and resets on reload.
> - Timers are **static snapshot values**; they do not tick, and nothing auto-releases.
> - Calls, WhatsApp buttons, verification, and handovers are **simulated interactions**.
> - The 4-digit handover dialog requires the sample token shown on screen. It demonstrates a flow only and is **not a security control**.

See [docs/MVP_SCOPE.md](docs/MVP_SCOPE.md) for the pre-pilot checklist.

---

## What the prototype demonstrates

1. **Public landing view + App Portal toggle:** a marketing-style India national landing page with a switch into the operational dashboard.
2. **Donor and Receiver portals:** a visual role switcher that changes copy and workflow emphasis. There is no login or role-based access control.
3. **Surplus feed and filters:** sample listings can be filtered by search text, distance, district, status, and dietary type. No real geolocation is used.
4. **Donation forms:** Quick Post and Event Pre-Notice forms validate input and append a listing to the in-memory list for the session.
5. **Claim and handover flow:** claiming updates local state and assigns sample recipient details; the handover dialog records completion in memory.
6. **Demo handover token:** the PIN dialog rejects empty, non-numeric, or non-matching tokens. The expected token is deliberately shown in the dialog for walkthrough purposes; a production build would never do that.
7. **Supporting screens:** leaderboard/Karma, rewards catalogue, verified receivers directory, impact ledger, and trust/FSSAI profile are illustrative screens populated with sample data.
8. **Partial language toggle:** switches the header, search hint, and a few landing strings between English and Malayalam. Most of the interface remains English.

---

## Not implemented yet

Before any real-world pilot, the following would be required:

- Authentication, secure role-based access, and organisation accounts
- Backend and database with persistence, concurrency handling, and audit history
- Real geolocation, maps, and geofenced distance filtering
- Ticking transit timers, expiry jobs, and automatic re-listing
- Actual calling, WhatsApp/SMS, and push notifications
- Organisation verification (NGO Darpan, FSSAI, LSG) and admin review
- Food-safety declarations, incident reporting, and record retention
- Privacy policy, consent, account deletion, and data-protection controls
- Complete Malayalam/English localization and an accessibility audit
- Meaningful automated tests (currently one widget smoke test)

---

## Intended product boundary

- **No in-house delivery fleet:** the intended model is direct self-pickup by receivers using their own volunteers, staff, or vehicles.
- **No live courier GPS tracking:** the platform coordinates handover; it does not track riders.
- **Direct communication (planned):** masked calling and messaging would unlock after a claim in a production build. In this prototype the buttons only show a message, and sample phone numbers are displayed unmasked.
- **Compliance is not implemented:** nothing in this repository certifies FSSAI, LSG, or Good Samaritan compliance. A real product would need legal and food-safety review and must implement applicable surplus-food regulations.

---

## Design system

| Design Element | Token / Value | Application |
| :--- | :--- | :--- |
| **Terracotta** | `#D45B34` | Primary calls to action, Quick Post triggers, active pins |
| **Elayila Green** | `#2A5C3B` | Verified badges, WhatsApp-styled actions, FSSAI-styled seals |
| **Dark Charcoal** | `#1E221E` | Primary typography, high-contrast outlines |
| **Cream Canvas** | `#FAF6F0` | Warm, low-strain background canvas |
| **Soft Sand** | `#E8DFD1` | 1px card borders and subtle dividers |

---

## Technology and architecture

- **Framework:** Flutter (Dart 3.x)
- **State:** local, in-memory `StatefulWidget` state; no persistence or third-party packages
- **Code layout:** nearly all UI, sample data, and state logic currently live in `lib/main.dart` (~5.6k lines) with data models in `lib/models/donation.dart`
- **Targets:** responsive Flutter web/desktop/mobile layouts; GitHub Actions builds and deploys the web build to GitHub Pages

---

## Getting started

### Prerequisites

- Flutter SDK 3.22.0 or newer (Dart 3.x)
- Git
- Google Chrome for web development

### Run locally

```bash
flutter pub get
flutter run -d chrome
```

### Test and analyze

```bash
flutter analyze
flutter test   # currently runs one widget smoke test
```

### Build for web

```bash
flutter build web --release
```

---

## Project structure

```text
fdapp/
├── lib/
│   ├── main.dart               # Prototype UI, theme, sample data, and in-memory state
│   └── models/
│       └── donation.dart       # Core data models and enums
├── test/
│   └── widget_test.dart        # Widget smoke test
├── docs/
│   └── MVP_SCOPE.md            # Prototype scope and pre-pilot checklist
├── web/                        # Flutter web entry point and PWA manifest
├── .github/workflows/deploy.yml
└── pubspec.yaml
```

---

## Contributing and license

Feedback on the concept, flows, and UI is welcome. Contributions should keep prototype-only behavior clearly labeled.

No license file is included in this repository yet. Add a `LICENSE` file before distributing or reusing the code.
