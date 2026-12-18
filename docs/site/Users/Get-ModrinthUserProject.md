---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Users
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Users/Get-ModrinthUserProject.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthUserProject
---

# Get-ModrinthUserProject

## SYNOPSIS

Gets the projects of a Modrinth user

## SYNTAX

### __AllParameterSets

```
Get-ModrinthUserProject [-Id] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthUserProject

## DESCRIPTION

The Get-ModrinthUserProject cmdlet gets the projects of a user

A token is not required, but it is sent when it is set so that
private & draft projects that the token can access are returned

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthUserProject -Id 'my_user'
```

Returns the projects of the user my_user

### EXAMPLE 2

```powershell
'my_user', 'EEFFGGHH' | Get-ModrinthUserProject
```

Returns the projects of both users, one request is made for each user

## PARAMETERS

### -Id

The ID or username of the user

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

Endpoint : GET /v2/user/{id|username}/projects


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Users/Get-ModrinthUserProject.html)
