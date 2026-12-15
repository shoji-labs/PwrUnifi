#requires -Version 7.0
function Invoke-UniFiApi {
    <#
    .SYNOPSIS
        Generic call against the active connection. Paths are relative to the
        connection base: Cloud -> /v1/...; Connector and Console ->
        /proxy/<app>/... . Returns the raw response; -AsJson returns the
        parsed body, -OutFile saves bytes (video, snapshots).
    .EXAMPLE
        Invoke-UniFiApi -Path /proxy/protect/api/bootstrap -AsJson
        Invoke-UniFiApi -Path /proxy/protect/api/video/export -Query @{ camera='...'; start=1; end=2 } -OutFile clip.mp4
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Path,

        [ValidateSet('Get', 'Post', 'Put', 'Patch', 'Delete')]
        [string]$Method = 'Get',

        # Hashtable/array serialized as JSON body for POST/PUT/PATCH.
        $Body,

        # Query string parameters.
        [hashtable]$Query,

        # Save the response body to this file instead of returning it.
        [string]$OutFile,

        # Parse and return the JSON body (ignored with -OutFile).
        [switch]$AsJson,

        [int]$TimeoutSec = 60
    )

    $response = Invoke-UniFiRequest -Path $Path -Method $Method -Body $Body -Query $Query -OutFile $OutFile -TimeoutSec $TimeoutSec

    if ($OutFile) { return Get-Item $OutFile }
    if ($AsJson)  { return $response.Content | ConvertFrom-Json }
    return $response
}
