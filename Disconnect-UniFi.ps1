#requires -Version 7.0
function Disconnect-UniFi {
    <#
    .SYNOPSIS
        Drop the active connection. A session login is logged out on the
        console first (best effort); an API-key connection is just forgotten.

    .LINK
        https://shoji-labs.github.io/docs/pwrunifi/disconnect-unifi
    #>
    [CmdletBinding(HelpUri = 'https://shoji-labs.github.io/docs/pwrunifi/disconnect-unifi')]
    param()

    if (-not $script:Connection) { return }
    if ($script:Connection.WebSession) {
        try { Invoke-UniFiRequest -Path '/api/auth/logout' -Method Post -TimeoutSec 15 | Out-Null }
        catch { Write-Verbose "Logout ignored: $_" }
    }
    $script:Connection = $null
}
