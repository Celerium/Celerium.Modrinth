---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Internal/Export-ModrinthModuleSettings.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: PUT
PlatyPS schema version: 2024-05-01
title: Export-ModrinthModuleSettings
---

# Export-ModrinthModuleSettings

## SYNOPSIS

Exports the Modrinth base URI, token, & JSON configuration information to file

## SYNTAX

### __AllParameterSets

```
Export-ModrinthModuleSettings [[-ModrinthConfigPath] <string>] [[-ModrinthConfigFile] <string>]
 [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Export-LabrinthModuleSettings

## DESCRIPTION

The Export-ModrinthModuleSettings cmdlet exports the Modrinth base URI, token,
& JSON configuration information to file

On Windows the token is encrypted with the Windows Data Protection API (DPAPI), so it can
only be decrypted by the same Windows account on the same computer

On Linux & macOS a SecureString is NOT encrypted, so the token is never written to the file.
Use the MODRINTH_API_KEY environment variable or a secret store, such as
Microsoft.PowerShell.SecretManagement, to provide the token instead

## EXAMPLES

### EXAMPLE 1

```powershell
Export-ModrinthModuleSettings
```

Validates that the base URI & JSON depth are set then exports their values (& the
encrypted token on Windows) to the current user's Modrinth configuration file

### EXAMPLE 2

```powershell
Export-ModrinthModuleSettings -ModrinthConfigPath C:\Celerium.Modrinth -ModrinthConfigFile MyConfig.psd1
```

Exports the settings to C:\Celerium.Modrinth\MyConfig.psd1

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

Define the location to store the Modrinth configuration file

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

Endpoint : N/A (writes a local file, no API request is made)


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Internal/Export-ModrinthModuleSettings.html)
