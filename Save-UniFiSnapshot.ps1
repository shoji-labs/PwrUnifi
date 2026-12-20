#requires -Version 7.0
function Save-UniFiSnapshot {
    <#
    .SYNOPSIS
        Save the camera's current snapshot (integration GET
        /v1/cameras/{id}/snapshot) to -OutFile (default: <CameraName>_<utc>.jpg
        in the current directory). Connector and Console modes.

    .LINK
        https://shoji-labs.github.io/docs/pwrunifi/save-unifisnapshot
    #>
    [CmdletBinding(HelpUri = 'https://shoji-labs.github.io/docs/pwrunifi/save-unifisnapshot')]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string]$CameraId,

        [string]$OutFile,

        # 'integration' = documented public route; 'legacy' = /api/cameras/{id}/snapshot
        [ValidateSet('integration', 'legacy')]
        [string]$Via = 'integration',

        [int]$TimeoutSec = 60
    )

    if (-not $OutFile) {
        $name = (Invoke-UniFiApi -Path "/proxy/protect/api/cameras/$CameraId" -AsJson -TimeoutSec 30).name
        $safe  = ($name -replace '[^\w.\-]+', '_')
        $OutFile = Join-Path (Get-Location).Path ('{0}_{1:yyyyMMdd_HHmmss}.jpg' -f $safe, (Get-Date).ToUniversalTime())
    }

    $path = if ($Via -eq 'integration') { "/proxy/protect/integration/v1/cameras/$CameraId/snapshot" }
            else                        { "/proxy/protect/api/cameras/$CameraId/snapshot" }

    Invoke-UniFiApi -Path $path -OutFile $OutFile -TimeoutSec $TimeoutSec
}
