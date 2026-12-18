---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Projects
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthRandomProject.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthRandomProject
---

# Get-ModrinthRandomProject

## SYNOPSIS

Gets random Modrinth projects

## SYNTAX

### __AllParameterSets

```
Get-ModrinthRandomProject [-Count] <int> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthRandomProject

## DESCRIPTION

The Get-ModrinthRandomProject cmdlet gets a list of random projects

A token is not required

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthRandomProject -Count 10
```

Returns 10 random projects

## PARAMETERS

### -Count

The number of random projects to return (0 - 100)

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /v2/projects_random


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthRandomProject.html)
