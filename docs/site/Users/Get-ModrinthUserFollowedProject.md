---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Users
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Users/Get-ModrinthUserFollowedProject.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthUserFollowedProject
---

# Get-ModrinthUserFollowedProject

## SYNOPSIS

Gets the projects that a Modrinth user follows

## SYNTAX

### __AllParameterSets

```
Get-ModrinthUserFollowedProject [-Id] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthUserFollowedProject

## DESCRIPTION

The Get-ModrinthUserFollowedProject cmdlet gets the projects that a user follows

Requires a token with the USER_READ scope

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthUserFollowedProject -Id 'my_user'
```

Returns the projects that the user my_user follows

### EXAMPLE 2

```powershell
(Get-ModrinthUser).id | Get-ModrinthUserFollowedProject
```

Returns the projects that the user of the token follows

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

Endpoint : GET /v2/user/{id|username}/follows
Scope    : USER_READ


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Users/Get-ModrinthUserFollowedProject.html)
