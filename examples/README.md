<h1 align="center">
  <br>
  <a href="http://Celerium.org"><img src="https://raw.githubusercontent.com/Celerium/Celerium.Modrinth/refs/heads/main/.github/images/PoSHGallery_Celerium.Modrinth.png" alt="_CeleriumDemo" width="200"></a>
  <br>
  Celerium.Modrinth_Examples
  <br>
</h1>

---

## Examples

- :book: Project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.Modrinth/)
- :book: Modrinth's API documentation can be found at [docs.modrinth.com](https://docs.modrinth.com/api/)

Every example only makes read (GET) requests to the Modrinth API, uses full cmdlet names, & never stores a credential.

|Script                                                                                  |Description                                                                                  |
|----------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------|
|[Get-ModrinthProject.ps1](Get-ModrinthProject.ps1)                                      |Returns a summary of a project with its latest versions, team members, & dependencies         |
|[Invoke-ModrinthAuthenticationExample.ps1](Invoke-ModrinthAuthenticationExample.ps1)    |Authenticates with a personal access token or the OAuth authorization code flow & shows the user|

```posh
# No token is needed to read public data
.\Get-ModrinthProject.ps1 -Id sodium -Loader fabric -GameVersion 1.20.1

# The token is read from the MODRINTH_API_KEY environment variable or prompted for as a SecureString
.\Invoke-ModrinthAuthenticationExample.ps1
```

:warning: Please note that the following examples are provided **"AS IS"** and only serve as a proof of concept to show possible uses of the [Celerium.Modrinth](https://github.com/Celerium/Celerium.Modrinth) PowerShell wrapper

---

## Buy me a coffee

Whether you use this project, have learned something from it, or just like it, please consider supporting it by buying me a coffee, so I can dedicate more time on open-source projects like this :)

<a href="https://www.buymeacoffee.com/Celerium" target="_blank"><img src="https://www.buymeacoffee.com/assets/img/guidelines/download-assets-sm-2.svg" alt="Buy Me A Coffee" style="width:150px;height:50px;"></a>
