<#
.SYNOPSIS
    Pester tests for the comment based help of every function in the module

.DESCRIPTION
    Tests that every function has complete comment based help with the sections in the required order:
    .SYNOPSIS, .DESCRIPTION, .PARAMETER (every parameter), .EXAMPLE, .NOTES (endpoint), & .LINK

    The link tests make web requests & are tagged with 'Online' so they are excluded unless the
    GitHub pages site has been published

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import, by default the version of the source manifest

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\tests\HelpComment.Tests.ps1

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

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    $PesterTestName = Split-Path -Path $PSCommandPath -Leaf
    $SourcePath     = Join-Path -Path (Get-TestRootPath) -ChildPath $ModuleName

    # The help is read from the source files so that the section order & placement can be tested
    $FunctionCases = foreach ($File in Get-ChildItem -Path (Join-Path -Path $SourcePath -ChildPath 'Private'), (Join-Path -Path $SourcePath -ChildPath 'Public') -Filter '*.ps1' -Recurse) {
        $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
        foreach ($Function in $Ast.FindAll({ param ($Node) $Node -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)) {
            @{
                FunctionName    = $Function.Name
                Category        = if ($File.FullName -match '[\\/]Private[\\/]') { 'Internal' } else { $File.Directory.Name }
                IsPublic        = $File.FullName -notmatch '[\\/]Private[\\/]'
                FunctionText    = $Function.Extent.Text
                Parameters      = @($Function.Body.ParamBlock.Parameters | ForEach-Object { $_.Name.VariablePath.UserPath })
            }
        }
    }

}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    if (-not $Version) { $Version = Get-TestModuleVersion -ModuleName $ModuleName }
    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    $Aliases = @((Get-Module -Name $ModuleName).ExportedAliases.Keys) + @(Get-Alias | Where-Object { -not $_.ModuleName } | ForEach-Object { $_.Name })

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" {

    Context '[ <FunctionName> ] comment based help' -ForEach $FunctionCases {

        BeforeAll {
            $Help = Get-Help -Name $FunctionName -Full
        }

        It 'The help is placed directly below the function declaration' {
            $FunctionText | Should -Match '^function\s+[\w-]+\s*\{\s*<#'
        }

        It 'The sections are in the required order' {
            $HelpText   = $FunctionText.Substring($FunctionText.IndexOf('<#'), $FunctionText.IndexOf('#>') - $FunctionText.IndexOf('<#'))
            $Sections   = @([regex]::Matches($HelpText, '(?m)^\s*\.(SYNOPSIS|DESCRIPTION|PARAMETER|EXAMPLE|NOTES|LINK)\b') | ForEach-Object { $_.Groups[1].Value })
            $Order      = @{ SYNOPSIS = 1; DESCRIPTION = 2; PARAMETER = 3; EXAMPLE = 4; NOTES = 5; LINK = 6 }
            $Ranks      = @($Sections | ForEach-Object { $Order[$_] })

            $Sections | Should -Contain 'SYNOPSIS'
            $Sections | Should -Contain 'DESCRIPTION'
            $Sections | Should -Contain 'EXAMPLE'
            $Sections | Should -Contain 'NOTES'
            $Sections | Should -Contain 'LINK'
            ($Ranks -join ',') | Should -Be ((@($Ranks | Sort-Object)) -join ',')
        }

        It 'Every parameter is documented in the parameter order' {
            $Documented = @([regex]::Matches($FunctionText, '(?m)^\s*\.PARAMETER\s+(\w+)') | ForEach-Object { $_.Groups[1].Value })
            ($Documented -join ',') | Should -Be ($Parameters -join ',')
        }

        It 'Has a synopsis & a description' {
            $Help.Synopsis | Should -Not -BeNullOrEmpty
            ($Help.Description.Text -join '').Trim() | Should -Not -BeNullOrEmpty
        }

        It 'Every parameter has a description' {
            foreach ($Parameter in @($Help.parameters.parameter | Where-Object { $_.Name -and $_.Name -notin 'WhatIf', 'Confirm' })) {
                ($Parameter.description.Text -join '').Trim() | Should -Not -BeNullOrEmpty -Because "[ -$($Parameter.Name) ] needs a description"
            }
        }

        It 'Has at least one example with code & a description' {
            @($Help.Examples.Example).Count | Should -BeGreaterOrEqual 1
            foreach ($Example in @($Help.Examples.Example)) {
                $Example.code | Should -Not -BeNullOrEmpty
                ($Example.remarks.Text -join '').Trim() | Should -Not -BeNullOrEmpty
            }
        }

        It 'The examples use full cmdlet names, never aliases' {
            foreach ($Example in @($Help.Examples.Example)) {
                $Tokens = $null
                $null = [System.Management.Automation.Language.Parser]::ParseInput([string]$Example.code, [ref]$Tokens, [ref]$null)
                $Commands = @($Tokens | Where-Object { $_.TokenFlags -band [System.Management.Automation.Language.TokenFlags]::CommandName } | ForEach-Object { $_.Text })
                foreach ($Command in $Commands) { $Command | Should -Not -BeIn $Aliases -Because "[ $FunctionName ] examples should not use the [ $Command ] alias" }
            }
        }

        It 'The notes document the endpoint' {
            $Notes = ($Help.alertSet.alert.Text -join "`n")
            $Notes | Should -Match '(?m)^\s*Endpoint\s*:\s*\S+'
            if ($IsPublic) { $Notes | Should -Match '(?m)^\s*Endpoint\s*:\s*(GET|POST|PUT|PATCH|DELETE)\s+(/|https://)' }
        }

        It 'The link is the documentation page of the function' {
            @($Help.relatedLinks.navigationLink.uri | Where-Object { $_ }) | Should -Contain "https://celerium.github.io/Celerium.Modrinth/site/$Category/$FunctionName.html"
        }

        It 'The link returns 200' -Tag 'Online' {
            foreach ($Uri in @($Help.relatedLinks.navigationLink.uri | Where-Object { $_ })) {
                $Status = try { (Invoke-WebRequest -Uri $Uri -UseBasicParsing -ErrorAction Stop).StatusCode } catch { [int]$_.Exception.Response.StatusCode }
                $Status | Should -Be 200 -Because "[ $Uri ] should be reachable"
            }
        }

    }

}
