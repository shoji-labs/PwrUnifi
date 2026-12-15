#requires -Version 7.0
function Get-UniFiConnection {
    <#
    .SYNOPSIS
        Show the active connection (mode, base, console, where the key comes
        from). The key value is never displayed.
    #>
    [CmdletBinding()]
    param()

    if (-not $script:Connection) { return $null }

    [pscustomobject]@{
        PSTypeName  = 'PwrUnifi.Connection'
        Mode        = $script:Connection.Mode
        Base        = $script:Connection.Base
        ConsoleId   = $script:Connection.ConsoleId
        SiteId      = $script:Connection.SiteId
        Auth        = if ($script:Connection.WebSession) { 'Session' } else { 'ApiKey' }
        KeySource   = if ($script:Connection.LoginItem) { "login item '$($script:Connection.LoginItem)'" } else { $script:Connection.KeyRef ?? 'literal' }
    }
}
