---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Users
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Users/Set-ModrinthUser.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: PATCH
PlatyPS schema version: 2024-05-01
title: Set-ModrinthUser
---

# Set-ModrinthUser

## SYNOPSIS

Modifies a Modrinth user

## SYNTAX

### __AllParameterSets

```
Set-ModrinthUser [-Id] <string> [-Username <string>] [-Name <string>] [-Email <string>]
 [-Bio <string>] [-PayoutData <hashtable>] [-AdditionalProperty <hashtable>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-LabrinthUser

## DESCRIPTION

The Set-ModrinthUser cmdlet modifies the properties of a user

Only the parameters that are used are sent, all other properties of the user are not changed

The OpenAPI spec lists username as a required property of the request body, but this is a
partial update so -Username is optional & is only sent when it is used.
If the API rejects
a request without a username, use -Username with the current username of the user

Requires a token with the USER_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
Set-ModrinthUser -Id 'my_user' -Bio 'My short biography'
```

Changes the bio of the user my_user after asking for confirmation

### EXAMPLE 2

```powershell
Set-ModrinthUser -Id 'my_user' -Name 'My User' -Confirm:$false
```

Changes the display name of the user my_user without asking for confirmation

## PARAMETERS

### -AdditionalProperty

A hashtable of additional API properties to send, such as properties that do not have a
parameter or properties that must be sent as $null, such as @{ name = $null }

The parameters of this function replace properties with the same name

```yaml
Type: System.Collections.Hashtable
DefaultValue: ''
SupportsWildcards: false
Aliases: []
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

### -Bio

A description of the user

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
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

### -Email

The email of the user

Use -AdditionalProperty @{ email = $null } to remove the email

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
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
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Name

The display name of the user

Use -AdditionalProperty @{ name = $null } to remove the display name

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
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

### -PayoutData

The payout data of the user, a hashtable with any of the keys payout_wallet,
payout_wallet_type, & payout_address, such as
@{ payout_wallet = 'paypal'; payout_wallet_type = 'email'; payout_address = 'support@modrinth.com' }

payout_wallet allowed values: 'paypal', 'venmo'
payout_wallet_type allowed values: 'email', 'phone', 'user_handle'

The payout balance cannot be modified

```yaml
Type: System.Collections.Hashtable
DefaultValue: ''
SupportsWildcards: false
Aliases: []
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

### -Username

The username of the user

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : PATCH /v2/user/{id|username}
Scope    : USER_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Users/Set-ModrinthUser.html)
