---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Threads
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Threads/Get-ModrinthReport.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthReport
---

# Get-ModrinthReport

## SYNOPSIS

Gets one or more Modrinth reports

## SYNTAX

### Open (Default)

```
Get-ModrinthReport [-Count <int>] [<CommonParameters>]
```

### ById

```
Get-ModrinthReport [-Id] <string> [<CommonParameters>]
```

### Multiple

```
Get-ModrinthReport -Ids <string[]> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthReport

## DESCRIPTION

The Get-ModrinthReport cmdlet gets the open reports of the user of the token,
gets a report by its ID, or gets multiple reports at once by their IDs

Requires a token with the REPORT_READ scope

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthReport
```

Returns the open reports of the user of the token

### EXAMPLE 2

```powershell
Get-ModrinthReport -Count 100
```

Returns up to 100 open reports of the user of the token

### EXAMPLE 3

```powershell
Get-ModrinthReport -Id 'RRSSTTUU'
```

Returns the report with the ID RRSSTTUU

### EXAMPLE 4

```powershell
Get-ModrinthReport -Ids 'RRSSTTUU', 'VVWWXXYY'
```

Returns both reports with a single request

## PARAMETERS

### -Count

The maximum number of open reports to return

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Open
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

The ID of the report

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ById
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Ids

The IDs of the reports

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

Endpoint : GET /v2/report
Endpoint : GET /v2/report/{id}
Endpoint : GET /v2/reports
Scope    : REPORT_READ


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Threads/Get-ModrinthReport.html)
