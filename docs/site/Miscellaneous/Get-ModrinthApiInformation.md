---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Miscellaneous
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Miscellaneous/Get-ModrinthApiInformation.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthApiInformation
---

# Get-ModrinthApiInformation

## SYNOPSIS

Gets information about the Modrinth API

## SYNTAX

### __AllParameterSets

```
Get-ModrinthApiInformation [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthApiInformation

## DESCRIPTION

The Get-ModrinthApiInformation cmdlet gets information about the Modrinth API,
the about message, the documentation link, the name, & the version of the API

This can be used to test that the API can be reached.
The request is sent to the
root of the API host, such as https://staging-api.modrinth.com

The production API host (https://api.modrinth.com) currently redirects this request to
the documentation (https://docs.modrinth.com) instead of returning the information, an
error is written when the response is not the API information.
The staging API returns
the information, use Add-ModrinthBaseURI -Environment Staging to use the staging API

A token is not required

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthApiInformation
```

Returns the about message, documentation link, name, & version of the API

### EXAMPLE 2

```powershell
Add-ModrinthBaseURI -Environment Staging; (Get-ModrinthApiInformation).version
```

Uses the staging API & returns the version of the API

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /
This endpoint is documented in the description of the OpenAPI spec, not in its paths


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Miscellaneous/Get-ModrinthApiInformation.html)
