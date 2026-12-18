---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Teams
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Teams/Remove-ModrinthTeamMember.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ModrinthTeamMember
---

# Remove-ModrinthTeamMember

## SYNOPSIS

Removes a member from a Modrinth team

## SYNTAX

### __AllParameterSets

```
Remove-ModrinthTeamMember [-TeamId] <string> [-UserId] <string> [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Remove-LabrinthTeamMember

## DESCRIPTION

The Remove-ModrinthTeamMember cmdlet removes a member from a team

Requires a token with the PROJECT_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId 'my_user'
```

Removes the user my_user from the team MMNNOOPP after asking for confirmation

### EXAMPLE 2

```powershell
Remove-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId 'EEFFGGHH' -Confirm:$false
```

Removes the user EEFFGGHH from the team MMNNOOPP without asking for confirmation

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

Endpoint : DELETE /v2/team/{id}/members/{id|username}
Scope    : PROJECT_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Teams/Remove-ModrinthTeamMember.html)
