#requires -Version 7.0
function Get-UniFiSite {
    <#
    .SYNOPSIS
        List the sites reachable with the account-level key (GET
        /v1/sites), projected to SiteId / HostId / Name / Desc / TimeZone /
        GatewayMac. Works in Cloud mode; in Connector mode it reports the one
        console the connection is pointed at.

    .LINK
        https://shoji-labs.github.io/docs/pwrunifi/get-unifisite
    #>
    [CmdletBinding(HelpUri = 'https://shoji-labs.github.io/docs/pwrunifi/get-unifisite')]
    param()

    if (-not $script:Connection) { throw 'Not connected. Run Connect-UniFiCloud first.' }

    if ($script:Connection.Mode -ne 'Cloud') {
        $boot = Invoke-UniFiApi -Path '/proxy/protect/api/bootstrap' -AsJson -TimeoutSec 30
        return [pscustomobject]@{
            SiteId     = $script:Connection.SiteId
            HostId     = $script:Connection.ConsoleId
            Name       = $boot.nvr.name
            Desc       = $boot.nvr.name
            TimeZone   = $boot.nvr.timezone
            GatewayMac = $boot.nvr.mac
        }
    }

    $r = Invoke-UniFiApi -Path '/v1/sites' -AsJson
    $r.data | ForEach-Object {
        [pscustomobject]@{
            SiteId     = $_.siteId
            HostId     = $_.hostId
            Name       = $_.meta.name
            Desc       = $_.meta.desc
            TimeZone   = $_.meta.timezone
            GatewayMac = $_.meta.gatewayMac
        }
    }
}
