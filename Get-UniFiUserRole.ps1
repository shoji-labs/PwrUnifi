#requires -Version 7.0
function Get-UniFiUserRole {
    <#
    .SYNOPSIS
        The console's admin roles (UniFi OS user roles), as PwrUnifi.Role
        objects. Name, Key, Level, System and UserCount arrive with the list
        call; Members, Permissions and Resources evaluate on first access.
        Needs a session connection (Connect-UniFiConsole -LoginItem, or the
        connector); a key-only console answers 401 here.
    .EXAMPLE
        Get-UniFiUserRole
        # table: Name, Key, Level, System, UserCount
    .EXAMPLE
        (Get-UniFiUserRole -Name 'Super Admin').Members
        # the users holding this role (one users call, on first access)
    .EXAMPLE
        Get-UniFiUserRole -User hazel
        # the roles hazel belongs to

    .LINK
        https://shoji-labs.github.io/docs/pwrunifi/get-unifiuserrole
    #>
    [CmdletBinding(HelpUri = 'https://shoji-labs.github.io/docs/pwrunifi/get-unifiuserrole')]
    param(
        # Substring of the role name or system key.
        [string]$Name,

        # Keep only the roles held by the user whose name, username or email
        # matches this substring.
        [string]$User
    )

    if ($script:Connection.Mode -eq 'Cloud') {
        throw 'Roles live on the console: use Connect-UniFiConnector or Connect-UniFiConsole.'
    }

    $response = Invoke-UniFiApi -Path '/proxy/users/api/v2/roles' -AsJson -TimeoutSec 30
    $roles = @(foreach ($raw in @($response.data)) {
        if ($null -ne $raw) { New-UniFiRoleObject -Data $raw }
    })

    if ($Name) {
        $roles = @($roles | Where-Object { $_.Name -like "*$Name*" -or $_.Key -like "*$Name*" })
    }
    if ($User) {
        $targets = @(Get-UniFiUser -Name $User)
        if (-not $targets) { throw "No user matches '$User'." }
        $heldIds = @(foreach ($target in $targets) { $target.Roles.Id }) | Select-Object -Unique
        $roles = @($roles | Where-Object { $_.Id -in $heldIds })
    }
    $roles
}
