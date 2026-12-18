---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Projects
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Projects/New-ModrinthProjectFollow.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ModrinthProjectFollow
---

# New-ModrinthProjectFollow

## SYNOPSIS

Follows a Modrinth project

## SYNTAX

### __AllParameterSets

```
New-ModrinthProjectFollow [-Id] <string> [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - New-LabrinthProjectFollow

## DESCRIPTION

The New-ModrinthProjectFollow cmdlet follows a project as the user of the token

Requires a token with the USER_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
New-ModrinthProjectFollow -Id 'sodium'
```

Follows the project sodium after asking for confirmation

### EXAMPLE 2

```powershell
'sodium', 'lithium' | New-ModrinthProjectFollow -Confirm:$false
```

Follows the projects sodium & lithium without asking for confirmation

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

The ID or slug of the project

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

Endpoint : POST /v2/project/{id|slug}/follow
Scope    : USER_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Projects/New-ModrinthProjectFollow.html)
