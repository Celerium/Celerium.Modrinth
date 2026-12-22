---
Module Name: Celerium.Modrinth
online version: https://github.com/Celerium/Celerium.Modrinth
title: Home
has_children: true
layout: default
nav_order: 1
---

<h1 align="center">
  <br>
  <a href="https://celerium.org"><img src="https://raw.githubusercontent.com/Celerium/Celerium.Modrinth/refs/heads/main/.github/images/PoSHGallery_Celerium.Modrinth.png" alt="Celerium.Modrinth" width="200"></a>
  <br>
  Celerium.Modrinth
  <br>
</h1>

[![CI][CI-shield]][CI-url]
[![GitHub_Pages][GitHub_Pages-shield]][GitHub_Pages-url]

[![PoshGallery_Version][PoshGallery_Version-shield]][PoshGallery_Version-url]
[![PoshGallery_Platforms][PoshGallery_Platforms-shield]][PoshGallery_Platforms-url]
[![PoshGallery_Downloads][PoshGallery_Downloads-shield]][PoshGallery_Downloads-url]
[![codeSize][codeSize-shield]][codeSize-url]

[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<a name="readme-top"></a>

<!-- PROJECT LOGO -->
<br />
<div align="center">
  <a href="https://celerium.org">
    <img src="https://raw.githubusercontent.com/Celerium/Celerium.Modrinth/refs/heads/main/.github/images/PoSHGitHub_Celerium.Modrinth.png" alt="Logo">
  </a>

  <p align="center">
    <a href="https://www.powershellgallery.com/packages/Celerium.Modrinth" target="_blank">PowerShell Gallery</a>
    ·
    <a href="https://github.com/Celerium/Celerium.Modrinth/issues/new/choose" target="_blank">Report Bug</a>
    ·
    <a href="https://github.com/Celerium/Celerium.Modrinth/issues/new/choose" target="_blank">Request Feature</a>
  </p>
</div>

---

## Buy me a coffee

Whether you use this project, have learned something from it, or just like it, please consider supporting it by buying me a coffee, so I can dedicate more time on open-source projects like this :)

<a href="https://www.buymeacoffee.com/celerium" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-blue.png" alt="Buy Me a Coffee" style="height: 60px !important;width: 217px !important;" ></a>


## About The Project

