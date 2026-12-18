---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Internal/Remove-ModrinthModuleSettings.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ModrinthModuleSettings
---

# Remove-ModrinthModuleSettings

## SYNOPSIS

Removes the stored Modrinth configuration folder

## SYNTAX

### __AllParameterSets

```
Remove-ModrinthModuleSettings [[-ModrinthConfigPath] <string>] [-AndVariables] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Remove-LabrinthModuleSettings

## DESCRIPTION

The Remove-ModrinthModuleSettings cmdlet removes the Modrinth configuration folder and its files

The cmdlet can also remove the token & base URI from memory

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ModrinthModuleSettings
```

Removes the default configuration folder when it exists

### EXAMPLE 2

```powershell
Remove-ModrinthModuleSettings -ModrinthConfigPath C:\Celerium.Modrinth -AndVariables
```

Removes the C:\Celerium.Modrinth configuration folder & the token & base URI from memory

## PARAMETERS

### -AndVariables

Also removes the token & base URI from memory

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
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

### -ModrinthConfigPath

Define the location of the Modrinth configuration folder

By default the configuration folder is located at:
    $HOME\Celerium.Modrinth (Windows) or $HOME/.Celerium.Modrinth (Linux & macOS)

```yaml
Type: System.String
DefaultValue: $(Join-Path -Path $HOME -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') { 'Celerium.Modrinth' } else { '.Celerium.Modrinth' }))
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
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

Endpoint : N/A (removes a local folder, no API request is made)


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Internal/Remove-ModrinthModuleSettings.html)
