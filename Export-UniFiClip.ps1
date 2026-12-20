#requires -Version 7.0
function Export-UniFiClip {
    <#
    .SYNOPSIS
        Download a Protect video clip (GET /proxy/protect/api/video/export).
        -Start/-End are DateTimes interpreted in -TimeZoneId - the zone the
        times were WRITTEN IN (your wall clock), not necessarily the camera's;
        they are converted to epoch ms for the API.
    .DESCRIPTION
        Real-time export streams the window at full quality. On the console's
        own network (Console mode) that is instant; through the api.ui.com
        connector relay, large real-time streams can hit relay timeouts - if
        that happens, add -Fps (4 = 60x, 8 = 120x, 20 = 300x, 40 = 600x per
        the Protect app) to get a timelapse export instead, or narrow the
        window. Timelapse exports complete through the relay.
    .EXAMPLE
        # 7:23 AM Pacific on a Costa Rica camera, over the relay:
        Export-UniFiClip -CameraId <camera-id> `
            -Start '2026-12-12 07:23:05' -End '2026-12-12 07:23:56' `
            -OutFile clip.mp4
    .EXAMPLE
        # On the console LAN, real-time 4K:
        Export-UniFiClip -CameraId $cam -Start (Get-Date).AddMinutes(-15) -OutFile recent.mp4

    .LINK
        https://shoji-labs.github.io/docs/pwrunifi/export-unificlip
    #>
    [CmdletBinding(HelpUri = 'https://shoji-labs.github.io/docs/pwrunifi/export-unificlip')]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string]$CameraId,

        [Parameter(Mandatory)]
        [datetime]$Start,

        # Default: now.
        [datetime]$End,

        # Zone -Start/-End are wall-clock times in. Default: local zone.
        [string]$TimeZoneId = ([TimeZoneInfo]::Local).Id,

        # Timelapse fps; omit for real-time. Protect app: 4/8/20/40.
        [ValidateRange(1, 1000)]
        [int]$Fps,

        # Recorded stream to export: 0 = native/high, higher = lower quality
        # (multi-lens cameras have per-lens channels).
        [int]$Channel = 0,

        [string]$OutFile,

        [int]$TimeoutSec = 240
    )

    if (-not $PSBoundParameters.ContainsKey('End')) { $End = Get-Date }
    $startMs = ConvertTo-UniFiEpochMs -DateTime $Start -TimeZoneId $TimeZoneId
    $endMs   = ConvertTo-UniFiEpochMs -DateTime $End   -TimeZoneId $TimeZoneId
    if ($endMs -le $startMs) { throw '-End must be after -Start.' }

    $query = @{ camera = $CameraId; start = $startMs; end = $endMs; channel = $Channel }
    if ($PSBoundParameters.ContainsKey('Fps')) {
        $query.fps  = $Fps
        $query.type = 'timelapse'
    }

    if (-not $OutFile) {
        $startUtc = [DateTimeOffset]::FromUnixTimeMilliseconds($startMs).UtcDateTime
        $endUtc   = [DateTimeOffset]::FromUnixTimeMilliseconds($endMs).UtcDateTime
        $name     = '{0}_{1:yyyyMMdd_HHmmss}-{2:HHmmss}Z.mp4' -f $CameraId.Substring(0, 8), $startUtc, $endUtc
        $OutFile  = Join-Path (Get-Location).Path $name
    }

    Invoke-UniFiApi -Path '/proxy/protect/api/video/export' -Query $query -OutFile $OutFile -TimeoutSec $TimeoutSec
}
