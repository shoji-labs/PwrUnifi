#requires -Version 7.0
function Connect-UniFiConsole {
    <#
    .SYNOPSIS
        Connect directly to a UniFi OS console on the local network (local
        mode). Needs a console-level API key - console web UI: avatar ->
        API Keys -> New API Key - which is a different key than the account
        one from unifi.ui.com; a console rejects an account-level key with 401.
    .EXAMPLE
        Connect-UniFiConsole -BaseUrl https://192.0.2.1 -OnePasswordItem 'UniFi Console'
        Invoke-UniFiApi -Path /proxy/protect/api/bootstrap
    .EXAMPLE
        Connect-UniFiConsole -BaseUrl https://192.0.2.1 -LoginItem 'Console local user'
        Get-UniFiCamera

    .LINK
        https://shoji-labs.github.io/docs/pwrunifi/connect-unificonsole
    #>
    [CmdletBinding(DefaultParameterSetName = 'OnePass', HelpUri = 'https://shoji-labs.github.io/docs/pwrunifi/connect-unificonsole')]
    param(
        [Parameter(Mandatory)]
        [string]$BaseUrl,

        [Parameter(ParameterSetName = 'OnePass')]
        [string]$OnePasswordItem,

        [Parameter(ParameterSetName = 'OnePass')]
        [Parameter(ParameterSetName = 'Login')]
        [string]$Vault,

        # A 1Password Login item for a LOCAL console user. Logs in and holds a
        # session instead of an API key: reaches the private APIs
        # (/proxy/protect/api, /proxy/network/api); the integration APIs
        # answer 401 to a session.
        [Parameter(ParameterSetName = 'Login', Mandatory)]
        [string]$LoginItem,

        [Parameter(ParameterSetName = 'OnePass')]
        [string]$Field = 'credential',

        [Parameter(ParameterSetName = 'Ref', Mandatory)]
        [string]$ApiKeyRef,

        [Parameter(ParameterSetName = 'Literal', Mandatory)]
        [string]$ApiKey,

        # Self-signed on LAN consoles; on by default, opt out with $false.
        [bool]$SkipCertificateCheck = $true
    )

    if ($PSCmdlet.ParameterSetName -eq 'Login') {
        $login = Connect-UniFiSession -BaseUrl $BaseUrl -LoginItem $LoginItem -Vault $Vault -SkipCertificateCheck $SkipCertificateCheck
        $script:Connection = [ordered]@{
            Mode                 = 'Console'
            Base                 = $BaseUrl.TrimEnd('/')
            Headers              = @{}
            Key                  = $null
            KeyRef               = $null
            SkipCertificateCheck = $SkipCertificateCheck
            ConsoleId            = $null
            SiteId               = $null
            WebSession           = $login.WebSession
            Csrf                 = $login.Csrf
            LoginItem            = $LoginItem
            LoginVault           = $Vault
        }
        Write-Verbose "Connected: Console $($script:Connection.Base) (session login)."
        return Get-UniFiConnection
    }

    $keyParams = @{}
    foreach ($k in 'OnePasswordItem', 'Vault', 'Field', 'ApiKeyRef', 'ApiKey') {
        if ($PSBoundParameters.ContainsKey($k)) { $keyParams[$k] = $PSBoundParameters[$k] }
    }
    $resolved = Resolve-UniFiKey @keyParams

    $script:Connection = [ordered]@{
        Mode                 = 'Console'
        Base                 = $BaseUrl.TrimEnd('/')
        Headers              = @{ 'X-API-Key' = $resolved.Key }
        Key                  = $resolved.Key
        KeyRef               = $resolved.Ref
        SkipCertificateCheck = $SkipCertificateCheck
        ConsoleId            = $null
        SiteId               = $null
    }

    Write-Verbose "Connected: Console $($script:Connection.Base)."
    Get-UniFiConnection
}
