<#
.SYNOPSIS
    Pester tests for the Celerium.Modrinth module manifest, exports, & aliases

.DESCRIPTION
    Tests the manifest data, that every function in the source files is exported, that every exported
    function has its Labrinth alias, & that the module imports on the current PowerShell version

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import, by default the version of the source manifest

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\tests\Celerium.Modrinth.Tests.ps1

    Runs the tests against the source module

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
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    if (-not $Version) { $Version = Get-TestModuleVersion -ModuleName $ModuleName }

    $RootPath   = Get-TestRootPath
    $ModulePath = Get-TestModulePath -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    $SourcePath = Join-Path -Path $RootPath -ChildPath $ModuleName
    $ModulePsd1 = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    $Module     = Get-Module -Name $ModuleName
    $Manifest   = Import-PowerShellDataFile -Path $ModulePsd1

    # Every function & [Alias()] in the source files is expected to be exported
    $SourceFiles        = @(Get-ChildItem -Path (Join-Path -Path $SourcePath -ChildPath 'Private'), (Join-Path -Path $SourcePath -ChildPath 'Public') -Filter '*.ps1' -Recurse)
    $SourceFunctions    = [System.Collections.Generic.List[string]]::new()
    $SourceAliases      = [System.Collections.Generic.List[string]]::new()
    foreach ($File in $SourceFiles) {
        $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
        foreach ($Function in $Ast.FindAll({ param ($Node) $Node -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)) {
            $SourceFunctions.Add($Function.Name)
            foreach ($Attribute in @($Function.Body.ParamBlock.Attributes | Where-Object { $_.TypeName.Name -eq 'Alias' })) {
                foreach ($Argument in $Attribute.PositionalArguments) { $SourceAliases.Add($Argument.SafeGetValue()) }
            }
        }
    }

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" {

    Context "[ $ModuleName.psd1 ] manifest data" {

        It 'RootModule is the psm1 file' {
            $Module.RootModule | Should -Be "$ModuleName.psm1"
        }

        It 'ModuleVersion matches the requested version' {
            $Module.Version | Should -Be ([version]$Version)
        }

        It 'GUID is the Celerium.Modrinth GUID' {
            $Module.Guid | Should -Be 'c12c936f-8145-44d0-9ab8-dc1d9893543b'
        }

        It 'Author, CompanyName, & Copyright have valid data' {
            $Module.Author      | Should -Be 'David Schulte'
            $Module.CompanyName | Should -Be 'Celerium'
            $Module.Copyright   | Should -Be 'https://github.com/Celerium/Celerium.Modrinth/blob/main/LICENSE'
        }

        It 'Description describes the Modrinth API' {
            $Module.Description | Should -Match 'Modrinth'
        }

        It 'PowerShellVersion is 5.1' {
            $Module.PowerShellVersion | Should -Be ([version]'5.1')
        }

        It 'Supports the Desktop & Core editions' {
            $Module.PrivateData.PSData.Tags | Should -Contain 'PSEdition_Desktop'
            $Module.PrivateData.PSData.Tags | Should -Contain 'PSEdition_Core'
        }

        It 'Tags, LicenseUri, ProjectUri, IconUri, & ReleaseNotes have valid data' {
            $Module.PrivateData.PSData.Tags | Should -Contain 'Modrinth'
            $Module.PrivateData.PSData.Tags | Should -Contain 'Labrinth'
            $Module.LicenseUri      | Should -Be 'https://github.com/Celerium/Celerium.Modrinth/blob/main/LICENSE'
            $Module.ProjectUri      | Should -Be 'https://github.com/Celerium/Celerium.Modrinth'
            $Module.IconUri         | Should -Be 'https://raw.githubusercontent.com/Celerium/Celerium.Modrinth/refs/heads/main/.github/images/PoSHGallery_Celerium.Modrinth.png'
            $Module.ReleaseNotes    | Should -Be 'https://github.com/Celerium/Celerium.Modrinth/blob/main/CHANGELOG.md'
        }

        It 'NestedModules lists every source file (source) or nothing (built)' {
            switch ($BuildTarget) {
                'built'     { @($Manifest.NestedModules | Where-Object { $_ }).Count | Should -Be 0 }
                'notBuilt'  { @($Manifest.NestedModules).Count | Should -Be $SourceFiles.Count }
            }
        }

        It 'Does not use wildcards in the export lists' {
            $Manifest.FunctionsToExport | Should -Not -Contain '*'
            $Manifest.AliasesToExport   | Should -Not -Contain '*'
            @($Manifest.CmdletsToExport).Count   | Should -Be 0
            @($Manifest.VariablesToExport).Count | Should -Be 0
        }

        It 'Passes Test-ModuleManifest' {
            { Test-ModuleManifest -Path $ModulePsd1 -ErrorAction Stop } | Should -Not -Throw
        }

    }

    Context "[ $ModuleName ] exports" {

        It 'Exports every private & public function' {
            $Module.ExportedFunctions.Count | Should -Be $SourceFunctions.Count
            foreach ($Function in $SourceFunctions) { $Module.ExportedFunctions.Keys | Should -Contain $Function }
        }

        It 'Exports every alias that is defined in the source files' {
            $Module.ExportedAliases.Count | Should -Be (@($SourceAliases | Sort-Object -Unique)).Count
            foreach ($Alias in $SourceAliases) { $Module.ExportedAliases.Keys | Should -Contain $Alias }
        }

        It 'Every exported function has a Labrinth alias that resolves to it' {
            foreach ($Function in $Module.ExportedFunctions.Keys) {
                $AliasName = $Function -replace '-Modrinth', '-Labrinth'
                $Module.ExportedAliases.Keys | Should -Contain $AliasName -Because "[ $Function ] needs the [ $AliasName ] alias"
                (Get-Alias -Name $AliasName).ResolvedCommandName | Should -Be $Function
            }
        }

        It 'Every alias resolves to an exported function' {
            foreach ($Alias in $Module.ExportedAliases.Values) {
                $Module.ExportedFunctions.Keys | Should -Contain $Alias.ResolvedCommandName
            }
        }

        It 'Keeps the Set-ModrinthAPIKey & Set-ModrinthBaseURI compatibility aliases' {
            (Get-Alias -Name 'Set-ModrinthAPIKey').ResolvedCommandName  | Should -Be 'Add-ModrinthAPIKey'
            (Get-Alias -Name 'Set-ModrinthBaseURI').ResolvedCommandName | Should -Be 'Add-ModrinthBaseURI'
        }

        It 'Public functions follow the HTTP method naming rules' {
            $Public = @(Get-ChildItem -Path (Join-Path -Path $SourcePath -ChildPath 'Public') -Filter '*.ps1' -Recurse | ForEach-Object { $_.BaseName })
            foreach ($Name in $Public) { $Name | Should -Match '^(Get|New|Set|Remove)-Modrinth[A-Z][A-Za-z]+$' }
        }

        It 'Every parameter name is PascalCase' {
            foreach ($Command in Get-Command -Module $ModuleName -CommandType Function) {
                foreach ($Parameter in $Command.Parameters.Keys) {
                    if ($Parameter -in [System.Management.Automation.PSCmdlet]::CommonParameters + [System.Management.Automation.PSCmdlet]::OptionalCommonParameters) { continue }
                    $Parameter | Should -MatchExactly '^[A-Z][A-Za-z0-9]*$' -Because "[ $($Command.Name) -$Parameter ] should be PascalCase"
                }
            }
        }

    }

    Context "[ $ModuleName ] import" {

        It 'Imports without errors' {
            { Import-Module -Name $ModulePsd1 -Force -ErrorAction Stop } | Should -Not -Throw
        }

        It 'Sets the default base URI & a User-Agent with the module version' {
            Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
            Get-ModrinthBaseURI | Should -Be 'https://api.modrinth.com/v2'
            $global:ModrinthModuleUserAgent | Should -BeLike "Celerium.Modrinth/$Version (+https://github.com/Celerium/Celerium.Modrinth) *"
        }

    }

}
