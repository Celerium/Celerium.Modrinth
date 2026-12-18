---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Internal/Import-ModrinthModuleSettings.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Import-ModrinthModuleSettings
---

# Import-ModrinthModuleSettings

## SYNOPSIS

Imports the Modrinth base URI, token, & JSON configuration information to the current session

## SYNTAX

### __AllParameterSets

```
Import-ModrinthModuleSettings [[-ModrinthConfigPath] <string>] [[-ModrinthConfigFile] <string>]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Import-LabrinthModuleSettings

## DESCRIPTION

The Import-ModrinthModuleSettings cmdlet imports the Modrinth base URI, token, & JSON configuration
information stored in the Modrinth configuration file to the current session

The MODRINTH_BASE_URI & MODRINTH_API_KEY environment variables are also supported and take
precedence over the values stored in the configuration file

When no base URI is found the default base URI (https://api.modrinth.com/v2) is used

The cmdlet also sets the uniquely identifying User-Agent header that the Modrinth API requires

This cmdlet runs automatically when the module is imported

## EXAMPLES

### EXAMPLE 1

```powershell
Import-ModrinthModuleSettings
```

Imports the settings from the default configuration file & the environment variables

### EXAMPLE 2

```powershell
Import-ModrinthModuleSettings -ModrinthConfigPath C:\Celerium.Modrinth -ModrinthConfigFile MyConfig.psd1
```

Imports the settings from C:\Celerium.Modrinth\MyConfig.psd1 & the environment variables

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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : N/A (reads a local file & environment variables, no API request is made)


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Internal/Import-ModrinthModuleSettings.html)
