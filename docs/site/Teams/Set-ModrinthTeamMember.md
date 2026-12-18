---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Teams
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Teams/Set-ModrinthTeamMember.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: PATCH
PlatyPS schema version: 2024-05-01
title: Set-ModrinthTeamMember
---

# Set-ModrinthTeamMember

## SYNOPSIS

Modifies a member of a Modrinth team

## SYNTAX

### __AllParameterSets

```
Set-ModrinthTeamMember [-TeamId] <string> [-UserId] <string> [-Role <string>] [-Permissions <long>]
 [-PayoutsSplit <int>] [-Ordering <int>] [-AdditionalProperty <hashtable>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-LabrinthTeamMember

## DESCRIPTION

The Set-ModrinthTeamMember cmdlet modifies the role, permissions, payouts split,
or ordering of a member of a team

Only the parameters that are used are sent, all other properties of the member are not changed

Requires a token with the PROJECT_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
Set-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId 'my_user' -Role 'Contributor' -Permissions 127
```

Changes the role & permissions of the user my_user in the team MMNNOOPP after asking for confirmation

### EXAMPLE 2

```powershell
Set-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId 'my_user' -PayoutsSplit 50 -Confirm:$false
```

Changes the payouts split of the user my_user without asking for confirmation

## PARAMETERS

### -AdditionalProperty

A hashtable of additional API properties to send, such as properties that do not have a parameter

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

### -Ordering

The order of the member

```yaml
Type: System.Int32
DefaultValue: 0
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

### -PayoutsSplit

The split of the payouts that goes to the member.
The proportion of the payouts that
the member gets is its split divided by the sum of the splits of all members

```yaml
Type: System.Int32
DefaultValue: 0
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

### -Permissions

The permissions of the member in bitfield format

In order from the first to the tenth bit, the bits are:
UPLOAD_VERSION (1), DELETE_VERSION (2), EDIT_DETAILS (4), EDIT_BODY (8), MANAGE_INVITES (16),
REMOVE_MEMBER (32), EDIT_MEMBER (64), DELETE_PROJECT (128), VIEW_ANALYTICS (256), VIEW_PAYOUTS (512)

```yaml
Type: System.Int64
DefaultValue: 0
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

### -Role

The role of the member, such as Contributor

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

### -TeamId

The ID of the team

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

### -UserId

The ID or username of the user

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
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

Endpoint : PATCH /v2/team/{id}/members/{id|username}
Scope    : PROJECT_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Teams/Set-ModrinthTeamMember.html)
