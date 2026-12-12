# Features and future work

**Status:** Milestone 1 — honest prototype
**Last updated:** 2026-12-12
**Target:** Mercusys MR80X · Android 10+ (API 29) · package `com.jae.mercusysmanager`

This document is the product view of the app: what exists today, what is
deliberately simulated, and what comes next. The phase-by-phase engineering plan
lives in [ROADMAP.md](ROADMAP.md). The planner PDF in the repository root remains
the authoritative scope document.

## Status labels

| Label | Meaning |
| --- | --- |
| **Demo** | Fully interactive, but changes live only in memory and are discarded when the demo ends. |
| **Probe** | Talks to a real address, but only checks reachability. No sign-in and no writes. |
| **Local UI** | Real app behavior that does not touch the router (theme, navigation, confirmations). |
| **Planned** | Designed but not built. |
| **Blocked** | Needs hardware, firmware access, or an upstream decision before work can start. |

## What exists now

### First run and connection check — Probe

- Branded connect screen with the product line “The router, without the browser
  tab.”
- Router address field, default `192.168.1.1`.
- Input normalization: bare hosts default to HTTP; paths, queries, fragments,
  and embedded credentials are rejected with a specific message.
- One HTTP request with a six-second timeout. Reports status code, redirect
  location, and round-trip time.
- Clear failure states for timeout, unreachable host, TLS failure, malformed
  response, and invalid address.
- A footer states what the check does and does not send. The check does not
  submit a login form or change a setting.
- Demo entry is always available and clearly separated from the real check.

### Demo session — Demo

- Labeled sample router with a persistent banner: “Demo data. Nothing is sent to
  a router.”
- Demo values stay in safe ranges: `203.0.113.42` from TEST-NET-3 and
  locally-administered `02:00:` MAC addresses.
- The demo client implements the same `RouterClient` contract as the transport
  layer, including working in-memory mutations.
- Exiting the demo happens only in Settings and is confirmed; demo changes are
  discarded.

### Home network dashboard — Demo

- Single hero card: internet state, WAN address, connection type, LAN address,
  uptime, and the signature Internet → MR80X → clients topology strip.
- **Controls** card with:
  - Guest Wi-Fi switch with busy state and confirmation before turning it off.
  - Network row that opens WAN, LAN, DNS, and DHCP details.
- Wi-Fi summary for 2.4 GHz, 5 GHz, and guest networks with on/off state and a
  link to the Wi-Fi screen.
- Connected-devices preview, sorted online-first, with blocked state and a link
  to the full list.
- Pull to refresh, refresh action, inline refresh error with retry, and last
  checked details (model, firmware, host).

### Devices — Demo

- Search by name, IP, or MAC with keyboard dismissal on submit and tap-outside.
- Filters: All, Online, Blocked, each with a live count.
- Grouped list: Online, Blocked, Offline.
- Status is conveyed with a dot plus a text label for assistive technology, not
  color alone.
- Device details sheet: IP, MAC, band, last seen, access state, and block/unblock.
- Blocking is destructive and confirmed; success offers **Undo**.
- Row menu: details, copy IP, copy MAC, block/unblock.
- Empty state distinguishes “no matches” from “router reported no devices.”

### Wi-Fi — Demo

- Main networks grouped by band, with SSID, security label, on/off switch, and
  per-network password reveal.
- Password tooltips name the network so icon-only controls are identifiable.
- Edit sheet for SSID, password, and security type, including a show/hide
  password control.
- Enabling or disabling a network is immediate in the demo, with progress and
  error handling.
- Guest network editing follows the same flow.
- Explanatory copy warns that devices on a band reconnect after a change.

### Network — Demo, view only

- WAN: status, address, gateway, connection type.
- LAN: router address, subnet mask, DNS servers.
- DHCP leases: client name, IP, MAC, and expiry.
- Explicit “This screen is view only.” caption.
- No editable address, DNS, or reservation controls until the firmware supports
  verified writes.

### Settings — Local UI + Demo

- **Session:** demo label, exit demo with confirmation.
- **Appearance:** System, Light, Dark chips; follows the system theme by default.
- **Router and network:** Network details, Remote access safety note, Reboot
  router.
- Reboot is destructive, confirmed, shows progress, and explains the expected
  outage.
- **About:** app version, target router, platform, credential storage status, and
  package name.
