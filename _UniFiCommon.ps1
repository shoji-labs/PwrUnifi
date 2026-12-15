#requires -Version 7.0
# Internal helpers shared by the exported cmdlets. Not exported.

function Resolve-UniFiKey {
    <#
    .SYNOPSIS
        Resolve an API key from a literal, an op:// reference, or a
        1Password item (+field, default 'credential'). Never echoes the value.
    #>
    [CmdletBinding()]
    param(
        [string]$ApiKey,
        [string]$ApiKeyRef,
        [string]$OnePasswordItem,
        [string]$Vault,
        [string]$Field = 'credential'
    )

    if ($ApiKey)     { return @{ Key = $ApiKey; Ref = $null } }
    if ($ApiKeyRef)  { return @{ Key = (Get-OnePassSecret -Reference $ApiKeyRef); Ref = $ApiKeyRef } }
    if ($OnePasswordItem) {
        $params = @{ Item = $OnePasswordItem; Field = $Field }
        if ($Vault) { $params.Vault = $Vault }
        $secret = Get-OnePassSecret @params
        # Reconstruct the reference the value came from so 401 retry can clear it.
        $vaultName = if ($Vault) { $Vault } else { $env:MyOnePassVault ?? 'Private' }
        return @{ Key = $secret; Ref = "op://${vaultName}/${OnePasswordItem}/${Field}" }
    }
    throw 'No credential given: pass -ApiKey, -ApiKeyRef, or -OnePasswordItem.'
}

function Connect-UniFiSession {
    <#
    .SYNOPSIS
        Log in to a console as a local user (1Password Login item) and return
        the web session holding the TOKEN cookie, plus the CSRF token that
        state-changing requests must carry. Nothing is persisted.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$BaseUrl,
        [Parameter(Mandatory)][string]$LoginItem,
        [string]$Vault,
        [bool]$SkipCertificateCheck = $true
    )

    $vaultName = if ($Vault) { $Vault } else { $env:MyOnePassVault ?? 'Private' }
    $payload = @{
        username   = Get-OnePassSecret -Reference "op://$vaultName/$LoginItem/username"
        password   = Get-OnePassSecret -Reference "op://$vaultName/$LoginItem/password"
        rememberMe = $false
    } | ConvertTo-Json -Compress

    $loginParams = @{
        Uri                  = $BaseUrl.TrimEnd('/') + '/api/auth/login'
        Method               = 'Post'
        Body                 = $payload
        ContentType          = 'application/json'
        SkipCertificateCheck = $SkipCertificateCheck
        SessionVariable      = 'webSession'
        TimeoutSec           = 20
    }
    $response = Invoke-WebRequest @loginParams
    @{
        WebSession = $webSession
        Csrf       = [string]($response.Headers['X-CSRF-Token'] | Select-Object -First 1)
    }
}

function ConvertTo-UniFiEpochMs {
    <#
    .SYNOPSIS
        Convert a DateTime to Unix epoch milliseconds. The value is interpreted
        as wall-clock time in -TimeZoneId (default: this machine's zone), so a
        camera-local timestamp and a timestamp from another zone both convert
        correctly - pass the zone the value was written in.
    #>
    [CmdletBinding()]
    [OutputType([long])]
    param(
        [Parameter(Mandatory)][datetime]$DateTime,
        [string]$TimeZoneId = (TimeZoneInfo)::Local.Id
    )

    $zone = [TimeZoneInfo]::FindSystemTimeZoneById($TimeZoneId)
    $unspecified = [datetime]::SpecifyKind($DateTime, [DateTimeKind]::Unspecified)
    $offset  = $zone.GetUtcOffset($unspecified)
    $dto     = [datetimeoffset]::new($unspecified, $offset)
    return $dto.ToUnixTimeMilliseconds()
}

function Test-UniFiUnauthorized {
    param($ErrorRecord)
    $null -ne $ErrorRecord.Exception.Response -and
        $ErrorRecord.Exception.Response.StatusCode.value__ -eq 401
}

function Invoke-UniFiRequest {
    <#
    .SYNOPSIS
        Core HTTP for the current $script:Connection. JSON bodies from
        hashtables, retry once on 401 with a refreshed 1Password key, and
        optional binary output via -OutFile.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Path,
        [ValidateSet('Get', 'Post', 'Put', 'Patch', 'Delete')]
        [string]$Method = 'Get',
        $Body,
        [hashtable]$Query,
        [string]$OutFile,
        [int]$TimeoutSec = 60
    )

    if (-not $script:Connection) {
        throw 'Not connected. Run Connect-UniFiCloud / Connect-UniFiConnector / Connect-UniFiConsole first.'
    }

    $base = $script:Connection.Base.TrimEnd('/')
    if (-not $Path.StartsWith('/')) { $Path = '/' + $Path }
    $uri = $base + $Path
    if ($Query -and $Query.Count) {
        $qs = ($Query.GetEnumerator() | ForEach-Object {
            '{0}={1}' -f [uri]::EscapeDataString($_.Key), [uri]::EscapeDataString($_.Value)
        }) -join '&'
        $uri += "?$qs"
    }

    $apiParams = @{
        Uri         = $uri
        Method      = $Method
        TimeoutSec  = $TimeoutSec
        SkipCertificateCheck = $script:Connection.SkipCertificateCheck
    }
    if ($script:Connection.WebSession) {
        $apiParams.WebSession = $script:Connection.WebSession
        # UniFi OS wants the CSRF token on every state-changing request.
        if ($Method -ne 'Get' -and $script:Connection.Csrf) {
            $apiParams.Headers = @{ 'X-CSRF-Token' = $script:Connection.Csrf }
        }
    }
    else {
        $apiParams.Headers = $script:Connection.Headers
    }
    if ($Body -is [string])      { $apiParams.Body = $Body }
    elseif ($Body)               { $apiParams.Body  = ($Body | ConvertTo-Json -Depth 10) }
    if ($apiParams.ContainsKey('Body')) { $apiParams.ContentType = 'application/json' }
    if ($OutFile)                { $apiParams.OutFile = $OutFile }

    Write-Verbose "Invoke-UniFiRequest $Method $uri"

    $retried = $false
    while ($true) {
        try {
            return Invoke-WebRequest @apiParams
        }
        catch {
            if ((Test-UniFiUnauthorized $_) -and $script:Connection.KeyRef -and -not $retried) {
                Write-Verbose '401 - clearing cached key and retrying once.'
                Clear-OnePassSecret -Reference $script:Connection.KeyRef -Confirm:$false
                $script:Connection.Key = Get-OnePassSecret -Reference $script:Connection.KeyRef -Force
                $script:Connection.Headers['X-API-Key'] = $script:Connection.Key
                $retried = $true
                continue
            }
            if ((Test-UniFiUnauthorized $_) -and $script:Connection.LoginItem -and -not $retried) {
                Write-Verbose '401 - session expired; logging in again and retrying once.'
                $login = Connect-UniFiSession -BaseUrl $script:Connection.Base -LoginItem $script:Connection.LoginItem -Vault $script:Connection.LoginVault -SkipCertificateCheck $script:Connection.SkipCertificateCheck
                $script:Connection.WebSession = $login.WebSession
                $script:Connection.Csrf = $login.Csrf
                $apiParams.WebSession = $login.WebSession
                if ($apiParams.Headers) { $apiParams.Headers = @{ 'X-CSRF-Token' = $login.Csrf } }
                $retried = $true
                continue
            }
            throw
        }
    }
}
