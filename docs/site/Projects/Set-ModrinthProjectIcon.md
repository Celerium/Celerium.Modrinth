---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Projects
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Projects/Set-ModrinthProjectIcon.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: PATCH
PlatyPS schema version: 2024-05-01
title: Set-ModrinthProjectIcon
---

# Set-ModrinthProjectIcon

## SYNOPSIS

Changes the icon of a Modrinth project

## SYNTAX

### __AllParameterSets

```
Set-ModrinthProjectIcon [-Id] <string> -Path <string> [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-LabrinthProjectIcon

## DESCRIPTION

The Set-ModrinthProjectIcon cmdlet uploads an image file as the icon of a project

The image extension is read from the file name & must be one of:
png, jpg, jpeg, bmp, gif, webp, svg, svgz, or rgb

Requires a token with the PROJECT_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
Set-ModrinthProjectIcon -Id 'my_project' -Path .\icon.png
```

Uploads icon.png as the icon of the project my_project after asking for confirmation

### EXAMPLE 2

```powershell
Set-ModrinthProjectIcon -Id 'my_project' -Path .\icon.webp -Confirm:$false
```

Uploads icon.webp as the icon of the project my_project without asking for confirmation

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
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Path

The path of the image file to upload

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

Endpoint : PATCH /v2/project/{id|slug}/icon
Scope    : PROJECT_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Projects/Set-ModrinthProjectIcon.html)
