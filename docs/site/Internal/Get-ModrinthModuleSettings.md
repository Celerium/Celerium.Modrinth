---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Internal/Get-ModrinthModuleSettings.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthModuleSettings
---

# Get-ModrinthModuleSettings

## SYNOPSIS

Gets the saved Modrinth configuration settings

## SYNTAX

### __AllParameterSets

```
Get-ModrinthModuleSettings [[-ModrinthConfigPath] <string>] [[-ModrinthConfigFile] <string>]
 [-OpenConfigFile] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthModuleSettings

## DESCRIPTION

The Get-ModrinthModuleSettings cmdlet gets the saved Modrinth configuration settings
from the local system

The token is returned as it is stored in the file (encrypted on Windows, empty on Linux & macOS)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthModuleSettings
```

Gets the contents of the configuration file that was created with Export-ModrinthModuleSettings

### EXAMPLE 2

```powershell
Get-ModrinthModuleSettings -ModrinthConfigPath C:\Celerium.Modrinth -ModrinthConfigFile MyConfig.psd1 -OpenConfigFile
```

Opens the configuration file C:\Celerium.Modrinth\MyConfig.psd1 in the default editor

## PARAMETERS

### -ModrinthConfigFile

Define the name of the Modrinth configuration file

By default the configuration file is named:
    config.psd1

```yaml
Type: System.String
DefaultValue: config.psd1
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ModrinthConfigPath

Define the location of the Modrinth configuration file

By default the configuration file is stored in the following location:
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

### -OpenConfigFile

Opens the Modrinth configuration file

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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : N/A (reads a local file, no API request is made)


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Internal/Get-ModrinthModuleSettings.html)
