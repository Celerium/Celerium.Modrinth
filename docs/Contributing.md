---
title: Contributing
parent: Home
nav_order: 3
---

[Source Contributing Guide](https://github.com/Celerium/Celerium.Modrinth/blob/main/.github/CONTRIBUTING.md)

---

# Contributing to Celerium.Modrinth

Thank you for helping improve Celerium.Modrinth! This guide explains how to report a problem, suggest a change, & submit a pull request.

## Report a bug or ask for help

- Search the [existing issues](https://github.com/Celerium/Celerium.Modrinth/issues) first, someone may already have reported it.
- If nothing matches, [open a new issue](https://github.com/Celerium/Celerium.Modrinth/issues/new/choose) & pick the form that fits: bug report, feature request, documentation request, or help request.
- Never post API keys, tokens, passwords, or customer data. Redact them from code samples & logs.
- Report security vulnerabilities privately, as described in the [security policy](https://github.com/Celerium/Celerium.Modrinth/blob/main/.github/SECURITY.md).

## Suggest a feature or a change

- Open a [feature request](https://github.com/Celerium/Celerium.Modrinth/issues/new?template=feature_request.yml) that describes the problem & the outcome you would like.
- Discuss larger changes in an issue before you start writing code.

## Submit a pull request

1. Fork the repository & create a branch from `main`.
2. Make your change & follow the [code standards](#code-standards).
3. Add or update the Pester tests & the comment-based help.
4. Run the tests on Windows PowerShell 5.1 & PowerShell 7+ (see [Development workflow](#development-workflow)).
5. Open a pull request & complete the pull request template.

Pull requests are reviewed as time allows. Code cleanup is usually merged when the next version is released.

## Development workflow

All the build scripts are in the `build` folder. `<Version>` is the `ModuleVersion` in `Celerium.Modrinth/Celerium.Modrinth.psd1`.

```powershell
# Install or update the build & test prerequisites
./build/Install-Prerequisites.ps1

# Add a new function or regenerate the generated functions, the module specific notes below explain how
Get-Help ./build/New-Command.ps1 -Full

# Test the source module, build the module, & test the built module
./build/Invoke-PesterTests.ps1 -Version <Version> -BuildTarget notBuilt
./build/Invoke-ModuleBuild.ps1 -Version <Version>
./build/Invoke-PesterTests.ps1 -Version <Version> -BuildTarget built

# Regenerate the documentation in the docs folder
./build/Invoke-HelpContent.ps1
```

- Run the tests with Windows PowerShell 5.1 (`powershell.exe`) & PowerShell 7+ (`pwsh`). The CI workflow runs them on every supported platform.
- The documentation in `docs` is generated from the comment-based help. Update the help, not the markdown.
- The built module (`build/Celerium.Modrinth/<Version>`) is not committed.

## Code standards

- Use PascalCase for functions, parameters, variables, & scripts, & an approved verb (`Get-Verb`) for every function.
- Use full command names, never aliases.
- Code must run on Windows PowerShell 5.1 & PowerShell 7+. Do not use `??`, `?.`, the ternary operator, `&&` / `||`, or `ForEach-Object -Parallel`.
- Build paths with `Join-Path`.
- Commands that change state support `-WhatIf` & `-Confirm` (`SupportsShouldProcess`).
- Unit tests are offline & repeatable: mock every API request & only use made-up values. Tests that need a real API or the internet are tagged (such as `Live` or `Online`).

## Module specific notes

- The functions are hand written, one for each endpoint of the Modrinth (Labrinth) API. Scaffold one with `./build/New-Command.ps1 -Name <Verb-Noun> -Category <Category>` (add `-Scope Private` for a private function). The noun must start with `Modrinth`.
- Verbs follow the HTTP method: `GET` is `Get-Modrinth*`, `POST` is `New-Modrinth*`, `PATCH` & `PUT` are `Set-Modrinth*`, & `DELETE` is `Remove-Modrinth*`. Every function has a `Labrinth` alias, such as `[Alias('Get-LabrinthProject')]`, the scaffold adds it.
- API names are converted to PascalCase parameters with `ConvertTo-ModrinthApiParameter`.
- Help sections are in this order: `.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER` (every parameter), `.EXAMPLE`, `.NOTES` (`Endpoint : METHOD /v2/path`), & `.LINK` (`https://celerium.github.io/Celerium.Modrinth/site/<Category>/<Function>.html`). The `Endpoint` lines link each function to the spec.
- After you add, rename, or remove a function run `./build/Update-ModuleManifestExports.ps1` (the export lists of `Celerium.Modrinth/Celerium.Modrinth.psd1`) & `./build/Update-EndpointCsv.ps1` (`docs/Endpoints.csv`, it fails when a spec endpoint has no function). Both accept `-Test` to only check. CI fails when they are out of date.
- The spec `docs/Modrinth-openapi.yaml` is the source of truth. `./build/Get-ModrinthSpec.ps1` downloads it & writes `docs/Modrinth-openapi.json` with `./build/ConvertTo-ModrinthSpecJson.ps1` (CI checks that the JSON is up to date). `./build/Compare-ModrinthSpec.ps1` shows what changed.
- The optional `Live` tests (`tests/Live`) send read-only requests to the real API & only run when `MODRINTH_LIVE_TESTS` is `1`. `MODRINTH_API_KEY` is optional (a token with only the `USER_READ` scope is enough): `./build/Invoke-PesterTests.ps1 -Version <Version> -BuildTarget notBuilt -IncludeTag Live -ExcludeTag Online`.
---

Thank you! :heart:
