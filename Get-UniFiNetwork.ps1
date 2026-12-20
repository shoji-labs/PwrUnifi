#requires -Version 7.0
function Get-UniFiNetwork {
    <#
    .SYNOPSIS
        List the networks configured on the console: LANs/VLANs, WANs, VPN
        servers and site-to-site tunnels. Uses the Network application's
        private API, so it works with a session login as well as through the
        connector. Secrets (keys, pre-shared keys) are never returned.
    .EXAMPLE
        Get-UniFiNetwork | Format-Table Name, Purpose, Subnet, RemoteSubnets
        Get-UniFiNetwork -Name guest

    .LINK
        https://shoji-labs.github.io/docs/pwrunifi/get-unifinetwork
    #>
    [CmdletBinding(HelpUri = 'https://shoji-labs.github.io/docs/pwrunifi/get-unifinetwork')]
    param(
        # Substring of the network name.
        [string]$Name,

        # The console's internal site key; 'default' on a single-site console.
        [string]$SiteKey = 'default'
    )

    if ($script:Connection.Mode -eq 'Cloud') {
        throw 'Networks live on the console: use Connect-UniFiConnector or Connect-UniFiConsole.'
    }

    $response = Invoke-UniFiApi -Path "/proxy/network/api/s/$SiteKey/rest/networkconf" -AsJson -TimeoutSec 30
    $response.data | ForEach-Object {
        [pscustomobject]@{
            PSTypeName    = 'PwrUnifi.Network'
            Id            = $_._id
            Name          = $_.name
            Purpose       = $_.purpose
            Subnet        = $_.ip_subnet
            VlanId        = $_.vlan
            VpnType       = $_.vpn_type
            RemoteSubnets = @($_.remote_vpn_subnets | Where-Object { $_ })
            InterfaceName = $_.ifname
            Enabled       = [bool]$_.enabled
            Managed       = [bool]$_.attr_no_edit
        }
    } | Where-Object { -not $Name -or $_.Name -like "*$Name*" }
}
