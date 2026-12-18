---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Miscellaneous
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Miscellaneous/Get-ModrinthStatistic.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthStatistic
---

# Get-ModrinthStatistic

## SYNOPSIS

Gets statistics about Modrinth

## SYNTAX

### __AllParameterSets

```
Get-ModrinthStatistic [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthStatistic

## DESCRIPTION

The Get-ModrinthStatistic cmdlet gets various statistics about this Modrinth instance,
the number of projects, versions, version files, & authors (users with projects)

A token is not required

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthStatistic
```

Returns the number of projects, versions, files, & authors on Modrinth

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /v2/statistics


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Miscellaneous/Get-ModrinthStatistic.html)
