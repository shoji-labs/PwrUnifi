# PwrUnifi - UniFi access with three transport modes:
#
#   Cloud      api.ui.com account-level API keys. Network app only
#              (Protect is NOT reachable through it).
#   Connector  api.ui.com/v1/connector/consoles/<consoleId>/proxy/<app>/...
#              proxies straight into a remote console's /proxy/ path - this is
#              how a console across the world is reached without VPN. Needs an
#              account-level key with access to the site.
#   Console    https://<console-lan-ip> directly, /proxy/<app>/... - local
#              mode, needs a console-level API key (console UI: avatar ->
#              API Keys). Self-signed cert, so -SkipCertificateCheck.
#
# One connection at a time lives in $script:Connection; every cmdlet rides on
# Invoke-UniFiApi. Secrets are never stored - a resolved key lives only as
# long as the connection, and 401 clears the PwrOnePass cache and retries once.

$script:Connection = $null

# Module-scope state must be initialised at load time (a lazily-tested
# $script: variable throws under Set-StrictMode -Version Latest).

. (Join-Path $PSScriptRoot '_UniFiCommon.ps1')

# Object factories: PwrUnifi.* types with lazy drill-down properties. The data
# cmdlets return these; nothing here is exported.
. (Join-Path $PSScriptRoot '_UniFiObjects.ps1')

$files = @(
    'Connect-UniFiCloud',
    'Connect-UniFiConnector',
    'Connect-UniFiConsole',
    'Get-UniFiConnection',
    'Disconnect-UniFi',
    'Invoke-UniFiApi',
    'Get-UniFiSite',
    'Get-UniFiNetwork',
    'Get-UniFiRoute',
    'Get-UniFiUser',
    'Get-UniFiUserRole',
    'Get-UniFiCamera',
    'Get-UniFiEvent',
    'Save-UniFiSnapshot',
    'Export-UniFiClip'
)

foreach ($name in $files) {
    . (Join-Path $PSScriptRoot ($name + '.ps1'))
}

# Invoke-UniFiApi is the internal engine every cmdlet rides: loaded, not
# exported. Reach the API through a typed cmdlet, not a raw path.
Export-ModuleMember -Function ($files | Where-Object { $_ -ne 'Invoke-UniFiApi' })
