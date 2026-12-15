#requires -Version 7.0
# Factories for the rich objects the data cmdlets return. Not exported.
#
# Every type wraps one raw API record. Cheap scalars are projected at creation
# (so a plain Format-Table costs no extra calls) and the details are
# ScriptProperties that evaluate on FIRST access and memoise in the Cache:
# (Get-UniFiUser).Roles is free because the list already carried the role
# records; a role's .Members makes the one call it needs, and only if someone
# reads it. The raw API payload stays on the object as .Data. The default
# table comes from PwrUnifi.format.ps1xml (summary columns only).

function ConvertTo-UniFiPermissionMap {
    <#
    .SYNOPSIS
        Flatten the API's permissions array ([{ "app.management": ["admin"] }])
        into one ordered map of scope -> granted levels. Internal.
    #>
    [CmdletBinding()]
    param($Permissions)

    $map = [ordered]@{}
    foreach ($entry in @($Permissions)) {
        if ($null -eq $entry) { continue }
        foreach ($scope in $entry.PSObject.Properties) {
            $map[$scope.Name] = @($scope.Value)
        }
    }
    return $map
}

function Get-UniFiUserPayload {
    <#
    .SYNOPSIS
        One call to the private users API, returning the raw user records.
        Shared by Get-UniFiUser and the lazy PwrUnifi.Role.Members. Internal.
    #>
    [CmdletBinding()]
    param()

    if ($script:Connection.Mode -eq 'Cloud') {
        throw 'Users live on the console: use Connect-UniFiConnector or Connect-UniFiConsole.'
    }
    $response = Invoke-UniFiApi -Path '/proxy/users/api/v2/users' -AsJson -TimeoutSec 30
    @(foreach ($raw in @($response.data)) { if ($null -ne $raw) { $raw } })
}

function New-UniFiGroupObject {
    <#
    .SYNOPSIS
        Build the PwrUnifi.Group for one group record embedded in a user.
        Internal.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][psobject]$Data)

    $group = [pscustomobject]@{
        PSTypeName = 'PwrUnifi.Group'
        Id         = $Data.unique_id
        Name       = $Data.name
        Path       = $Data.system_name
    }
    $group | Add-Member -NotePropertyName Data -NotePropertyValue $Data -Force
    return $group
}

function New-UniFiRoleObject {
    <#
    .SYNOPSIS
        Build the PwrUnifi.Role for one role record - either embedded in a
        user (full role) or from /proxy/users/api/v2/roles. Internal.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][psobject]$Data)

    $role = [pscustomobject]@{
        PSTypeName = 'PwrUnifi.Role'
        Id         = $Data.unique_id
        Name       = $Data.name
        Key        = $Data.system_key
        Level      = $Data.level
        System     = [bool]$Data.system_role
        UserCount  = if ($null -ne $Data.users_count) { [int]$Data.users_count } else { 0 }
    }
    $role | Add-Member -NotePropertyName Data  -NotePropertyValue $Data -Force
    $role | Add-Member -NotePropertyName Cache -NotePropertyValue @{} -Force

    # The users API leaves role.users empty (even with ?with=users), so
    # membership is matched client-side: fetch the user list once and keep
    # those whose embedded roles carry this role's unique_id.
    $role | Add-Member -MemberType ScriptProperty -Name Members -Value {
        if (-not $this.Cache.ContainsKey('Members')) {
            $members = @(foreach ($raw in Get-UniFiUserPayload) {
                $isMember = $false
                foreach ($embedded in @($raw.roles)) {
                    if ($null -ne $embedded -and $embedded.unique_id -eq $this.Id) { $isMember = $true; break }
                }
                if ($isMember) { New-UniFiUserObject -Data $raw }
            })
            $this.Cache['Members'] = $members
        }
        $this.Cache['Members']
    }
    $role | Add-Member -MemberType ScriptProperty -Name Permissions -Value {
        if (-not $this.Cache.ContainsKey('Permissions')) {
            $this.Cache['Permissions'] = ConvertTo-UniFiPermissionMap $this.Data.permissions
        }
        $this.Cache['Permissions']
    }
    $role | Add-Member -MemberType ScriptProperty -Name Resources -Value {
        if (-not $this.Cache.ContainsKey('Resources')) {
            $this.Cache['Resources'] = @(foreach ($item in @($this.Data.resources)) { if ($null -ne $item) { $item } })
        }
        $this.Cache['Resources']
    }

    return $role
}

function New-UniFiUserObject {
    <#
    .SYNOPSIS
        Build the PwrUnifi.User for one raw /proxy/users/api/v2/users record.
        Internal; Get-UniFiUser returns these.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][psobject]$Data)

    $roleNames = @(foreach ($roleData in @($Data.roles)) {
        if ($null -ne $roleData) { [string]$roleData.name }
    }) -join ', '

    $user = [pscustomobject]@{
        PSTypeName = 'PwrUnifi.User'
        Id         = $Data.unique_id
        Name       = $Data.full_name
        Username   = $Data.username
        Email      = if ($Data.email) { [string]$Data.email } elseif ($Data.user_email) { [string]$Data.user_email } else { $null }
        Status     = if ($Data.user_status) { $Data.user_status } else { $Data.status }
        Local      = [bool]$Data.only_local_account -or [bool]$Data.local_account_exist
        Sso        = [bool]$Data.sso_account
        RoleNames  = $roleNames
        LastLogin  = if ($Data.login_time) { [DateTimeOffset]::FromUnixTimeSeconds([long]$Data.login_time).LocalDateTime } else { $null }
    }
    $user | Add-Member -NotePropertyName Data  -NotePropertyValue $Data -Force
    $user | Add-Member -NotePropertyName Cache -NotePropertyValue @{} -Force

    # Free: the list response already embeds the full role records.
    $user | Add-Member -MemberType ScriptProperty -Name Roles -Value {
        if (-not $this.Cache.ContainsKey('Roles')) {
            $roles = @(foreach ($roleData in @($this.Data.roles)) {
                if ($null -ne $roleData) { New-UniFiRoleObject -Data $roleData }
            })
            $this.Cache['Roles'] = $roles
        }
        $this.Cache['Roles']
    }
    $user | Add-Member -MemberType ScriptProperty -Name Groups -Value {
        if (-not $this.Cache.ContainsKey('Groups')) {
            $groups = @(foreach ($groupData in @($this.Data.groups)) {
                if ($null -ne $groupData) { New-UniFiGroupObject -Data $groupData }
            })
            $this.Cache['Groups'] = $groups
        }
        $this.Cache['Groups']
    }
    $user | Add-Member -MemberType ScriptProperty -Name Permissions -Value {
        if (-not $this.Cache.ContainsKey('Permissions')) {
            $this.Cache['Permissions'] = ConvertTo-UniFiPermissionMap $this.Data.permissions
        }
        $this.Cache['Permissions']
    }
    $user | Add-Member -MemberType ScriptProperty -Name Scopes -Value {
        if (-not $this.Cache.ContainsKey('Scopes')) {
            $this.Cache['Scopes'] = @(foreach ($scope in @($this.Data.scopes)) { if ($null -ne $scope) { [string]$scope } })
        }
        $this.Cache['Scopes']
    }

    return $user
}