- **Not in this build:** an honest list of unbuilt areas.
- Destructive rows do not show a navigation chevron.

### Remote access — Informational only

- Shows **Not configured** — remote access is off.
- Explains that a safe connection from outside needs a verified route and secure
  tunnel.
- Security warning: never port-forward the router admin page; use a VPN or
  tunnel.
- Short explanation of carrier-grade NAT and why an inbound VPN may fail on a
  Converge connection.
- There is no switch, no port opening, and no tunnel creation. The screen cannot
  change the router.

### States, accessibility, and polish — Local UI

- Designed loading, empty, error, busy, confirmation, and snackbar states.
- Persistent demo banner on every screen inside a demo session.
- Light and dark themes from the same warm-paper/deep-green palette.
- 2× text-scale coverage in tests and screenshots; icons scale with large text
  where they would otherwise look detached.
- Tooltips and semantics for icon-only actions, switches, and status dots.
- No clipping found at the tested phone size and 2× text size.

### Android packaging — Built

- Adaptive launcher icon and brand-green splash background.
- `INTERNET` permission; cleartext HTTP allowed for the local admin page.
- Debug APK verified: package `com.jae.mercusysmanager`, minSdk 29, targetSdk 36,
  label `Mercusys Manager`.
- Debug APK is large because it contains every ABI; release builds should use
  `--split-per-abi` or an app bundle.

### Quality checks — Run

- `flutter analyze`: No issues found.
- `flutter test`: 14 tests pass, including 2× text flows and destructive-action
  confirmation.
- 17 generated screenshots across light, dark, and large text.
- Fresh-context design review completed; build-plan narration was removed from
  the visible UI in response.

## What is deliberately not real

| Area | Current state |
| --- | --- |
| Router sign-in | Not implemented. The probe does not send credentials. |
| Router reads | Not implemented. Real screens stay on the connect result. |
| Router writes | Refused explicitly with a `RouterFailure`; no optimistic success. |
| Credential storage | Not implemented. No password is collected, stored, or sent. |
| Remote access | Safety note only. No VPN, tunnel, port forward, or cloud relay. |
| Firmware update | Out of scope for this milestone. |
| Vendor cloud | Not integrated. |
| Performance | Not profiled on hardware. |
| Screen reader | Semantics reviewed in code; TalkBack order not tested. |
| Tablet/foldable | No dedicated layout; phone-first only. |

## Future work

The order below follows the dependency chain: hardware discovery unlocks
authentication, authentication unlocks reads, and reads unlock safe writes.
Remote access comes after a verified local path.

### Phase 1 — Hardware and firmware discovery — Blocked on the router

- Record the exact MR80X hardware revision and firmware build.
- Capture the admin page over HTTP: login form, cookies, CSRF tokens, redirects,
  lockout behavior.
- Map read endpoints for status, WAN/LAN, DHCP leases, and wireless clients.
- Map write endpoints for Wi-Fi, guest network, block/unblock, and reboot.
- Save request/response fixtures so tests can run without hardware.
- Decide whether to drive the web UI, a local JSON API, or a supported
  integration.

**Exit criterion:** a written endpoint map with examples for every operation the
UI needs.

### Phase 2 — Authentication and sessions — Blocked by Phase 1

- Implement real sign-in behind the existing `RouterClient` interface.
- Handle session expiry, router reboots, and the router’s own lockout rules.
- Keep credentials for the session only by default; make any persistence an
  explicit opt-in using Android Keystore / encrypted storage.
- Never log credentials, cookies, or CSRF tokens.
- Add a real transport adapter without changing the feature screens.

**Exit criterion:** sign in, read one snapshot, and sign out against a lab router
without storing a password by default.

### Phase 3 — Real read-only management — Blocked by Phase 2

- Replace demo snapshots with real reads for WAN, uptime, devices, Wi-Fi, DNS,
  and DHCP leases.
- Preserve demo mode as a labeled development path.
- Re-check loading, empty, error, and stale states against real latency.
- Add fixtures from Phase 1 to the test suite.

**Exit criterion:** every read-only screen works on hardware while demo mode
still works.

### Phase 4 — Writes and destructive actions — Blocked by Phase 2

- Wi-Fi and guest-network edits, enable/disable.
- Device block/unblock.
- Reboot with confirmation and reconnect guidance.
- Serialize mutations, show progress, and reconcile the snapshot after each
  change.
