---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Tags
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagCategory.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthTagCategory
---

# Get-ModrinthTagCategory

## SYNOPSIS

Gets the Modrinth categories

## SYNTAX

### __AllParameterSets

```
Get-ModrinthTagCategory [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthTagCategory

## DESCRIPTION

The Get-ModrinthTagCategory cmdlet gets an array of categories, their icons,
& the project types that they are applicable to

A token is not required

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthTagCategory
```

Returns all categories

### EXAMPLE 2

```powershell
Get-ModrinthTagCategory | Where-Object { $_.project_type -eq 'mod' }
```

Returns the categories that are applicable to mods

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /v2/tag/category


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagCategory.html)
