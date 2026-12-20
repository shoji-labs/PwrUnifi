#requires -Version 7.0
function Connect-UniFiCloud {
    <#
    .SYNOPSIS
        Connect to the UniFi cloud API (api.ui.com) with an account-level API
        key. Covers the Network app only - Protect is not served through it;
        use Connect-UniFiConnector for a remote console.
    .EXAMPLE
        Connect-UniFiCloud -OnePasswordItem 'unifi.ui.com API Key'
        Get-UniFiSite

    .LINK
        https://shoji-labs.github.io/docs/pwrunifi/connect-unificloud
    #>
    [CmdletBinding(DefaultParameterSetName = 'OnePass', HelpUri = 'https://shoji-labs.github.io/docs/pwrunifi/connect-unificloud')]
    param(
        [Parameter(ParameterSetName = 'OnePass')]
        [string]$OnePasswordItem,

        [Parameter(ParameterSetName = 'OnePass')]
        [string]$Vault,

        [Parameter(ParameterSetName = 'OnePass')]
        [string]$Field = 'credential',

        [Parameter(ParameterSetName = 'Ref', Mandatory)]
        [string]$ApiKeyRef,

        [Parameter(ParameterSetName = 'Literal', Mandatory)]
        [string]$ApiKey
    )

    $resolved = Resolve-UniFiKey @PSBoundParameters

    $script:Connection = [ordered]@{
        Mode                 = 'Cloud'
        Base                 = 'https://api.ui.com'
        Headers              = @{ 'X-API-Key' = $resolved.Key }
        Key                  = $resolved.Key
        KeyRef               = $resolved.Ref
        SkipCertificateCheck = $false
        ConsoleId            = $null
        SiteId               = $null
    }

    Write-Verbose 'Connected: Cloud (https://api.ui.com).'
    Get-UniFiConnection
}
