---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Users
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Users/New-ModrinthUserPayout.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ModrinthUserPayout
---

# New-ModrinthUserPayout

## SYNOPSIS

Withdraws the payout balance of a Modrinth user to PayPal or Venmo

## SYNTAX

### __AllParameterSets

```
New-ModrinthUserPayout [-Id] <string> -Amount <int> [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - New-LabrinthUserPayout

## DESCRIPTION

The New-ModrinthUserPayout cmdlet withdraws an amount of the payout balance of a user
to the payout wallet (PayPal or Venmo) of the user

WARNING: This is a financial operation that moves real money.
Certain amounts get
withheld for fees.
Do not use this cmdlet without first acknowledging the warnings on
the corresponding withdrawal page of the Modrinth website

Confirmation is always asked unless -Confirm:$false is used

Requires a token with the PAYOUTS_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
New-ModrinthUserPayout -Id 'my_user' -Amount 10
```

Withdraws 10 from the payout balance of the user my_user to the payout wallet after asking for confirmation

### EXAMPLE 2

```powershell
New-ModrinthUserPayout -Id 'my_user' -Amount 10 -WhatIf
```

Shows what would happen without withdrawing anything

## PARAMETERS

### -Amount

The amount to withdraw

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Confirm

Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- cf
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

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
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -WhatIf

Runs the command in a mode that only reports what would happen without performing the actions.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- wi
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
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

Endpoint : POST /v2/user/{id|username}/payouts
Scope    : PAYOUTS_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Users/New-ModrinthUserPayout.html)
