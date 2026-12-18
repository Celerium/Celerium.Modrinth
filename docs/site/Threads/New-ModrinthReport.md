---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Threads
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Threads/New-ModrinthReport.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ModrinthReport
---

# New-ModrinthReport

## SYNOPSIS

Reports a Modrinth project, user, or version

## SYNTAX

### __AllParameterSets

```
New-ModrinthReport [-ReportType] <string> [-ItemId] <string> [-ItemType] <string> [-Body] <string>
 [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - New-LabrinthReport

## DESCRIPTION

The New-ModrinthReport cmdlet brings a project, user, or version to the
attention of the moderators by reporting it

The valid report types are returned by the GET /v2/tag/report_type endpoint

Requires a token with the REPORT_CREATE scope

## EXAMPLES

### EXAMPLE 1

```powershell
New-ModrinthReport -ReportType 'copyright' -ItemId 'EEFFGGHH' -ItemType project -Body 'This is a reupload of my mod, AABBCCDD!'
```

Reports the project EEFFGGHH for copyright after asking for confirmation & returns the report

## PARAMETERS

### -Body

The extended explanation of the report (markdown)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 3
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

### -ItemId

The ID of the item (project, version, or user) being reported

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

### -ItemType

The type of the item being reported

Allowed values:
'project', 'user', 'version'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 2
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ReportType

The type of the report being sent, such as copyright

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

Endpoint : POST /v2/report
Scope    : REPORT_CREATE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Threads/New-ModrinthReport.html)
