#requires -Version 7.0
function Get-UniFiRoute {
    <#
    .SYNOPSIS
        List where the gateway sends traffic for remote subnets: the static
        routes configured on it, plus the subnets each site-to-site tunnel
        carries. A destination that appears in neither leaves by the default
        route (the WAN).
    .DESCRIPTION
        Source 'Static' rows come from Settings -> Routing -> Static Routes.
        Source 'SiteVpn' rows are the remote subnets of each site-to-site
        tunnel; Managed is true when the tunnel is maintained by the
        site-to-site mesh and cannot be edited on the console.
    .EXAMPLE
        Get-UniFiRoute | Format-Table Destination, Source, Via, Name, Enabled
        Get-UniFiRoute -Destination 192.168.15

    .LINK
        https://shoji-labs.github.io/docs/pwrunifi/get-unifiroute
    #>
    [CmdletBinding(HelpUri = 'https://shoji-labs.github.io/docs/pwrunifi/get-unifiroute')]
    param(
        # Substring of the destination subnet, e.g. '192.168.15'.
        [string]$Destination,

        # The console's internal site key; 'default' on a single-site console.
        [string]$SiteKey = 'default'
    )

    $networks = @(Get-UniFiNetwork -SiteKey $SiteKey)
    $networkNameById = @{}
    foreach ($network in $networks) { $networkNameById[[string]$network.Id] = $network.Name }

    $response = Invoke-UniFiApi -Path "/proxy/network/api/s/$SiteKey/rest/routing" -AsJson -TimeoutSec 30
    $staticRoutes = $response.data | ForEach-Object {
        $interfaceId = [string]$_.'static-route_interface'
        $interfaceName = if ($interfaceId -and $networkNameById.ContainsKey($interfaceId)) { $networkNameById[$interfaceId] } else { $interfaceId }
        $kind = switch ($_.'static-route_type') {
            'nexthop-route'   { 'NextHop' }
            'interface-route' { 'Interface' }
            'blackhole'       { 'Blackhole' }
            default           { $_ }
        }
        [pscustomobject]@{
            PSTypeName  = 'PwrUnifi.Route'
            Destination = $_.'static-route_network'
            Source      = 'Static'
            Kind        = $kind
            Via         = if ($kind -eq 'NextHop') { $_.'static-route_nexthop' } else { $interfaceName }
            Name        = $_.name
            Distance    = $_.'static-route_distance'
            Enabled     = [bool]$_.enabled
            Managed     = $false
            Id          = $_._id
        }
    }

    $tunnelRoutes = foreach ($network in $networks | Where-Object { $_.Purpose -eq 'site-vpn' }) {
        foreach ($subnet in $network.RemoteSubnets) {
            [pscustomobject]@{
                PSTypeName  = 'PwrUnifi.Route'
                Destination = $subnet
                Source      = 'SiteVpn'
                Kind        = 'Interface'
                Via         = $network.Name
                Name        = $network.Name
                Distance    = $null
                Enabled     = $network.Enabled
                Managed     = $network.Managed
                Id          = $network.Id
            }
        }
    }

    @($staticRoutes) + @($tunnelRoutes) |
        Where-Object { $_ -and (-not $Destination -or $_.Destination -like "*$Destination*") } |
        Sort-Object Destination
}
