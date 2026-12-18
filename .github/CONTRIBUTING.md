# How to contribute to this module

## **Did you find a bug?**

* **Ensure the bug was not already reported** by searching on GitHub under [Issues](https://github.com/Celerium/Celerium.Modrinth/issues).

* If you're unable to find an open issue addressing the problem, [open a new one](https://github.com/Celerium/Celerium.Modrinth/issues/new). Be sure to include a **title and clear description**, as much relevant information as possible, and a **code sample** or an **executable test case** demonstrating the expected behavior that is not occurring.

## **Did you write a patch that fixes a bug?**

* Open a new GitHub pull request (PR) with the patch.

* Ensure the PR description clearly describes the problem and solution. Include the relevant issue number if applicable.

## **Do you intend to add a new feature or change an existing one?**

* Suggest your change by creating a GitHub issue tagged with "Enhancement"

* Create a branch and start working on your new feature, following feedback from the community.

* Once the new feature is ready, submit a pull request. If the feature is accepted and has passed all CI testing, the pull request will be approved.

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

> Based off of the Ruby on Rails project [contribution guide](https://github.com/rails/rails/blob/master/CONTRIBUTING.md).
