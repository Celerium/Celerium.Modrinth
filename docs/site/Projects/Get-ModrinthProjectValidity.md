---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Projects
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthProjectValidity.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthProjectValidity
---

# Get-ModrinthProjectValidity

## SYNOPSIS

Checks if a Modrinth project ID or slug is valid

## SYNTAX

### __AllParameterSets

```
Get-ModrinthProjectValidity [-Id] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthProjectValidity

## DESCRIPTION

The Get-ModrinthProjectValidity cmdlet checks if a project ID or slug exists &
returns the ID of the project

A "Not found" error is returned when the ID or slug does not exist

A token is not required, but it is sent when it is set so that
private & draft projects that the token can access are found

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthProjectValidity -Id 'sodium'
```

Returns the ID of the project with the slug sodium

### EXAMPLE 2

```powershell
'sodium', 'lithium' | Get-ModrinthProjectValidity
```

Returns the IDs of the projects with the slugs sodium & lithium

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

Endpoint : GET /v2/project/{id|slug}/check


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthProjectValidity.html)
