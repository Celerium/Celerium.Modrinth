---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Internal/Remove-ModrinthAPIKey.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ModrinthAPIKey
---

# Remove-ModrinthAPIKey

## SYNOPSIS

Removes the Modrinth token from memory

## SYNTAX

### __AllParameterSets

```
Remove-ModrinthAPIKey [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Remove-LabrinthAPIKey

## DESCRIPTION

The Remove-ModrinthAPIKey cmdlet removes the Modrinth token that was
defined by Add-ModrinthAPIKey from memory

The token itself is not revoked, revoke a token in the Modrinth settings

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ModrinthAPIKey
```

Removes the Modrinth token from memory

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

Endpoint : N/A (removes the token from memory, no API request is made)


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Internal/Remove-ModrinthAPIKey.html)
