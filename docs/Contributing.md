---
title: Contributing
parent: Home
nav_order: 3
---

[Source Contributing Guide](https://github.com/Celerium/Celerium.Modrinth/blob/main/.github/CONTRIBUTING.md)

---

# How to contribute to this module

> Please note: As a loose rule any pull requests for general code cleanup will generally be merged when a new version is released. I have a limited number of hours per week to review and test pull requests. I will do my best to test pull requests within a reasonable time frame, but no guarantees can be made

## **Did you find a bug?**

* **Ensure the bug was not already reported** by searching on GitHub under [Issues](https://github.com/Celerium/Celerium.Modrinth/issues)

* If you're unable to find an open issue addressing the problem, [open a new one](https://github.com/Celerium/Celerium.Modrinth/issues/new/choose)
  * Be sure to include a **title and clear description**, as much relevant information as possible, and a **code sample** or an **executable test case** demonstrating the expected behavior that is not occurring

## **Did you write a patch that fixes a bug?**

* [ ] Submit a pull request to the **main** branch
* [ ] Ensure the pull request description clearly describes the problem and solution

If the feature is accepted and I have time to test, the pull request will be approved

## **Do you intend to add a new feature or change an existing one?**

* Suggest your change by creating a GitHub issue tagged with "Enhancement"

* Create a branch and start working on your new feature, following feedback from the community

* Once the new feature is ready,

  * [ ] Update any documentation if needed
  * [ ] Submit a pulling request to the **main** branch

If the feature is accepted and I have time to test, the pull request will be approved

## **Module conventions**

* Functions follow the HTTP method of the endpoint: GET = `Get-Modrinth*`, POST = `New-Modrinth*`, PATCH \ PUT = `Set-Modrinth*`, DELETE = `Remove-Modrinth*`
* Every function has a `Labrinth` alias defined with `[Alias('Verb-LabrinthNoun')]`. Never call an alias in code, tests, or examples
* Commands, parameters, variables, & scripts are PascalCase. API names are converted with `ConvertTo-ModrinthApiParameter`
* Comment based help sections are in this order: `.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER` (every parameter), `.EXAMPLE`, `.NOTES` (`Endpoint : METHOD /v2/path`), `.LINK`
* Code must run on Windows PowerShell 5.1 & PowerShell 7+ on Windows, Linux, & macOS
* Never commit a token or secret. Tests use fake values & mock every request

Before opening a pull request run:

```posh
./build/Install-Prerequisites.ps1
./build/Update-ModuleManifestExports.ps1
./build/Update-EndpointCsv.ps1
./build/Invoke-PesterTests.ps1
./build/Invoke-ModuleBuild.ps1
./build/Invoke-PesterTests.ps1 -BuildTarget built
```
Thanks! :heart:

---

> Based off of the Ruby on Rails project [contribution guide](https://github.com/rails/rails/blob/master/CONTRIBUTING.md)
