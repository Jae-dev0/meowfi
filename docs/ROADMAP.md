# Roadmap

This roadmap translates the development planner into Flutter work. The PDF in
the repository root remains the authoritative scope document; phase numbers and
intent below follow it, and anything not yet verified on hardware is marked as
such.

## Current milestone

**Milestone 1 — interface and honest reachability.** Complete.

- Full demo experience for overview, devices, Wi-Fi, network and settings.
- Reachability probe with timeout, HTTP status and latency reporting.
- No real authentication, reads, writes or credential storage.
- Android package, minSdk 29 and permissions configured.
- Analyze clean; unit, widget and 2× text tests passing.

## Phase 1 — hardware and firmware discovery

Status: **not started (requires the router).**

- Record the exact MR80X hardware revision and firmware build.
- Capture the admin page over HTTP: login form, cookies, CSRF tokens, redirects.
- Identify read endpoints for status, WAN/LAN, DHCP leases, wireless clients.
- Identify write endpoints for Wi-Fi, guest network, block/unblock, reboot.
- Note firmware differences and whether any local API is documented.
- Decide whether to drive the web UI, a local API, or a supported integration.

Exit criterion: a written endpoint map with request/response examples for every
operation the UI needs.

## Phase 2 — authentication and session handling

Status: **blocked by Phase 1.**

- Implement real sign-in against the mapped flow.
- Keep credentials only for the lifetime of the session unless the user opts in
  to secure storage; do not log them.
- Handle expired sessions, router reboots, and the router’s own lockout rules.
- Add a real `RouterClient` implementation behind the existing interface.

Exit criterion: the app can sign in, read a snapshot, and sign out against a
lab router without storing a password by default.

## Phase 3 — real read-only management

Status: **blocked by Phase 2.**

- Replace demo snapshots with router reads: WAN status, uptime, devices,
  Wi-Fi configuration, DNS, DHCP leases.
- Preserve demo mode as an explicit, labeled entry point for development.
- Add fixtures recorded from Phase 1 so tests do not need hardware.
- Re-check loading, empty and error states against real latency and failures.

Exit criterion: every read-only screen works on hardware with demo mode still
available.

## Phase 4 — writes and destructive actions

Status: **blocked by Phase 2.**

- Wi-Fi and guest-network edits, enable/disable.
- Device block/unblock.
- Reboot, with confirmation and reconnect guidance.
- Serialize mutations, show progress, and reconcile the snapshot after each
  change. Failures must be visible, never optimistic-only.

Exit criterion: each write is verified on hardware, including the disconnect
and reconnect behavior described in the UI.

## Phase 5 — remote access

Status: **planned; intentionally not configured.**

The app currently shows an informational safety note: remote access is off, the
admin page must not be exposed, and carrier-grade NAT can block an inbound VPN.
There is no switch, port opening, or tunnel creation in this build.

A real remote path is considered only after local reads and writes are verified:

1. Confirm the phone can reach the router through a VPN, overlay network, or a
   router VPN server.
2. Check the Converge WAN address for carrier-grade NAT before planning any
   inbound port forward.
3. Prefer a router VPN server if the firmware has one; otherwise use an overlay
   network such as Tailscale or ZeroTier on an always-on home device.
4. Add home/remote address profiles, connection-path state, HTTPS or tunnel-only
   credentials, and re-authentication to the app.
5. Never expose the admin page on a public address.

See [FEATURES_AND_FUTURE.md](FEATURES_AND_FUTURE.md) for the full remote-access
options and app-side requirements.

## Phase 6 — hardening and release

Status: **planned.**

- Credential storage decision and secure implementation if needed.
- Local-subnet guard, request timeouts, retry policy and clearer offline UX.
- Accessibility pass at large text sizes and with a screen reader.
- App icon, splash screen, signed release build and versioning.
- Privacy note covering what stays on the device and what is sent to the router.

## Known gaps in the current build

| Area | State |
| --- | --- |
| Real sign-in | Not implemented |
| Real reads | Not implemented |
| Real writes | Refused explicitly |
| Credential storage | Not implemented |
| Remote access | Informational safety note only |
| Firmware update | Out of current scope |
| APK build | Debug APK verified (package, minSdk 29, icons) |
| Automated tests | Unit, widget, 2× text; no hardware tests |
