---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Teams
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Teams/New-ModrinthTeamMember.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ModrinthTeamMember
---

# New-ModrinthTeamMember

## SYNOPSIS

Adds a user to a Modrinth team

## SYNTAX

### __AllParameterSets

```
New-ModrinthTeamMember [-TeamId] <string> [-UserId] <string> [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - New-LabrinthTeamMember

## DESCRIPTION

The New-ModrinthTeamMember cmdlet invites a user to a team.
The user must accept the
invite (see New-ModrinthTeamJoin) to become a member of the team

The user must be identified by its ID, usernames cannot be used

Requires a token with the PROJECT_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
New-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId 'EEFFGGHH'
```

Adds the user EEFFGGHH to the team MMNNOOPP after asking for confirmation

### EXAMPLE 2

```powershell
New-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId (Get-ModrinthUser -Id 'my_user').id -Confirm:$false
```

Adds the user my_user to the team MMNNOOPP without asking for confirmation

## PARAMETERS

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

The ID of the user to add, usernames cannot be used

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

Endpoint : POST /v2/team/{id}/members
Scope    : PROJECT_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Teams/New-ModrinthTeamMember.html)
