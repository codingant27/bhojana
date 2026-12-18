# MVP scope

## Current status: interactive prototype

This repository is a Flutter UI/UX prototype. All data is local sample data, actions are simulated, and state is lost on reload. Nothing here is pilot-ready or certifies regulatory compliance.

## Prototype screens implemented

1. Public landing page with a prototype-demo notice
2. App portal with visual Donor / Receiver role switching (no authentication)
3. Home surplus radar with sample listings and local search/filter controls
4. Quick Donation form (adds an in-memory listing)
5. Event Donation form (adds an in-memory listing)
6. Claim, delegate-volunteer, and handover dialogs (in-memory; token dialog validates against the sample token)
7. Active handoffs view with static timer snapshots
8. Leaderboard, Karma rewards, impact ledger, verified receivers directory, and trust/safety screens (illustrative sample data)
9. Partial English/Malayalam toggle (most UI text remains English)

## Required before any real-world pilot

- Authentication and secure role-based access
- Recipient and donor organisation verification with admin review
- Backend database, persistence, and an auditable handover history
- Real geolocation and geofenced distance filtering
- Server-driven or device-driven countdown timers with expiry and re-listing
- Direct donor-recipient contact (masked calling/messaging) with consent
- Food-safety guidance, donor declarations, incident reporting, and record retention
- Privacy policy, consent, account deletion, and security controls
- Complete English and Malayalam localization and accessibility review
- Automated tests covering claim, expiry, handover, validation, and role permissions
- Legal and food-safety review for the intended operating region

## Product boundary

The app connects donors and receivers. It does not provide delivery workers or arrange transport. Donors and recipients coordinate collection directly.