The [Celerium.Modrinth](https://github.com/Celerium/Celerium.Modrinth) PowerShell module is a wrapper for the [Modrinth](https://modrinth.com) API v2 (Labrinth), which hosts Minecraft mods, modpacks, resource packs, shaders, & plugins.

- Every endpoint of the [official OpenAPI spec](https://docs.modrinth.com/openapi.yaml) has a function, see [docs/Endpoints.csv](docs/Endpoints.csv)
- The OAuth endpoints of the [OAuth guide](https://docs.modrinth.com/guide/oauth/) are also supported
- Works on Windows PowerShell 5.1 & PowerShell 7+ on Windows, Linux, & macOS

| HTTP method | Function       | Example                     | Labrinth alias              |
|-------------|----------------|-----------------------------|-----------------------------|
| GET         | `Get-Modrinth*`    | `Get-ModrinthProject`       | `Get-LabrinthProject`       |
| POST        | `New-Modrinth*`    | `New-ModrinthVersion`       | `New-LabrinthVersion`       |
| PATCH \ PUT | `Set-Modrinth*`    | `Set-ModrinthProject`       | `Set-LabrinthProject`       |
| DELETE      | `Remove-Modrinth*` | `Remove-ModrinthVersion`    | `Remove-LabrinthVersion`    |

Every function also has a `Labrinth` alias for compatibility. The aliases are only a convenience, scripts should use the full `Modrinth` function names.

### Write functions

Functions that create, change, or delete data support `-WhatIf` & ask for confirmation before a request is sent. Use `-Confirm:$false` in scripts.

```posh
# Shows the request that would be sent, nothing is sent
Set-ModrinthProject -Id 'my_project' -Description 'A short description' -WhatIf
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Install

```posh
Install-Module -Name Celerium.Modrinth
Import-Module -Name Celerium.Modrinth
```

## Initial Setup

Most read requests do not need a token. Requests that create or change data, or read private data (such as notifications or payouts) need a [personal access token](https://modrinth.com/settings/pats) or an OAuth access token with the required scope. The scope of each function is listed in its help & in [docs/Endpoints.csv](docs/Endpoints.csv).

```posh
# Prompts for the token, which is stored in memory as a SecureString
Add-ModrinthAPIKey

# Or read it from an environment variable (recommended for CI\CD, Linux, & macOS)
$env:MODRINTH_API_KEY = '<token from a secret store>'
Import-Module -Name Celerium.Modrinth

# Validates the token
Test-ModrinthAPIKey

# Use the staging API while testing write requests
Add-ModrinthBaseURI -Environment Staging
```

- `Export-ModrinthModuleSettings` saves the settings for the current user. On Windows the token is encrypted with DPAPI, on Linux & macOS the token is **not** saved, use `MODRINTH_API_KEY` or a secret store instead
- The `MODRINTH_API_KEY` & `MODRINTH_BASE_URI` environment variables are read when the module is imported
- Never commit a token. If a token was exposed, revoke it in the [Modrinth settings](https://modrinth.com/settings/pats) & create a new one

### OAuth

```posh
$Authorization = Get-ModrinthOAuthAuthorizationUri -ClientId 'my_client_id' -RedirectUri 'https://localhost/callback' -Scope 'USER_READ'
# Open $Authorization.Uri in a browser, verify that the state of the redirect matches $Authorization.State, then
$Token = New-ModrinthOAuthToken -Code $Code -ClientId 'my_client_id' -RedirectUri 'https://localhost/callback' -ClientSecret (Read-Host -AsSecureString)
Add-ModrinthAPIKey -ApiKeySecureString $Token.AccessToken
```

## Usage

```posh
# Search, with facets that are ANDed (arrays inside are ORed)
Get-ModrinthSearch -Query 'map' -Facets 'project_type:mod', @('categories:fabric', 'categories:quilt') -Index downloads

# Every page of the search results, stops early with Select-Object -First
Get-ModrinthSearch -Facets 'project_type:shader' -AllResults | Select-Object -First 500

# Projects, versions, & files
Get-ModrinthProject -Id 'sodium'
Get-ModrinthVersion -ProjectId 'sodium' -Loaders 'fabric' -GameVersions '1.20.1' -IncludeChangelog $false
Get-ModrinthVersionFile -Hash '619e250c133106bacc3e3b560839bd4b324dfda8' -Algorithm sha1

# Tags
Get-ModrinthTagGameVersion | Where-Object { $_.version_type -eq 'release' }

# Write requests (token required)
New-ModrinthVersion -ProjectId 'AABBCCDD' -Name '1.0.0' -VersionNumber '1.0.0' -GameVersions '1.20.1' -VersionType release -Loaders 'fabric' -FilePath .\MyMod-1.0.0.jar
```

- Errors from the API are terminating errors with the status code in the error ID, such as `ModrinthApi.404`
- Rate limits (HTTP 429) are retried after the `X-Ratelimit-Reset` seconds, GET requests are also retried after server & network errors
- `Invoke-ModrinthRequest` can call any endpoint directly, the `Invoke_ModrinthRequest_Parameters` variable shows the last request with the token masked
- More examples are in the [examples](examples) folder

### Known API differences

- `GET /` (API information, documented in the description of the OpenAPI spec) redirects to the documentation on the production API, `Get-ModrinthApiInformation` works against the staging API
- The OAuth guide calls `https://api.modrinth.com/_internal/oauth/token` the authorization URL in one sentence, its URL table lists `https://modrinth.com/auth/authorize` for the authorization page, which `Get-ModrinthOAuthAuthorizationUri` uses

<p align="right">(<a href="#readme-top">back to top</a>)</p>

### Development

| Task                                | Command                                         |
|-------------------------------------|-------------------------------------------------|
| Install the pinned prerequisites    | `./build/Install-Prerequisites.ps1`             |
| Download & convert the OpenAPI spec | `./build/Get-ModrinthSpec.ps1`                  |
| Compare with the online spec        | `./build/Compare-ModrinthSpec.ps1`              |
| Scaffold a new function             | `./build/New-Command.ps1 -Name <Verb-Noun> -Category <Category>` |
| Update the manifest exports         | `./build/Update-ModuleManifestExports.ps1`      |
| Update docs/Endpoints.csv           | `./build/Update-EndpointCsv.ps1`                |
| Run the tests                       | `./build/Invoke-PesterTests.ps1`                |
| Build build/Celerium.Modrinth/{Version} | `./build/Invoke-ModuleBuild.ps1`            |
| Test the built module               | `./build/Invoke-PesterTests.ps1 -BuildTarget built` |
| Generate the documentation          | `./build/Invoke-HelpContent.ps1`                |
| Release (manual)                    | `./build/Publish-CeleriumModule.ps1 -Wait`      |

The release process is described in [RELEASING.md](.github/RELEASING.md).

<p align="right">(<a href="#readme-top">back to top</a>)</p>
---

## Contributing

Contributions are what makes the open-source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

If you have a suggestion that would make this better, please fork the repo and create a pull request. You can also simply open an issue with the tag "enhancement".
Don't forget to give the project a star! Thanks again!

See the [CONTRIBUTING](https://github.com/Celerium/Celerium.Modrinth/blob/main/.github/CONTRIBUTING.md) guide for more information about contributing.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

Distributed under the MIT license. See [LICENSE](https://github.com/Celerium/Celerium.Modrinth/blob/main/LICENSE) for more information.

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->

[CI-shield]:                        https://img.shields.io/github/actions/workflow/status/Celerium/Celerium.Modrinth/ci.yml?style=for-the-badge&label=CI
[CI-url]:                           https://github.com/Celerium/Celerium.Modrinth/actions/workflows/ci.yml

[GitHub_Pages-shield]:              https://img.shields.io/github/actions/workflow/status/celerium/Celerium.Modrinth/pages%2Fpages-build-deployment?style=for-the-badge&label=GitHub%20Pages
[GitHub_Pages-url]:                 https://github.com/Celerium/Celerium.Modrinth/actions/workflows/pages/pages-build-deployment

[GitHub_License-shield]:            https://img.shields.io/github/license/celerium/Celerium.Modrinth?style=for-the-badge
[GitHub_License-url]:               https://github.com/Celerium/Celerium.Modrinth/blob/main/LICENSE

[PoshGallery_Version-shield]:       https://img.shields.io/powershellgallery/v/Celerium.Modrinth?include_prereleases&style=for-the-badge
[PoshGallery_Version-url]:          https://www.powershellgallery.com/packages/Celerium.Modrinth

[PoshGallery_Platforms-shield]:     https://img.shields.io/powershellgallery/p/Celerium.Modrinth?style=for-the-badge
[PoshGallery_Platforms-url]:        https://www.powershellgallery.com/packages/Celerium.Modrinth

[PoshGallery_Downloads-shield]:     https://img.shields.io/powershellgallery/dt/Celerium.Modrinth?style=for-the-badge
[PoshGallery_Downloads-url]:        https://www.powershellgallery.com/packages/Celerium.Modrinth

[codeSize-shield]:                  https://img.shields.io/github/repo-size/celerium/Celerium.Modrinth?style=for-the-badge
[codeSize-url]:                     https://github.com/Celerium/Celerium.Modrinth

[contributors-shield]:              https://img.shields.io/github/contributors/celerium/Celerium.Modrinth?style=for-the-badge
[contributors-url]:                 https://github.com/Celerium/Celerium.Modrinth/graphs/contributors

[forks-shield]:                     https://img.shields.io/github/forks/celerium/Celerium.Modrinth?style=for-the-badge
[forks-url]:                        https://github.com/Celerium/Celerium.Modrinth/network/members

[stars-shield]:                     https://img.shields.io/github/stars/celerium/Celerium.Modrinth?style=for-the-badge
[stars-url]:                        https://github.com/Celerium/Celerium.Modrinth/stargazers

[issues-shield]:                    https://img.shields.io/github/issues/Celerium/Celerium.Modrinth?style=for-the-badge
[issues-url]:                       https://github.com/Celerium/Celerium.Modrinth/issues
