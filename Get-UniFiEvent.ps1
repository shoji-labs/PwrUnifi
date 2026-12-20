#requires -Version 7.0
function Get-UniFiEvent {
    <#
    .SYNOPSIS
        Protect events on the connected console (GET /proxy/protect/api/events).
        -Start/-End are DateTimes interpreted in -TimeZoneId (default: this
        machine's zone) - pass the zone the times were written in, not the
        camera's zone, when you read them off a wall clock at home.
    .EXAMPLE
        Get-UniFiEvent -Start '2026-12-12 07:20' -End '2026-12-12 07:30'
        Get-UniFiEvent -CameraId <camera-id> -LastMinutes 30

    .LINK
        https://shoji-labs.github.io/docs/pwrunifi/get-unifievent
    #>
    [CmdletBinding(DefaultParameterSetName = 'Range', HelpUri = 'https://shoji-labs.github.io/docs/pwrunifi/get-unifievent')]
    param(
        [Parameter(ParameterSetName = 'Range')]
        [datetime]$Start,

        [Parameter(ParameterSetName = 'Range')]
        [datetime]$End,

        [Parameter(ParameterSetName = 'Recent', Mandatory)]
        [int]$LastMinutes,

        [string]$CameraId,
        [string]$Type,

        # Zone -Start/-End are wall-clock times in. Default: local zone.
        [string]$TimeZoneId = ([TimeZoneInfo]::Local).Id,

        [int]$Limit = 100
    )

    if ($PSCmdlet.ParameterSetName -eq 'Recent') {
        $End   = Get-Date
        $Start = $End.AddMinutes(-$LastMinutes)
    }

    $query = @{ limit = $Limit; offset = 0 }
    if ($PSBoundParameters.ContainsKey('Start')) { $query.start = ConvertTo-UniFiEpochMs -DateTime $Start -TimeZoneId $TimeZoneId }
    if ($PSBoundParameters.ContainsKey('End'))   { $query.end   = ConvertTo-UniFiEpochMs -DateTime $End   -TimeZoneId $TimeZoneId }
    if ($CameraId) { $query.cameraIds = $CameraId }
    if ($Type)     { $query.types     = $Type }

    $events = Invoke-UniFiApi -Path '/proxy/protect/api/events' -Query $query -AsJson -TimeoutSec 30

    $tz = [TimeZoneInfo]::FindSystemTimeZoneById($TimeZoneId)
    $events | ForEach-Object {
        [pscustomobject]@{
            Id         = $_.id
            Type       = $_.type
            Camera     = $_.camera
            Start      = [TimeZoneInfo]::ConvertTime([DateTimeOffset]::FromUnixTimeMilliseconds($_.start), $tz).DateTime
            End        = [TimeZoneInfo]::ConvertTime([DateTimeOffset]::FromUnixTimeMilliseconds($_.end), $tz).DateTime
            Score      = $_.score
            Detects    = @($_.smartDetectTypes) -join ','
            Thumbnail  = $_.thumbnail
        }
    }
}
