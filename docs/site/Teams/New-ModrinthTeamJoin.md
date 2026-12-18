---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Teams
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Teams/New-ModrinthTeamJoin.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ModrinthTeamJoin
---

# New-ModrinthTeamJoin

## SYNOPSIS

Joins a Modrinth team

## SYNTAX

### __AllParameterSets

```
New-ModrinthTeamJoin [-TeamId] <string> [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - New-LabrinthTeamJoin

## DESCRIPTION

The New-ModrinthTeamJoin cmdlet accepts the pending invite of the user of the token to a team

Requires a token with the PROJECT_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
New-ModrinthTeamJoin -TeamId 'MMNNOOPP'
```

Accepts the invite to the team MMNNOOPP after asking for confirmation

### EXAMPLE 2

```powershell
(Get-ModrinthProject -Id 'my_project').team | New-ModrinthTeamJoin -Confirm:$false
```

Accepts the invite to the team of the project my_project without asking for confirmation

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
  ValueFromPipeline: true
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

Endpoint : POST /v2/team/{id}/join
Scope    : PROJECT_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Teams/New-ModrinthTeamJoin.html)
