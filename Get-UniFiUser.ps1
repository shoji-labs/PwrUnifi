#requires -Version 7.0
function Get-UniFiUser {
    <#
    .SYNOPSIS
        The console's UniFi OS users and admins, as PwrUnifi.User objects.
        The summary columns arrive with the one list call; Roles, Groups,
        Permissions and Scopes evaluate on first access - .Roles costs nothing
        (the records embed them) and each role drills further (.Members).
        Uses the private users API, so it needs a session connection
        (Connect-UniFiConsole -LoginItem, or the connector); a key-only
        console answers 401 here.
    .EXAMPLE
        Get-UniFiUser
        # table: Name, Username, Email, Status, Local, RoleNames
    .EXAMPLE
        (Get-UniFiUser -Name alice).Roles
        # the roles this user belongs to (free - no extra call)
    .EXAMPLE
        Get-UniFiUser -Role 'Super Admin'
        # users holding a role whose name matches
    .EXAMPLE
        (Get-UniFiUser -Name hazel).Permissions
        # lazy detail map: app scope -> granted levels; .Data is the raw record

    .LINK
        https://shoji-labs.github.io/docs/pwrunifi/get-unifiuser
    #>
    [CmdletBinding(HelpUri = 'https://shoji-labs.github.io/docs/pwrunifi/get-unifiuser')]
    param(
        # Substring of the full name, username or email.
        [string]$Name,

        # Keep only users holding a role whose name matches this substring.
        [string]$Role
    )

    foreach ($raw in Get-UniFiUserPayload) {
        $user = New-UniFiUserObject -Data $raw
        if ($Name -and $user.Name -notlike "*$Name*" -and
                $user.Username -notlike "*$Name*" -and $user.Email -notlike "*$Name*") { continue }
        if ($Role -and $user.RoleNames -notlike "*$Role*") { continue }
        $user
    }
}
