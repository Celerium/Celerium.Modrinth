---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Tags
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagGameVersion.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthTagGameVersion
---

# Get-ModrinthTagGameVersion

## SYNOPSIS

Gets the Modrinth game versions

## SYNTAX

### __AllParameterSets

```
Get-ModrinthTagGameVersion [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthTagGameVersion

## DESCRIPTION

The Get-ModrinthTagGameVersion cmdlet gets an array of game versions & information about them,
the version type, the release date, & whether it is a major version

A token is not required

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthTagGameVersion
```

Returns all game versions

### EXAMPLE 2

```powershell
Get-ModrinthTagGameVersion | Where-Object { $_.version_type -eq 'release' -and $_.major }
```

Returns the major release game versions

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /v2/tag/game_version


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagGameVersion.html)
