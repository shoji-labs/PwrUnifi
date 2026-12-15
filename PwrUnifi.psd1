@{
    RootModule             = 'PwrUnifi.psm1'

    ModuleVersion          = '0.1.0' # x-release-please-version

    GUID                   = '91c8e068-8b5a-46c1-b853-45b3b7f1313f'

    Author                 = 'Shoji Labs'
    Description            = 'UniFi Network and Protect from PowerShell: consoles, cloud and connector access, sites, networks, users, cameras, clips and snapshots.'
    CompanyName            = 'Shoji Labs'
    Copyright              = 'Copyright (C) 2026 Shoji Labs'

    PowerShellVersion      = '7.0'
    CompatiblePSEditions   = @('Core')
    RequiredModules        = @('PwrOnePass')

    FormatsToProcess       = @('PwrUnifi.format.ps1xml')

    FunctionsToExport      = @(
        'Connect-UniFiCloud',
        'Connect-UniFiConnector',
        'Connect-UniFiConsole',
        'Get-UniFiConnection',
        'Disconnect-UniFi',
        'Get-UniFiSite',
        'Get-UniFiNetwork',
        'Get-UniFiRoute',
        'Get-UniFiUser',
        'Get-UniFiUserRole',
        'Get-UniFiCamera',
        'Get-UniFiEvent',
        'Save-UniFiSnapshot',
        'Export-UniFiClip'
    )
    CmdletsToExport        = @()
    VariablesToExport      = @()
    AliasesToExport        = @()

    PrivateData            = @{
        PSData = @{
            Tags         = @('UniFi', 'Ubiquiti', 'Protect', 'Network')
            LicenseUri   = 'https://opensource.org/licenses/MIT'
            ProjectUri   = 'https://github.com/shoji-labs/PwrUnifi'
            ReleaseNotes = ''
        }
    }
}
