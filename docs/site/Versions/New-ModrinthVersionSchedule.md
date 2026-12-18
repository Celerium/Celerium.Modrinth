---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Versions
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Versions/New-ModrinthVersionSchedule.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ModrinthVersionSchedule
---

# New-ModrinthVersionSchedule

## SYNOPSIS

Schedules the release of a Modrinth version

## SYNTAX

### __AllParameterSets

```
New-ModrinthVersionSchedule [-Id] <string> -Time <datetime> -RequestedStatus <string> [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - New-LabrinthVersionSchedule

## DESCRIPTION

The New-ModrinthVersionSchedule cmdlet schedules a version to change to the
requested status at a specific time

Requires a token with the VERSION_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
New-ModrinthVersionSchedule -Id 'IIJJKKLL' -Time (Get-Date).AddDays(1) -RequestedStatus listed
```

Schedules the version IIJJKKLL to be listed in one day after asking for confirmation

### EXAMPLE 2

```powershell
New-ModrinthVersionSchedule -Id 'IIJJKKLL' -Time '2030-01-01T12:00:00Z' -RequestedStatus unlisted -Confirm:$false
```

Schedules the version IIJJKKLL to be unlisted at the defined time without asking for confirmation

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

### -Id

The ID of the version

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

### -RequestedStatus

The requested status when scheduling the version for release

The API documentation shares this list with the project schedule (approved, archived,
unlisted, private, & draft), the version status listed is also allowed because the
API validates this value as a version status

Allowed values:
'listed', 'approved', 'archived', 'unlisted', 'private', 'draft'

```yaml
Type: System.String
DefaultValue: ''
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

### -Time

The date & time when the requested status is applied

The time is converted to UTC & sent in the ISO 8601 format

```yaml
Type: System.DateTime
DefaultValue: ''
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

Endpoint : POST /v2/version/{id}/schedule
Scope    : VERSION_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Versions/New-ModrinthVersionSchedule.html)
