<#
.SYNOPSIS
    Optional live integration tests against the Modrinth API

.DESCRIPTION
    Makes read-only GET requests against the Modrinth API to verify the module with the real API

    The tests are tagged 'Live', are excluded by build\Invoke-PesterTests.ps1 by default, & only run
    when the MODRINTH_LIVE_TESTS environment variable is 1. They never create, change, or delete data

    The authenticated tests also need a token in the MODRINTH_API_KEY environment variable, use a
    token with only the USER_READ scope. The token is never written to the output

        $env:MODRINTH_LIVE_TESTS = 1
        ./build/Invoke-PesterTests.ps1 -IncludeTag Live -ExcludeTag @()

    Set MODRINTH_BASE_URI to https://staging-api.modrinth.com/v2 to test against the staging API

.PARAMETER ModuleName
    The name of the local module

.PARAMETER Version
    The version of the local module, by default the version of the source manifest

.PARAMETER BuildTarget
    Which version of the module to run tests against

.EXAMPLE
    $env:MODRINTH_LIVE_TESTS = 1; Invoke-Pester -Path .\tests\Live\Live.Tests.ps1 -TagFilter Live

.LINK
    https://celerium.org
#>

#Requires -Version 5.1

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$ModuleName = 'Celerium.Modrinth',

    [Parameter(Mandatory = $false)]
    [string]$Version,

    [Parameter(Mandatory = $false)]
    [ValidateSet('built', 'notBuilt')]
    [string]$BuildTarget = 'notBuilt'
)

BeforeDiscovery {
    $PesterTestName = Split-Path -Path $PSCommandPath -Leaf
    $SkipLive       = $env:MODRINTH_LIVE_TESTS -ne '1'
    $SkipAuth       = $SkipLive -or -not $env:MODRINTH_API_KEY
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    if (-not $Version) { $Version = Get-TestModuleVersion -ModuleName $ModuleName }
    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget -KeepEnvironment

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] against the live API with [ $PesterTestName ]" -Tag 'Live' -Skip:$SkipLive {

    Context 'Read requests without a token' {

        It 'Searches with facets & pages through the results' {
            $Hits = @(Get-ModrinthSearch -Facets 'project_type:mod' -Limit 5 -AllResults | Select-Object -First 12)
            $Hits.Count | Should -Be 12
            @($Hits | Select-Object -ExpandProperty project_id -Unique).Count | Should -Be 12
        }

        It 'Gets a project by slug & multiple projects by ID' {
            (Get-ModrinthProject -Id 'sodium').id | Should -Be 'AANobbMI'
            @(Get-ModrinthProject -Ids 'AANobbMI', 'gvQqBUqZ').Count | Should -Be 2
        }

        It 'Gets the versions of a project' {
            $Versions = @(Get-ModrinthVersion -ProjectId 'sodium' -Loaders 'fabric' -IncludeChangelog $false)
            $Versions.Count | Should -BeGreaterThan 0
            $Versions[0].loaders | Should -Contain 'fabric'
        }

        It 'Gets the tags' {
            @(Get-ModrinthTagCategory).Count | Should -BeGreaterThan 0
            @(Get-ModrinthTagLoader).Count | Should -BeGreaterThan 0
            (Get-ModrinthTagLicense -Id 'MIT').title | Should -Not -BeNullOrEmpty
        }

        It 'Gets the statistics & the Forge update file' {
            (Get-ModrinthStatistic).projects | Should -BeGreaterThan 0
            (Get-ModrinthForgeUpdate -Id 'sodium' -NeoForge include).homepage | Should -Not -BeNullOrEmpty
        }

        It 'Returns a not found error for a project that does not exist' {
            { Get-ModrinthProject -Id 'celerium-modrinth-project-that-does-not-exist' } | Should -Throw -ErrorId 'ModrinthApi.404*'
        }

    }

    Context 'Read requests with a token' -Skip:$SkipAuth {

        It 'Validates the token' {
            $Result = Test-ModrinthAPIKey
            $Result.Valid | Should -BeTrue
            ($Result | Out-String) | Should -Not -Match ([regex]::Escape($env:MODRINTH_API_KEY))
        }

        It 'Gets the authenticated user' {
            (Get-ModrinthUser).id | Should -Not -BeNullOrEmpty
        }

    }

}
