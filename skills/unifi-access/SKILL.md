---
name: unifi-access
description: Read when calling UniFi APIs (cloud api.ui.com, the connector console proxy, or a LAN console), mapping UniFi endpoints, exporting Protect clips/snapshots, or debugging UniFi 401/404/408.
---

# UniFi access with PwrUnifi

## The three transports

| Mode | Base | Auth | Notes |
|---|---|---|---|
| Cloud | `https://api.ui.com` | header `X-API-Key` (account key from unifi.ui.com avatar -> API Keys) | `/v1/sites` only in practice; Protect is NOT on the cloud API |
| Connector | `https://api.ui.com/v1/connector/consoles/<hostId>` | same account key | generic proxy into the console: request path X arrives at the console as `/proxy/X`. Docs state the flow as `api.ui.com -> console http://127.0.0.1/proxy/[path]`. Console firmware >= 5.0.3 |
| Console | `https://<console ip>` | header `X-API-Key` with a CONSOLE-level key (console UI avatar -> API Keys -> New API Key) | self-signed: `-SkipCertificateCheck`. Account-level keys get 401 here |

Console mode also takes `-LoginItem <1Password Login item>` for a LOCAL console
user: it POSTs `/api/auth/login`, keeps the TOKEN cookie in a web session (in
memory only), sends `X-CSRF-Token` on non-GET requests and logs in again once on
401. A session reaches the private APIs (`proxy/protect/api`,
`proxy/network/api`); the integration APIs answer 401 to it (seen 2026-12-12).

`<hostId>`/consoleId = the `HostId` from `Get-UniFiSite`
(`<MAC><hexpadding>:<port>`, e.g. `0CEA14...9B82:871637753`). Either with or
without the `:` suffix works; keep it.

## Official API surfaces (see reference/, mapped live 2026-12-12)

- `reference/endpoints-network.md` - Network integration API v11.1.61
  (79 endpoints, `proxy/network/integration/...`), spec at
  `https://developer.ui.com/network/v11.1.61/openapi.json`.
- `reference/endpoints-protect.md` - Protect integration API v7.4.118
  (83 endpoints, `proxy/protect/integration/v1/...`), spec at
  `https://developer.ui.com/protect/v7.4.118/openapi.json`.
- `reference/probe-protect.txt` / `probe-network.txt` - status of every
  documented GET against a real console: 200 works; 400 route exists,
  missing/placeholder params; 404 placeholder id (route shape uncertain) or
  removed.
- The PRIVATE Protect API (no docs, what the web app uses): GET
  `proxy/protect/api/cameras`, `/api/events` (params `start,end,cameraIds,
  limit,offset`), `/api/events/{id}`, `/api/cameras/{id}/snapshot`,
  and video export below. `proxy/protect/api/bootstrap` prints nvr identity
  (name, version, `host` = the LAN IP the console announces, timezone).
  `meta/info` route table is GONE in 7.4 - no self-describing private API.
- The PRIVATE users API (UniFi OS accounts, session only; probed live
  2026-12-13): GET `proxy/users/api/v2/users` - each record embeds the full
  `roles`, `groups`, `permissions`, `scopes`; GET `proxy/users/api/v2/roles`
  - the role catalog with `users_count`, but `role.users` stays EMPTY even
  with `?with=users`, so role membership is matched client-side by role
  `unique_id` (what `PwrUnifi.Role.Members` does). Single-record paths 404
  (`users/{_id}` and `users/{unique_id}`, `user-roles`, `groups`,
  `permissions`) - list endpoints only.

## Typed output

Data cmdlets return `PwrUnifi.*` objects, not raw JSON: summary columns are
eager (`PwrUnifi.format.ps1xml` picks the default table), details are
ScriptProperties that evaluate on first access and memoise - `User.Roles`
is free (embedded in the list record), `Role.Members` fetches users on
demand, `User.permissions`/`Role.Permissions` are flattened scope -> level
maps, and `.Data` keeps the untouched API record. New object types follow
the same pattern: factories in `_UniFiObjects.ps1` + a view in
`PwrUnifi.format.ps1xml`; PS 7.7 honours neither `IsHidden` on a note
property nor a per-object `PSStandardMembers`, so the ps1xml is the only
reliable way to shape default output.

`Invoke-UniFiApi` is internal (probing is `& (Get-Module PwrUnifi)
{ Invoke-UniFiApi -Path ... -AsJson }`); anything used twice becomes a
typed cmdlet.

## Protect video

Real-time: `GET proxy/protect/api/video/export?camera=<id>&start=<ms>&end=<ms>&channel=0`.
Times are epoch MILLISECONDS (seconds -> 401/404-style failures look random;
uiprotect `to_js_time` = ms).
Timelapse: add `fps=4|8|20|40&type=timelapse` (app's 60x/120x/300x/600x; 60x
of a 52 s window is a 0.9 s file).

Gotchas:

- Through the connector RELAY, real-time exports often die with 408 (even
  12 s slices, and the width/height params do not help); timelapse exports
  complete. On the LAN console real-time is instant. So: LAN console for
  evidence-grade clips, relay for timelapse/screenshots.
- `channel` indexes recorded streams; a bad index 502s from the relay.
  `channel=0` = native.
- The player's chunked stream (`proxy/stream/dest/timerange/...`) answers 403
  for API keys - browser-session auth only.

## Timezones

Convert with `ConvertTo-UniFiEpochMs -DateTime ... -TimeZoneId ...`, passing
the Windows zone id the value was WRITTEN in. A time spoken as "7:23 AM" by
someone in another zone is in their zone, even when it refers to a camera in
the console's zone.

## Auth discipline

`-OnePasswordItem`/`-ApiKeyRef` -> PwrOnePass. 401 clears the cached secret
and retries once (only on 401; never loop). Never put the key in a URL (the
`?apiKey=` form exists but leaks into logs) - header only.

## Statuses, decoded

- 401 at console with an account key -> right route, wrong key class.
- 403 at `proxy/stream/...` -> needs session cookie.
- 404 with `Cannot GET /api/...` body -> route removed/renamed; the body
  echoes the path the console's Protect router actually saw.
- 408 through the connector -> relay timeout (big stream), not your params.
