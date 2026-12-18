---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Tags
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagSideType.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthTagSideType
---

# Get-ModrinthTagSideType

## SYNOPSIS

Gets the Modrinth side types

## SYNTAX

### __AllParameterSets

```
Get-ModrinthTagSideType [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthTagSideType

## DESCRIPTION

The Get-ModrinthTagSideType cmdlet gets an array of valid side types,
such as required, optional, unsupported, & unknown

A token is not required

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthTagSideType
```

Returns all side types

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /v2/tag/side_type


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagSideType.html)
