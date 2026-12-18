---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Internal/ConvertTo-ModrinthApiParameter.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: ConvertTo-ModrinthApiParameter
---

# ConvertTo-ModrinthApiParameter

## SYNOPSIS

Converts the bound parameters of a function into API parameters

## SYNTAX

### __AllParameterSets

```
ConvertTo-ModrinthApiParameter [-BoundParameter] <IDictionary> [-Include] <string[]>
 [[-NameMap] <hashtable>] [[-InputObject] <IDictionary>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - ConvertTo-LabrinthApiParameter

## DESCRIPTION

The ConvertTo-ModrinthApiParameter cmdlet converts the bound parameters of a
public function into a hashtable that uses the parameter names of the Modrinth API

Only the parameters listed in -Include are converted, so path parameters & switches
are never sent by mistake.
A parameter that was not bound is not added, which keeps an
omitted parameter different from an explicit $null, $false, 0, or empty array

PascalCase parameter names are converted to the snake_case names of the API,
such as GameVersions = game_versions, unless the name is defined in -NameMap

This is an internal helper function that is used by the public functions

## EXAMPLES

### EXAMPLE 1

```powershell
ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'GameVersions', 'Loaders'
```

Returns @{ game_versions = ...; loaders = ...
} for the parameters that were bound

### EXAMPLE 2

```powershell
ConvertTo-ModrinthApiParameter -BoundParameter @{ NeoForge = 'only' } -Include 'NeoForge' -NameMap @{ NeoForge = 'neoforge' }
```

Returns @{ neoforge = 'only' }

## PARAMETERS

### -BoundParameter

The $PSBoundParameters hashtable of the calling function

```yaml
Type: System.Collections.IDictionary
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

### -Include

The names of the parameters to convert

```yaml
Type: System.String[]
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

### -InputObject

An optional hashtable of API parameters that the converted parameters are added to

Converted parameters replace values with the same name

```yaml
Type: System.Collections.IDictionary
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 3
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -NameMap

Hashtable that maps a PowerShell parameter name to an API parameter name

```yaml
Type: System.Collections.Hashtable
DefaultValue: '@{}'
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 2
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

### System.Collections.Hashtable

{{ Fill in the Description }}

## NOTES

Endpoint : N/A (internal helper, no API request is made)


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Internal/ConvertTo-ModrinthApiParameter.html)
