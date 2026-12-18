<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Update-ModuleManifestExports.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-12-18
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Synchronizes the source module manifest with the functions & aliases in the source files

.DESCRIPTION
    The Update-ModuleManifestExports.ps1 script parses every .ps1 file in the Private & Public
    folders of the module & updates the following entries of the source module manifest:

        - NestedModules     - Every Private & Public file, private files first. The settings
                              initialization file is loaded last so that every function exists
        - FunctionsToExport - Every function that is defined in the source files
        - AliasesToExport   - Every alias that is defined with an [Alias()] attribute

    The rest of the manifest, including its comments, is not changed

    Use -Test to only check whether the manifest is up to date, the script then throws an
    error when the manifest is out of date (used by the CI workflow)

.PARAMETER ModuleName
    The name of the module

    Default value: Celerium.Modrinth

.PARAMETER Test
    Checks whether the manifest is up to date without changing it

.EXAMPLE
    .\Update-ModuleManifestExports.ps1

    Updates the NestedModules, FunctionsToExport, & AliasesToExport entries of the source manifest

.EXAMPLE
    .\Update-ModuleManifestExports.ps1 -Test

    Throws an error when the manifest is out of date

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1

[CmdletBinding(SupportsShouldProcess = $true)]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.Modrinth',

    [Parameter(Mandatory = $false)]
    [switch]$Test
)

$RootPath       = Split-Path -Path $PSScriptRoot -Parent
$ModulePath     = Join-Path -Path $RootPath -ChildPath $ModuleName
$ManifestPath   = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

$InitializeName = 'Initialize-ModrinthModuleSettings.ps1'

$SourceFiles = foreach ($Folder in 'Private', 'Public') {
    Get-ChildItem -Path (Join-Path -Path $ModulePath -ChildPath $Folder) -Filter '*.ps1' -File -Recurse |
        Sort-Object -Property @{ Expression = { $_.FullName.Substring($ModulePath.Length).Replace('\', '/').ToLowerInvariant() } }
}
$SourceFiles = @($SourceFiles | Where-Object { $_.Name -ne $InitializeName }) + @($SourceFiles | Where-Object { $_.Name -eq $InitializeName })

$NestedModules  = [System.Collections.Generic.List[string]]::new()
$Functions      = [System.Collections.Generic.List[string]]::new()
$Aliases        = [System.Collections.Generic.List[string]]::new()

foreach ($File in $SourceFiles) {

    $NestedModules.Add($File.FullName.Substring($ModulePath.Length + 1).Replace('\', '/'))

    $Tokens = $null
    $Errors = $null
    $Ast    = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$Tokens, [ref]$Errors)
    if ($Errors) { throw "[ $($File.FullName) ] has parse errors: $($Errors[0].Message)" }

    foreach ($Function in $Ast.FindAll({ param ($Node) $Node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $Node.Parent -is [System.Management.Automation.Language.NamedBlockAst] }, $false)) {

        $Functions.Add($Function.Name)

        foreach ($Attribute in @($Function.Body.ParamBlock.Attributes | Where-Object { $_.TypeName.Name -eq 'Alias' })) {
            foreach ($Argument in $Attribute.PositionalArguments) { $Aliases.Add($Argument.SafeGetValue()) }
        }

    }

}

$SortedFunctions    = @($Functions | Sort-Object -Unique)
$SortedAliases      = @($Aliases | Sort-Object -Unique)

function Format-ManifestArray {
    param ([string[]]$Items, [string]$Indent)
    if ($Items.Count -eq 0) { return '@()' }
    return "@(`n" + (($Items | ForEach-Object { "$Indent'$_'" }) -join ",`n") + "`n    )"
}

$Content    = [System.IO.File]::ReadAllText($ManifestPath) -replace "`r`n", "`n"
$Updated    = $Content

$Replacements = [ordered]@{
    'NestedModules'     = Format-ManifestArray -Items $NestedModules -Indent '        '
    'FunctionsToExport' = Format-ManifestArray -Items $SortedFunctions -Indent '        '
    'AliasesToExport'   = Format-ManifestArray -Items $SortedAliases -Indent '        '
}

foreach ($Key in $Replacements.Keys) {
    $Pattern = "(?ms)^(\s*$Key\s*=\s*)@\((?:[^()]|'[^']*')*?\)"
    if ($Updated -notmatch $Pattern) { throw "The [ $Key ] entry was not found in [ $ManifestPath ]" }
    $Value      = $Replacements[$Key]
    $Updated    = [regex]::Replace($Updated, $Pattern, { param ($Match) $Match.Groups[1].Value + $Value }, 'None', [TimeSpan]::FromSeconds(10))
}

$Changed = $Updated -cne $Content

if ($Test) {
    if ($Changed) { throw "The [ $ModuleName ] manifest is out of date, run ./build/Update-ModuleManifestExports.ps1" }
}
elseif ($Changed -and $PSCmdlet.ShouldProcess($ManifestPath, 'Update NestedModules, FunctionsToExport, & AliasesToExport')) {
    [System.IO.File]::WriteAllText($ManifestPath, $Updated, (New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $false))
}

[PSCustomObject]@{
    Manifest        = $ManifestPath
    Changed         = $Changed
    NestedModules   = $NestedModules.Count
    Functions       = $SortedFunctions.Count
    Aliases         = $SortedAliases.Count
}
