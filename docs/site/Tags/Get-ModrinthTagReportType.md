---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Tags
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagReportType.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthTagReportType
---

# Get-ModrinthTagReportType

## SYNOPSIS

Gets the Modrinth report types

## SYNTAX

### __AllParameterSets

```
Get-ModrinthTagReportType [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthTagReportType

## DESCRIPTION

The Get-ModrinthTagReportType cmdlet gets an array of valid report types,
such as spam, copyright, inappropriate, malicious, name-squatting, & other

A token is not required

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthTagReportType
```

Returns all report types

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /v2/tag/report_type


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagReportType.html)
