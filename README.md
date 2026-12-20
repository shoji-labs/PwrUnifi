# PwrUnifi

UniFi access for the Pwr profile: one connection object, three transport
modes, secrets only via 1Password references.

**Documentation:** [shoji-labs.github.io/docs/pwrunifi](https://shoji-labs.github.io/docs/pwrunifi/). `Get-Help <command> -Online` opens a command's page.

| Mode | Base | Key | Reaches |
|---|---|---|---|
| Cloud | `https://api.ui.com` | account key (`unifi.ui.com` avatar → API Keys) | Network app sites (`/v1/sites`) |
| Connector | `https://api.ui.com/v1/connector/consoles/<consoleId>` | account key | the whole remote console behind `/proxy/...` - Protect included, no VPN |
| Console | `https://<console>` | console-level key (console UI avatar → API Keys) | local `/proxy/...` - Protect, Network, UniFi OS |

Quick start:

```powershell
Connect-UniFiCloud      -ApiKeyRef 'op://Private/<item>/credential'
Get-UniFiSite                       # SiteId + HostId per site
Connect-UniFiConnector  -SiteName default    # borrows the key from the Cloud connection
Get-UniFiCamera
Export-UniFiClip -CameraId <id> -Start '2026-12-12 07:23:05' -End '2026-12-12 07:23:56' -OutFile clip.mp4
```

`-Start`/`-End` are interpreted in `-TimeZoneId` (default: your machine's
zone) - enter times as you read them on your own wall clock.

Data cmdlets return typed objects, not raw JSON: the table columns are
eager, the details are lazy drill-down members that evaluate on first
access, and `.Data` always holds the untouched API record.

```powershell
Get-UniFiUser                             # Name, Username, Email, Status, Local, RoleNames
(Get-UniFiUser -Name alice).Roles         # the roles this user belongs to (no extra call)
Get-UniFiUserRole                         # the console's admin roles
(Get-UniFiUserRole -Name 'Super Admin').Members   # users holding the role
(Get-UniFiUser -Name hazel).Permissions   # app scope -> granted levels
```

`Invoke-UniFiApi` is the private engine behind every cmdlet; reach it only
to probe (`& (Get-Module PwrUnifi) { Invoke-UniFiApi -Path ... -AsJson }`).

Personal sites and their ids live in the companion `MyUnifi` module; this one
stays generic. See `skills/unifi-access/SKILL.md` for the endpoint surface and
the gotchas (Protect is not on the cloud API; console vs account keys are not
interchangeable; relay timeouts on large real-time exports).
