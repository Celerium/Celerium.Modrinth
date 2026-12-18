#Requires -Version 5.1
[CmdletBinding()]
param (
    [string]$ModuleName = 'Celerium.Modrinth',
    [string]$Version,
    [ValidateSet('built','notBuilt')][string]$BuildTarget = 'notBuilt'
)

BeforeDiscovery {
    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    $IsWindowsPlatform = Test-IsWindowsPlatform
}

BeforeAll {
    $TestsPath = $PSScriptRoot; while ($TestsPath -and -not (Test-Path (Join-Path $TestsPath 'TestHelper.ps1'))) { $TestsPath = Split-Path $TestsPath -Parent }
    . (Join-Path $TestsPath 'TestHelper.ps1')
    if (-not $Version) { $Version = Get-TestModuleVersion }
    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    $FakeToken      = 'fake-token-for-tests'
    $EnvironmentNames = 'MODRINTH_API_KEY', 'MODRINTH_BASE_URI'
}

AfterAll { Remove-TestModule -ModuleName $ModuleName }

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ ModuleSettings ]" {

    BeforeEach {
        # The environment variables of the test machine are never used & are restored after each test
        $SavedEnvironment = @{}
        foreach ($Name in $EnvironmentNames) {
            $SavedEnvironment[$Name] = [Environment]::GetEnvironmentVariable($Name)
            [Environment]::SetEnvironmentVariable($Name, $null)
        }

        Remove-ModrinthAPIKey -Confirm:$false -WarningAction SilentlyContinue
        Add-ModrinthBaseURI
        Set-Variable -Name 'ModrinthModuleJSONConversionDepth' -Value 100 -Scope Global -Force

        $ConfigPath = Join-Path -Path $TestDrive -ChildPath ([guid]::NewGuid().ToString('N'))
        $ConfigFile = Join-Path -Path $ConfigPath -ChildPath 'config.psd1'
    }

    AfterEach {
        foreach ($Name in $EnvironmentNames) { [Environment]::SetEnvironmentVariable($Name, $SavedEnvironment[$Name]) }
        Remove-ModrinthAPIKey -Confirm:$false -WarningAction SilentlyContinue
        Add-ModrinthBaseURI
        Set-Variable -Name 'ModrinthModuleJSONConversionDepth' -Value 100 -Scope Global -Force
    }

    Context 'Export-ModrinthModuleSettings' {

        It 'Exports the base URI & the JSON conversion depth' {
            Add-ModrinthBaseURI -Environment Staging
            Set-Variable -Name 'ModrinthModuleJSONConversionDepth' -Value 42 -Scope Global -Force

            Export-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath

            Test-Path -Path $ConfigFile -PathType Leaf | Should -BeTrue
            $Config = Import-PowerShellDataFile -Path $ConfigFile
            $Config.ModrinthModuleBaseURI | Should -BeExactly 'https://staging-api.modrinth.com/v2'
            $Config.ModrinthModuleJSONConversionDepth | Should -Be '42'
            $Config.ModrinthModuleApiKey | Should -BeExactly ''
        }

        It 'Uses the -ModrinthConfigFile name' {
            Export-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath -ModrinthConfigFile 'other.psd1'
            Test-Path -Path (Join-Path -Path $ConfigPath -ChildPath 'other.psd1') -PathType Leaf | Should -BeTrue
        }

        It 'Does not create the file with -WhatIf' {
            Export-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath -WhatIf
            Test-Path -Path $ConfigFile | Should -BeFalse
        }

        It 'Throws when the module variables are not set' {
            Remove-ModrinthBaseURI -Confirm:$false
            { Export-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath } | Should -Throw '*ModrinthModuleBaseURI*'
            Test-Path -Path $ConfigFile | Should -BeFalse
        }

        It 'Exports the token encrypted with DPAPI on Windows' -Skip:(-not $IsWindowsPlatform) {
            Add-ModrinthAPIKey -ApiKey $FakeToken

            Export-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath

            $Content = Get-Content -Path $ConfigFile -Raw
            $Content | Should -Not -BeLike "*$FakeToken*"
            $Config = Import-PowerShellDataFile -Path $ConfigFile
            $Config.ModrinthModuleApiKey | Should -Not -BeNullOrEmpty
            $Config.ModrinthModuleApiKey | Should -Not -Be $FakeToken
            $Config.ModrinthModuleApiKey | Should -Match '^[0-9a-f]+$'
        }

        It 'Does not export the token on Linux & macOS' -Skip:$IsWindowsPlatform {
            Add-ModrinthAPIKey -ApiKey $FakeToken

            Export-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath -WarningAction SilentlyContinue

            Get-Content -Path $ConfigFile -Raw | Should -Not -BeLike "*$FakeToken*"
            (Import-PowerShellDataFile -Path $ConfigFile).ModrinthModuleApiKey | Should -BeExactly ''
        }

    }

    Context 'Import-ModrinthModuleSettings' {

        It 'Restores the exported token on Windows' -Skip:(-not $IsWindowsPlatform) {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            Add-ModrinthBaseURI -Environment Staging
            Export-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath
            Remove-ModrinthAPIKey -Confirm:$false
            Add-ModrinthBaseURI

            Import-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath

            Get-ModrinthAPIKey -AsPlainText | Should -BeExactly $FakeToken
            Get-ModrinthBaseURI | Should -BeExactly 'https://staging-api.modrinth.com/v2'
        }

        It 'Imports the base URI & the JSON conversion depth' {
            Add-ModrinthBaseURI -Environment Staging
            Set-Variable -Name 'ModrinthModuleJSONConversionDepth' -Value 42 -Scope Global -Force
            Export-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath
            Remove-ModrinthBaseURI -Confirm:$false

            Import-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath

            Get-ModrinthBaseURI | Should -BeExactly 'https://staging-api.modrinth.com/v2'
            Get-Variable -Name 'ModrinthModuleJSONConversionDepth' -Scope Global -ValueOnly | Should -Be 42
        }

        It 'Uses the default base URI when there is no configuration file' {
            Remove-ModrinthBaseURI -Confirm:$false

            Import-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath

            Get-ModrinthBaseURI | Should -BeExactly 'https://api.modrinth.com/v2'
            Get-ModrinthAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It 'Uses the MODRINTH_API_KEY & MODRINTH_BASE_URI environment variables instead of the configuration file' {
            Set-Content -Path (New-Item -Path $ConfigFile -ItemType File -Force).FullName -Value "@{ ModrinthModuleBaseURI = 'https://config.example.com/v2'; ModrinthModuleApiKey = ''; ModrinthModuleJSONConversionDepth = '100' }"
            [Environment]::SetEnvironmentVariable('MODRINTH_API_KEY', 'fake-environment-token-for-tests')
            [Environment]::SetEnvironmentVariable('MODRINTH_BASE_URI', 'https://staging-api.modrinth.com/v2/')

            Import-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath

            Get-ModrinthAPIKey -AsPlainText | Should -BeExactly 'fake-environment-token-for-tests'
            Get-ModrinthBaseURI | Should -BeExactly 'https://staging-api.modrinth.com/v2'
        }

        It 'Uses the configuration file base URI when MODRINTH_BASE_URI is not set' {
            Set-Content -Path (New-Item -Path $ConfigFile -ItemType File -Force).FullName -Value "@{ ModrinthModuleBaseURI = 'https://config.example.com/v2'; ModrinthModuleApiKey = ''; ModrinthModuleJSONConversionDepth = '100' }"

            Import-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath

            Get-ModrinthBaseURI | Should -BeExactly 'https://config.example.com/v2'
        }

        It 'Warns & keeps the base URI when MODRINTH_BASE_URI is not valid' {
            [Environment]::SetEnvironmentVariable('MODRINTH_BASE_URI', 'http://insecure.example.com/v2')

            Import-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath -WarningVariable ImportWarning -WarningAction SilentlyContinue

            $ImportWarning | Should -Not -BeNullOrEmpty
            Get-ModrinthBaseURI | Should -BeExactly 'https://api.modrinth.com/v2'
        }

        It 'Warns when the configuration file cannot be loaded' {
            Set-Content -Path (New-Item -Path $ConfigFile -ItemType File -Force).FullName -Value 'this is not a psd1 file {'

            Import-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath -WarningVariable ImportWarning -WarningAction SilentlyContinue

            $ImportWarning | Should -Not -BeNullOrEmpty
            Get-ModrinthBaseURI | Should -BeExactly 'https://api.modrinth.com/v2'
        }

        It 'Sets the uniquely identifying User-Agent' {
            Import-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath

            $ModuleVersion  = (Get-Module -Name $ModuleName).Version.ToString()
            $Platform       = if ($PSVersionTable.PSEdition -eq 'Core') { 'PowerShell' } else { 'WindowsPowerShell' }
            $Expected       = "Celerium.Modrinth/$ModuleVersion (+https://github.com/Celerium/Celerium.Modrinth) $Platform/$($PSVersionTable.PSVersion)"
            Get-Variable -Name 'ModrinthModuleUserAgent' -Scope Global -ValueOnly | Should -BeExactly $Expected
        }

        It 'Sets the User-Agent with the module version when the module is imported' {
            Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

            $ModuleVersion = (Get-Module -Name $ModuleName).Version.ToString()
            $ModuleVersion | Should -Not -Be '0.0'
            Get-Variable -Name 'ModrinthModuleUserAgent' -Scope Global -ValueOnly | Should -BeLike "Celerium.Modrinth/$ModuleVersion (+https://github.com/Celerium/Celerium.Modrinth) *"
        }

    }

    Context 'Get-ModrinthModuleSettings' {

        It 'Returns the exported settings' {
            Add-ModrinthBaseURI -Environment Staging
            Export-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath

            $Config = Get-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath

            $Config | Should -BeOfType [hashtable]
            $Config.ModrinthModuleBaseURI | Should -BeExactly 'https://staging-api.modrinth.com/v2'
            @($Config.Keys | Sort-Object) -join ',' | Should -Be 'ModrinthModuleApiKey,ModrinthModuleBaseURI,ModrinthModuleJSONConversionDepth'
        }

        It 'Returns nothing when there is no configuration file' {
            Get-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath | Should -BeNullOrEmpty
        }

    }

    Context 'Remove-ModrinthModuleSettings' {

        It 'Removes the configuration folder' {
            Export-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath

            Remove-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath -Confirm:$false

            Test-Path -Path $ConfigPath | Should -BeFalse
        }

        It 'Keeps the module variables without -AndVariables' {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            Export-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath -WarningAction SilentlyContinue

            Remove-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath -Confirm:$false

            Get-ModrinthAPIKey -AsPlainText | Should -BeExactly $FakeToken
            Get-ModrinthBaseURI | Should -BeExactly 'https://api.modrinth.com/v2'
        }

        It 'Removes the token & base URI with -AndVariables' {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            Export-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath -WarningAction SilentlyContinue

            Remove-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath -AndVariables -Confirm:$false

            Test-Path -Path $ConfigPath | Should -BeFalse
            Get-ModrinthAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            Get-ModrinthBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It 'Keeps the configuration folder with -WhatIf' {
            Export-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath

            Remove-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath -WhatIf

            Test-Path -Path $ConfigFile -PathType Leaf | Should -BeTrue
        }

        It 'Warns when there is no configuration folder' {
            Remove-ModrinthModuleSettings -ModrinthConfigPath $ConfigPath -Confirm:$false -WarningVariable RemoveWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

    }

}
