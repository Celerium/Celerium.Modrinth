---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Users
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Users/Set-ModrinthUserIcon.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: PATCH
PlatyPS schema version: 2024-05-01
title: Set-ModrinthUserIcon
---

# Set-ModrinthUserIcon

## SYNOPSIS

Changes the avatar of a Modrinth user

## SYNTAX

### __AllParameterSets

```
Set-ModrinthUserIcon [-Id] <string> -Path <string> [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-LabrinthUserIcon

## DESCRIPTION

The Set-ModrinthUserIcon cmdlet uploads an image file as the avatar (icon) of a user

The image extension is read from the file name & must be one of:
png, jpg, jpeg, bmp, gif, webp, svg, svgz, or rgb

The new avatar may be up to 2MiB in size

Requires a token with the USER_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
Set-ModrinthUserIcon -Id 'my_user' -Path .\avatar.png
```

Uploads avatar.png as the avatar of the user my_user after asking for confirmation

### EXAMPLE 2

```powershell
Set-ModrinthUserIcon -Id 'my_user' -Path .\avatar.webp -Confirm:$false
```

Uploads avatar.webp as the avatar of the user my_user without asking for confirmation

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

The ID or username of the user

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

Endpoint : PATCH /v2/user/{id|username}/icon
Scope    : USER_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Users/Set-ModrinthUserIcon.html)
