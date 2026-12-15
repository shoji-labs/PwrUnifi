#requires -Version 7.0
function Get-UniFiCamera {
    <#
    .SYNOPSIS
        List Protect cameras on the connected console (Connector or Console
        mode; the cloud API does not serve Protect). Pass -Name for a
        substring filter; returns objects usable straight by
        Export-UniFiClip / Save-UniFiSnapshot.
    .EXAMPLE
        Get-UniFiCamera | Format-Table
        Get-UniFiCamera -Name gate
    #>
    [CmdletBinding()]
    param(
        [string]$Name
    )

    $cameras = Invoke-UniFiApi -Path '/proxy/protect/api/cameras' -AsJson -TimeoutSec 30

    $cameras | ForEach-Object {
        [pscustomobject]@{
            Id         = $_.id
            Name       = $_.name
            Type       = $_.type
            Mac        = $_.mac
            Address    = $_.address
            State      = $_.state
            Recording  = $_.recordingSettings.mode
            Channels   = @($_.channels | ForEach-Object { $_.width }) -join 'x'
            Rtsp       = $_.rtspUrl  # usually hidden; $null is normal
        }
    } | Where-Object { -not $Name -or $_.Name -like "*$Name*" }
}
