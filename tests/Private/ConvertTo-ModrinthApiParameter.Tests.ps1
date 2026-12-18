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

    # Converts its real $PSBoundParameters like a public function does
    function Invoke-TestBoundParameter {
        [CmdletBinding()]
        param (
            [string]$Title,
            [AllowEmptyCollection()]
            [string[]]$Categories,
            [bool]$Featured,
            [int]$Count,
            [switch]$IncludeChangelog,
            [string]$Id
        )
        ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Title', 'Categories', 'Featured', 'Count', 'IncludeChangelog'
    }
}

AfterAll { Remove-TestModule -ModuleName $ModuleName }

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ ConvertTo-ModrinthApiParameter ]" {

    It 'Converts the <Name> parameter name to <ApiName>' -ForEach @(
        @{ Name = 'Title';                  ApiName = 'title' }
        @{ Name = 'GameVersions';           ApiName = 'game_versions' }
        @{ Name = 'ProjectId';              ApiName = 'project_id' }
        @{ Name = 'IssuesUrl';              ApiName = 'issues_url' }
        @{ Name = 'AddAdditionalCategories'; ApiName = 'add_additional_categories' }
        @{ Name = 'ModerationMessageBody';  ApiName = 'moderation_message_body' }
    ) {
        $Result = ConvertTo-ModrinthApiParameter -BoundParameter @{ $Name = 'value' } -Include $Name
        @($Result.Keys) | Should -Be @($ApiName)
        $Result[$ApiName] | Should -BeExactly 'value'
    }

    It 'Uses the API name of -NameMap' {
        $Result = ConvertTo-ModrinthApiParameter -BoundParameter @{ NeoForge = 'only' } -Include 'NeoForge' -NameMap @{ NeoForge = 'neoforge' }
        @($Result.Keys) | Should -Be @('neoforge')
        $Result['neoforge'] | Should -BeExactly 'only'
    }

    It 'Only converts the included parameters that were bound' {
        $Result = ConvertTo-ModrinthApiParameter -BoundParameter @{ Title = 'a'; Id = 'b'; Body = 'c' } -Include 'Title', 'Body', 'Slug'
        @($Result.Keys | Sort-Object) -join ',' | Should -Be 'body,title'
    }

    It 'Returns an empty hashtable when nothing is included' {
        $Result = ConvertTo-ModrinthApiParameter -BoundParameter @{ Title = 'a' } -Include @()
        $Result | Should -BeOfType [hashtable]
        $Result.Count | Should -Be 0
    }

    It 'Does not add the parameters that were not bound' {
        $Result = Invoke-TestBoundParameter -Title 'a' -Id 'path-parameter'
        @($Result.Keys) | Should -Be @('title')
    }

    It 'Preserves an explicit $false, 0, & empty array' {
        $Result = Invoke-TestBoundParameter -Featured $false -Count 0 -Categories @()
        @($Result.Keys | Sort-Object) -join ',' | Should -Be 'categories,count,featured'
        $Result['featured'] | Should -BeOfType [bool]
        $Result['featured'] | Should -BeFalse
        $Result['count'] | Should -BeExactly 0
        ($Result['categories'] -is [System.Array]) | Should -BeTrue
        $Result['categories'].Count | Should -Be 0
    }

    It 'Converts a switch to a boolean' {
        $Result = Invoke-TestBoundParameter -IncludeChangelog
        $Result['include_changelog'] | Should -BeOfType [bool]
        $Result['include_changelog'] | Should -BeTrue
    }

    It 'Converts an explicit -Switch:$false to $false' {
        $Result = Invoke-TestBoundParameter -IncludeChangelog:$false
        $Result.ContainsKey('include_changelog') | Should -BeTrue
        $Result['include_changelog'] | Should -BeFalse
    }

    It 'Adds the converted parameters to -InputObject & replaces the same names' {
        $InputObject = @{ title = 'old'; extra_property = 42 }
        $Result = ConvertTo-ModrinthApiParameter -BoundParameter @{ Title = 'new'; Slug = 'my_project' } -Include 'Title', 'Slug' -InputObject $InputObject
        @($Result.Keys | Sort-Object) -join ',' | Should -Be 'extra_property,slug,title'
        $Result['title'] | Should -BeExactly 'new'
        $Result['extra_property'] | Should -Be 42
        $Result['slug'] | Should -BeExactly 'my_project'
    }

    It 'Does not change -InputObject' {
        $InputObject = @{ title = 'old' }
        $null = ConvertTo-ModrinthApiParameter -BoundParameter @{ Title = 'new'; Slug = 'x' } -Include 'Title', 'Slug' -InputObject $InputObject
        $InputObject.Count | Should -Be 1
        $InputObject['title'] | Should -BeExactly 'old'
    }

}
