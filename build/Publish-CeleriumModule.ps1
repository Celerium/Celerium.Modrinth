<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Publish-CeleriumModule.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-09-11
        EMAIL:   celerium@celerium.org
        Updated: 2026-12-18

    TODO:

.SYNOPSIS
    Publishes the module to the PowerShell Gallery through the release workflow

.DESCRIPTION
    The Publish-CeleriumModule script is the single entry point for publishing the module

    Every publication runs the same release logic (.github/workflows/release-module.yml), which
    builds & tests the module on every supported platform, publishes it to the PowerShell Gallery,
    creates the GitHub release, & updates CHANGELOG.md & the committed build output. Because of this
    a module is never published without its GitHub release & changelog entry

        - Dispatch (default) - Run from a workstation to start a manual release. The script starts the
                               Release workflow with the GitHub CLI (gh) & can wait for it to finish.
                               The version that is released is the manifest version of the -Ref branch
        - Publish            - Used by the release workflow only. Publishes build\<ModuleName>\<Version>
                               with the API key. The script refuses to run outside GitHub Actions so that a
                               module cannot be published without the rest of the release

    The PowerShell Gallery API key is never written to the console or a log

.PARAMETER ModuleName
    The name of the module to publish

    Default value: Celerium.Modrinth

.PARAMETER Ref
    The branch to release (Dispatch)

    Default value: main

.PARAMETER DryRun
    Starts the release workflow in dry run mode, which builds & validates without publishing (Dispatch)

.PARAMETER Wait
    Waits for the release workflow to finish & fails when the workflow fails (Dispatch)

.PARAMETER Version
    The built version to publish (Publish)

.PARAMETER NuGetApiKey
    The PowerShell Gallery API key with permission to publish the module (Publish)

.EXAMPLE
    .\Publish-CeleriumModule.ps1 -Wait

    Starts the Release workflow for the main branch & waits for the release to finish

.EXAMPLE
    .\Publish-CeleriumModule.ps1 -DryRun

    Starts the Release workflow in dry run mode

.EXAMPLE
    ./build/Publish-CeleriumModule.ps1 -Version 1.0.0 -NuGetApiKey $env:PSGALLERY_API_KEY

    Publishes build/Celerium.Modrinth/1.0.0, only inside the GitHub Actions release workflow

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

#Requires -Version 5.1

[CmdletBinding(DefaultParameterSetName = 'Dispatch', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.Modrinth',

    [Parameter(Mandatory = $false, ParameterSetName = 'Dispatch')]
    [ValidateNotNullOrEmpty()]
    [string]$Ref = 'main',

    [Parameter(Mandatory = $false, ParameterSetName = 'Dispatch')]
    [switch]$DryRun,

    [Parameter(Mandatory = $false, ParameterSetName = 'Dispatch')]
    [switch]$Wait,

    [Parameter(Mandatory = $true, ParameterSetName = 'Publish')]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory = $true, ParameterSetName = 'Publish')]
    [ValidateNotNullOrEmpty()]
    [string]$NuGetApiKey
)

$ErrorActionPreference = 'Stop'

try {

    $RootPath = Split-Path -Path $PSScriptRoot -Parent

    if ($PSCmdlet.ParameterSetName -eq 'Dispatch') {

        if (-not (Get-Command -Name gh -ErrorAction SilentlyContinue)) { throw 'The GitHub CLI (gh) is required, see https://cli.github.com' }

        $DryRunValue = $DryRun.IsPresent.ToString().ToLowerInvariant()

        if ($PSCmdlet.ShouldProcess("Release workflow on [ $Ref ]", "Start (dry_run = $DryRunValue)")) {

            # The runs that exist before the dispatch are recorded so that -Wait never watches an older run
            $KnownRuns = @(gh run list --workflow release.yml --branch $Ref --event workflow_dispatch --limit 50 --json databaseId --jq '.[].databaseId')

            gh workflow run release.yml --ref $Ref -f "dry_run=$DryRunValue"
            if ($LASTEXITCODE) { throw 'The Release workflow could not be started' }

            Write-Output "The Release workflow was started for [ $Ref ]"

            if ($Wait) {
                $RunId      = $null
                $Deadline   = (Get-Date).AddMinutes(2)
                while (-not $RunId -and (Get-Date) -lt $Deadline) {
                    Start-Sleep -Seconds 5
                    $RunId = @(gh run list --workflow release.yml --branch $Ref --event workflow_dispatch --limit 10 --json databaseId --jq '.[].databaseId') |
                                Where-Object { $_ -and $KnownRuns -notcontains $_ } | Select-Object -First 1
                }
                if (-not $RunId) { throw 'The new Release workflow run was not found within 2 minutes, check the Actions tab' }
                gh run watch $RunId --exit-status
                if ($LASTEXITCODE) { throw "The Release workflow run [ $RunId ] failed" }
            }

        }

        return

    }

    if ($env:GITHUB_ACTIONS -ne 'true') {
        throw 'Direct publishing only runs inside the GitHub Actions release workflow so that every publication creates its GitHub release & changelog entry. Run this script without -NuGetApiKey to start the Release workflow'
    }

    $ModulePath = Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath $ModuleName) -ChildPath $Version
    $ModulePsd1 = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

    $Manifest = Test-ModuleManifest -Path $ModulePsd1 -ErrorAction Stop
    if ($Manifest.Version -ne [version]$Version) { throw "The built manifest version [ $($Manifest.Version) ] is not [ $Version ]" }

    if ($PSCmdlet.ShouldProcess("$ModuleName $Version", 'Publish to the PowerShell Gallery')) {
        Publish-Module -Path $ModulePath -NuGetApiKey $NuGetApiKey -Repository PSGallery -ErrorAction Stop
        Write-Output "Published [ $ModuleName $Version ] to the PowerShell Gallery"
    }

}
catch {
    Write-Error $_
    exit 1
}