- Failures must be visible; no optimistic success.
- Verify disconnect/reconnect behavior on hardware.

**Exit criterion:** each write is verified on the MR80X, including failure and
partial-success cases.

### Phase 5 — Remote access — Planned

The app currently shows an informational safety note. A real remote path is
only considered after local reads and writes are verified.

**Network path options, in order of preference:**

1. **Router VPN server**, if the MR80X firmware has one. Prefer WireGuard or
   OpenVPN; never PPTP. Use DDNS if the WAN address changes, and forward only
   the VPN port — never ports 80 or 443.
2. **Overlay network** when the router has no VPN server or Converge uses
   carrier-grade NAT. Run Tailscale or ZeroTier on an always-on Linux device on
   the home LAN, advertise `192.168.1.0/24`, and join the phone to the same
   private network. This avoids inbound port forwarding entirely.
3. **Vendor cloud**, only if Mercusys offers a supported remote service. It
   would be a separate integration from this app.

**CGNAT check before any inbound setup:** compare the router WAN address with
the public address. If the WAN address is `100.64.0.0/10`, private, or differs
from the public address, inbound port forwarding will not work.

**App-side work for remote use:**

- Save separate home and remote router addresses, including hostnames.
- Detect and display the connection path (LAN, VPN, or unknown).
- Make timeout and unreachable messages mention the VPN when one is expected.
- Require HTTPS or a tunnel for remote credentials; warn before cleartext.
- Store credentials only with explicit opt-in and Android Keystore.
- Add re-authentication, lockout handling, and a clear “remote session” state.
- Test against a mock server and a real tailnet before shipping.

**Do not:** port-forward the admin page, expose HTTP management to the public
internet, reuse the router password, or leave remote access on by default.

### Phase 6 — Hardening and release — Planned

- Local-subnet guard, request timeouts, retry policy, and offline UX.
- Accessibility pass with TalkBack, focus order, and large-text layouts.
- Signed release build, versioning, and reproducible build notes.
- Privacy note covering what stays on the device and what is sent to the router.
- Release screenshots, changelog, and upgrade notes.
- Optional CI for analyze, tests, and screenshot regeneration.

### Ideas under evaluation — Not committed

These are worth discussing, not promises:

- Device-type icons, if the router exposes a reliable device class.
- Saved profiles for more than one router.
- Tablet/foldable layout with a navigation rail.
- DHCP reservations and static address controls, after Phase 4.
- Parental controls, QoS, and traffic analytics, only if the firmware exposes
  real data.
- Firmware update and configuration backup/restore.
- Notifications for new devices, blocked clients, or WAN loss.
- Home-screen widget for internet and guest state.
- Localization beyond English.
- A “compare with demo” mode for support and screenshots.

## Definition of done for a real v1

- Sign-in works against the MR80X without storing a password by default.
- Every read-only screen shows real data with loading, empty, error, and stale
  states.
- Wi-Fi, guest, block/unblock, and reboot are verified on hardware.
- No write claims success before the router confirms it.
- 2× text and TalkBack pass on a physical Android device.
- No credentials in logs, crash reports, or screenshots.
- Remote access, if enabled, uses a verified VPN or tunnel and never exposes the
  admin page.
- The demo remains available and unmistakably labeled.

## Security rules that do not change

- Never port-forward the router admin page to the internet.
- Never invent router data, metrics, or success states.
- Never log or persist credentials without explicit user consent.
- Keep the app scoped to the home network or a private tunnel.
- Treat the router admin page as sensitive even on the LAN.
- Revisit cleartext HTTP if the firmware supports HTTPS.
- Update the router firmware before enabling any remote path.

## Open questions

1. Which MR80X hardware revision and firmware build is in use?
2. Does the router expose a VPN server, or only the web admin page?
3. Is the Converge connection behind carrier-grade NAT?
4. Is there an always-on Linux device available for an overlay network?
5. Should credentials be session-only, or is opt-in secure storage wanted?
6. Is a vendor cloud path acceptable, or should everything stay local/VPN-only?

## Related documents

- [README](../README.md) — setup, build, test, and scope summary
- [Roadmap](ROADMAP.md) — phase mapping to the development planner
- [Development planner PDF](../Mercusys_Manager_Development_Planner.pdf)
- [Screenshots](screenshots/) — light, dark, and large-text captures
