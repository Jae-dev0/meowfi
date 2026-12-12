# Chart

Stack: Flutter 3.50.3 / Dart 3.14.3, Material 3
Platforms: Android 10+ (API 29), phone-first; no tablet or foldable layout
Visits: on

## Top tasks
1. Check whether the MR80X answers, or open the labeled demo — Connect screen.
2. See internet, guest, and Wi-Fi state at a glance — Home network.
3. Find, inspect, and block a client — Devices.
4. Change a Wi-Fi name, password, or radio state — Wi-Fi.

## Users and context
A home-network owner on a phone, often one-handed and near the router. The
router sits behind a Converge connection, so WAN and CGNAT context matters.

## Brand
- Color: `#0B6B57` signal green, warm paper `#F2EFE6`, cream surface `#FCFAF4`, near-black `#0A1210`
- Type: Material 3 defaults (Roboto), tabular figures for addresses and uptime
- Keep: warm paper/deep green palette, the Internet → MR80X → clients topology strip, the persistent demo banner, honest router vocabulary
- Style: none; custom Material 3, established 2026-12-12

## Accepted
- Topology strip with three nodes: the product signature; labels distinguish Internet, MR80X, and client count. User decision, 2026-12-12.
- Persistent demo banner on every screen: honesty wins over a dismissible chrome notice. User decision, 2026-12-12.
- View-only network screen: real writes need firmware mapping; showing a fake editable form would be worse. Scope decision, 2026-12-12.
- No device-type icons: the device model does not carry a type, and inventing one would break the demo's honesty. 2026-12-12.

## Off limits
- Palette, typography, and the topology strip: the app's identity.
- Bottom navigation destinations: Overview, Devices, Wi-Fi, Settings.
- Real-router writes and credential storage: blocked until the MR80X firmware API is verified on hardware.
- Demo data values: must stay in documented test ranges and remain visibly labeled.
