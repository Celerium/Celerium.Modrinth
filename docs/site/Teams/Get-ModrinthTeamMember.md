---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Teams
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Teams/Get-ModrinthTeamMember.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthTeamMember
---

# Get-ModrinthTeamMember

## SYNOPSIS

Gets the members of one or more Modrinth teams

## SYNTAX

### ByProject (Default)

```
Get-ModrinthTeamMember [-ProjectId] <string> [<CommonParameters>]
```

### ByTeam

```
Get-ModrinthTeamMember -TeamId <string> [<CommonParameters>]
```

### Multiple

```
Get-ModrinthTeamMember -TeamIds <string[]> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthTeamMember

## DESCRIPTION

The Get-ModrinthTeamMember cmdlet gets the team members of a project, the members
of a team by the team ID, or the members of multiple teams at once

The ByProject & Multiple parameter sets do not require a token, but it is sent when it is set
so that the members that the token can access are returned

The ByTeam parameter set requires a token with the PROJECT_READ scope

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthTeamMember -ProjectId 'sodium'
```

Returns the team members of the project sodium

### EXAMPLE 2

```powershell
'sodium', 'lithium' | Get-ModrinthTeamMember
```

Returns the team members of both projects, one request is made for each project

### EXAMPLE 3

```powershell
Get-ModrinthTeamMember -TeamId 'MMNNOOPP'
```

Returns the members of the team MMNNOOPP

### EXAMPLE 4

```powershell
Get-ModrinthTeamMember -TeamIds 'MMNNOOPP', 'QQRRSSTT'
```

Returns the members of both teams with a single request

## PARAMETERS

### -ProjectId

The ID or slug of the project

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByProject
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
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
- Name: ByTeam
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -TeamIds

The IDs of the teams

An array of team members is returned for each team

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Multiple
  Position: Named
  IsRequired: true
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

Endpoint : GET /v2/project/{id|slug}/members
Endpoint : GET /v2/team/{id}/members
Endpoint : GET /v2/teams
Scope    : PROJECT_READ


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Teams/Get-ModrinthTeamMember.html)
