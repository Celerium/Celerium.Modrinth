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
}

BeforeAll {
    $TestsPath = $PSScriptRoot; while ($TestsPath -and -not (Test-Path (Join-Path $TestsPath 'TestHelper.ps1'))) { $TestsPath = Split-Path $TestsPath -Parent }
    . (Join-Path $TestsPath 'TestHelper.ps1')
    if (-not $Version) { $Version = Get-TestModuleVersion }
    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
}

AfterAll { Remove-TestModule -ModuleName $ModuleName }

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ BaseUri ]" {

    BeforeEach {
        Remove-ModrinthBaseURI -Confirm:$false -WarningAction SilentlyContinue
    }

    AfterAll {
        Add-ModrinthBaseURI
    }

    Context 'Add-ModrinthBaseURI' {

        It 'Uses the production API by default' {
            Add-ModrinthBaseURI
            Get-ModrinthBaseURI | Should -BeExactly 'https://api.modrinth.com/v2'
        }

        It 'Uses the <Environment> API with -Environment <Environment>' -ForEach @(
            @{ Environment = 'Production'; Expected = 'https://api.modrinth.com/v2' }
            @{ Environment = 'Staging';    Expected = 'https://staging-api.modrinth.com/v2' }
        ) {
            Add-ModrinthBaseURI -Environment $Environment
            Get-ModrinthBaseURI | Should -BeExactly $Expected
        }

        It 'Normalizes <BaseUri> to <Expected>' -ForEach @(
            @{ BaseUri = 'https://staging-api.modrinth.com/v2/';            Expected = 'https://staging-api.modrinth.com/v2' }
            @{ BaseUri = 'https://staging-api.modrinth.com/v2?debug=true';  Expected = 'https://staging-api.modrinth.com/v2' }
            @{ BaseUri = 'https://staging-api.modrinth.com/v2/?a=1#top';    Expected = 'https://staging-api.modrinth.com/v2' }
            @{ BaseUri = '  https://api.modrinth.com/v2  ';                 Expected = 'https://api.modrinth.com/v2' }
        ) {
            Add-ModrinthBaseURI -BaseUri $BaseUri
            Get-ModrinthBaseURI | Should -BeExactly $Expected
        }

        It 'Rejects the base URI <BaseUri>' -ForEach @(
            @{ BaseUri = 'http://api.modrinth.com/v2' }
            @{ BaseUri = 'ftp://api.modrinth.com/v2' }
            @{ BaseUri = 'api.modrinth.com/v2' }
            @{ BaseUri = 'not a uri' }
        ) {
            { Add-ModrinthBaseURI -BaseUri $BaseUri } | Should -Throw '*must be an absolute https url*'
            Get-ModrinthBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It 'Accepts the base URI from the pipeline' {
            'https://staging-api.modrinth.com/v2/' | Add-ModrinthBaseURI
            Get-ModrinthBaseURI | Should -BeExactly 'https://staging-api.modrinth.com/v2'
        }

        It 'Stores the base URI in a read only variable' {
            Add-ModrinthBaseURI
            (Get-Variable -Name 'ModrinthModuleBaseURI' -Scope Global).Options.HasFlag([System.Management.Automation.ScopedItemOptions]::ReadOnly) | Should -BeTrue
        }

    }

    Context 'Get-ModrinthBaseURI & Remove-ModrinthBaseURI' {

        It 'Warns & returns nothing when no base URI is set' {
            $Result = Get-ModrinthBaseURI -WarningVariable BaseUriWarning -WarningAction SilentlyContinue
            $Result | Should -BeNullOrEmpty
            $BaseUriWarning | Should -Not -BeNullOrEmpty
        }

        It 'Removes the base URI' {
            Add-ModrinthBaseURI
            Remove-ModrinthBaseURI -Confirm:$false
            Get-Variable -Name 'ModrinthModuleBaseURI' -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It 'Keeps the base URI with -WhatIf' {
            Add-ModrinthBaseURI -Environment Staging
            Remove-ModrinthBaseURI -WhatIf
            Get-ModrinthBaseURI | Should -BeExactly 'https://staging-api.modrinth.com/v2'
        }

        It 'Warns when no base URI is set' {
            Remove-ModrinthBaseURI -Confirm:$false -WarningVariable RemoveWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

    }

}
