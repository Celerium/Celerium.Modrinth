---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Users
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Users/Get-ModrinthUserPayout.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthUserPayout
---

# Get-ModrinthUserPayout

## SYNOPSIS

Gets the payout history of a Modrinth user

## SYNTAX

### __AllParameterSets

```
Get-ModrinthUserPayout [-Id] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthUserPayout

## DESCRIPTION

The Get-ModrinthUserPayout cmdlet gets the payout history of a user

Requires a token with the PAYOUTS_READ scope

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthUserPayout -Id 'my_user'
```

Returns the payout history of the user my_user

### EXAMPLE 2

```powershell
(Get-ModrinthUser).id | Get-ModrinthUserPayout
```

Returns the payout history of the user of the token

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

Endpoint : GET /v2/user/{id|username}/payouts
Scope    : PAYOUTS_READ


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Users/Get-ModrinthUserPayout.html)
