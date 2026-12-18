---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Projects
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthProjectDependency.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthProjectDependency
---

# Get-ModrinthProjectDependency

## SYNOPSIS

Gets all of the dependencies of a Modrinth project

## SYNTAX

### __AllParameterSets

```
Get-ModrinthProjectDependency [-Id] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthProjectDependency

## DESCRIPTION

The Get-ModrinthProjectDependency cmdlet gets the projects & versions that the
versions of a project depend on

A token is not required, but it is sent when it is set so that
private & draft projects that the token can access are returned

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthProjectDependency -Id 'my_modpack'
```

Returns the projects & versions that the project my_modpack depends on

### EXAMPLE 2

```powershell
'my_modpack' | Get-ModrinthProjectDependency
```

Returns the projects & versions that the project my_modpack depends on

## PARAMETERS

### -Id

The ID or slug of the project

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : GET /v2/project/{id|slug}/dependencies


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthProjectDependency.html)
