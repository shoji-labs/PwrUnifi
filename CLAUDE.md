# PwrUnifi directives

UniFi = three transports, one connection: `Connect-UniFiCloud` (api.ui.com,
Network only), `Connect-UniFiConnector` (same account key, proxies into a
remote console's `/proxy/` - Protect IS reachable this way),
`Connect-UniFiConsole` (LAN console, console-level key, `-SkipCertificateCheck`
default on; `-LoginItem` logs in as a local console user and holds a session
instead of a key). Every data cmdlet rides the one active connection; end
with `Disconnect-UniFi`. `Invoke-UniFiApi` is internal - probe with
`& (Get-Module PwrUnifi) { Invoke-UniFiApi -Path ... -AsJson }`; a path used
twice becomes a typed cmdlet.

- Output is typed `PwrUnifi.*` objects: summary columns arrive with the list
  call; drill-down members (`.Roles`, `.Members`, `.Permissions`, `.Groups`)
  evaluate on first access and memoise; `.Data` is the raw record. Factories
  in `_UniFiObjects.ps1`, default tables in `PwrUnifi.format.ps1xml`.

- Keys: prefer `OnePasswordItem`/`ApiKeyRef`; 401 auto-clears the PwrOnePass
  cache and retries once. Never echo a key; never put one in a URL.
- An account-level key gets 401 at the console itself, and a console-level key
  only works at its own console. Different keys, not interchangeable.
- Times: `-Start`/`-End`/`TimeZoneId` interpret the DateTime as wall clock in
  that zone (default local); pass the zone the value was written in.
- Protect video: `Export-UniFiClip` (real-time works instantly on LAN;
  through the connector relay big real-time streams can 408 - retry with
  `-Fps 4` for a 60x timelapse, which completes). Snapshots:
  `Save-UniFiSnapshot`.
- Endpoint catalog + probe results: `skills/unifi-access/SKILL.md` and its
  `reference/`.
