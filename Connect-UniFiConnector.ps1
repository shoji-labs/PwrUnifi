#requires -Version 7.0
function Connect-UniFiConnector {
    <#
    .SYNOPSIS
        Connect to a remote UniFi OS console through the api.ui.com connector
        proxy: requests arrive at the console's own /proxy/ path, so the whole
        console surface (Protect, Network integration, ...) is reachable from
        anywhere with an account-level key. No VPN required.
    .DESCRIPTION
        The consoleId is the site's hostId, visible in Get-UniFiSite output
        (the part before the ':'). Given -SiteId (or -SiteName) the consoleId
        is looked up against /v1/sites first; given -ConsoleId it is used as
        is. All subsequent paths are relative to /proxy/ - e.g.
        proxy/protect/api/cameras or proxy/protect/integration/v1/meta/info.
    .EXAMPLE
        Connect-UniFiCloud -OnePasswordItem 'unifi.ui.com API Key'
        Get-UniFiSite
        Connect-UniFiConnector -SiteName default
        Get-UniFiCamera

    .LINK
        https://shoji-labs.github.io/docs/pwrunifi/connect-unificonnector
    #>
    [CmdletBinding(DefaultParameterSetName = 'Site', HelpUri = 'https://shoji-labs.github.io/docs/pwrunifi/connect-unificonnector')]
    param(
        [Parameter(ParameterSetName = 'Site')]
        [string]$SiteId,

        [Parameter(ParameterSetName = 'Site')]
        [string]$SiteName,

        [Parameter(ParameterSetName = 'Console', Mandatory)]
        [string]$ConsoleId,

        [Parameter(ParameterSetName = 'Site')]
        [Parameter(ParameterSetName = 'Console')]
        [string]$OnePasswordItem,

        [Parameter(ParameterSetName = 'Site')]
        [Parameter(ParameterSetName = 'Console')]
        [string]$Vault,

        [Parameter(ParameterSetName = 'Site')]
        [Parameter(ParameterSetName = 'Console')]
        [string]$Field = 'credential',

        [Parameter(ParameterSetName = 'Site')]
        [Parameter(ParameterSetName = 'Console')]
        [string]$ApiKeyRef,

        [Parameter(ParameterSetName = 'Site')]
        [Parameter(ParameterSetName = 'Console')]
        [string]$ApiKey
    )

    $keyParams = @{}
    foreach ($k in 'OnePasswordItem', 'Vault', 'Field', 'ApiKeyRef', 'ApiKey') {
        if ($PSBoundParameters.ContainsKey($k)) { $keyParams[$k] = $PSBoundParameters[$k] }
    }

    # An existing connection supplies the key when none is given here.
    $borrowedRef = $null
    if (-not $keyParams.Count) {
        if ($script:Connection -and $script:Connection.Key) {
            $keyParams = @{ ApiKey = $script:Connection.Key }
            $borrowedRef = $script:Connection.KeyRef
        }
        else {
            throw 'No credential given and no active connection to borrow one from.'
        }
    }

    if (-not $ConsoleId) {
        if (-not $script:Connection) { throw 'Look up sites first: run Connect-UniFiCloud, then this with -SiteId/-SiteName.' }
        $sites = Get-UniFiSite
        $site = if ($SiteId)   { $sites | Where-Object { $_.SiteId -eq $SiteId } }
                elseif ($SiteName) { $sites | Where-Object { $_.Name -eq $SiteName -or $_.Desc -eq $SiteName } }
                else          { $sites | Select-Object -First 1 }
        if (-not $site) { throw "Site not found (checked $($sites.Count) site(s) on this account)." }
        # hostId carries a ':' suffix; either form works at the connector.
        $ConsoleId = $site.HostId
        $SiteId    = $site.SiteId
    }

    $resolved = Resolve-UniFiKey @keyParams
    if (-not $resolved.Ref) { $resolved.Ref = $borrowedRef }

    $script:Connection = [ordered]@{
        Mode                 = 'Connector'
        Base                 = "https://api.ui.com/v1/connector/consoles/${ConsoleId}"
        Headers              = @{ 'X-API-Key' = $resolved.Key }
        Key                  = $resolved.Key
        KeyRef               = $resolved.Ref
        SkipCertificateCheck = $false
        ConsoleId            = $ConsoleId
        SiteId               = $SiteId
    }

    Write-Verbose "Connected: Connector -> console $ConsoleId."
    Get-UniFiConnection
}
