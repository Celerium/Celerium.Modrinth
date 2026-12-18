---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Tags
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagProjectType.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthTagProjectType
---

# Get-ModrinthTagProjectType

## SYNOPSIS

Gets the Modrinth project types

## SYNTAX

### __AllParameterSets

```
Get-ModrinthTagProjectType [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthTagProjectType

## DESCRIPTION

The Get-ModrinthTagProjectType cmdlet gets an array of valid project types,
such as mod, modpack, resourcepack, & shader

A token is not required

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthTagProjectType
```

Returns all project types

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /v2/tag/project_type


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagProjectType.html)
