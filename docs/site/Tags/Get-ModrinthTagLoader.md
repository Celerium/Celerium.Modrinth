---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Tags
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagLoader.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthTagLoader
---

# Get-ModrinthTagLoader

## SYNOPSIS

Gets the Modrinth loaders

## SYNTAX

### __AllParameterSets

```
Get-ModrinthTagLoader [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthTagLoader

## DESCRIPTION

The Get-ModrinthTagLoader cmdlet gets an array of loaders, their icons,
& the project types that they support

A token is not required

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthTagLoader
```

Returns all loaders

### EXAMPLE 2

```powershell
Get-ModrinthTagLoader | Where-Object { $_.supported_project_types -contains 'modpack' }
```

Returns the loaders that support modpacks

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /v2/tag/loader


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagLoader.html)
