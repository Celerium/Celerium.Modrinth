---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Miscellaneous
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Miscellaneous/Get-ModrinthForgeUpdate.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthForgeUpdate
---

# Get-ModrinthForgeUpdate

## SYNOPSIS

Gets the Forge update checker JSON of a Modrinth project

## SYNTAX

### __AllParameterSets

```
Get-ModrinthForgeUpdate [-Id] <string> [-NeoForge <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthForgeUpdate

## DESCRIPTION

The Get-ModrinthForgeUpdate cmdlet gets the automatically generated updates JSON
of a project that is consumed by the Forge update checker

The URL of this JSON can be used as the updateJSONURL in the [[mods]] section of the
mods.toml file of a Forge mod, such as
https://api.modrinth.com/updates/{slug|ID}/forge_updates.json

NeoForge versions are not included by default, use -NeoForge to include them

This endpoint is not part of the versioned API, the request is sent to the root of the API host

A token is not required

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthForgeUpdate -Id 'my_project'
```

Returns the Forge update checker JSON of the project my_project

### EXAMPLE 2

```powershell
'my_project' | Get-ModrinthForgeUpdate -NeoForge include
```

Returns the update checker JSON of the project my_project with both the Forge & NeoForge versions

## PARAMETERS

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

### -NeoForge

Whether to include NeoForge versions.
When omitted only Forge versions are returned

Allowed values:
'only', 'include'

only        - Only NeoForge versions are returned
include     - Both Forge & NeoForge versions are returned

```yaml
Type: System.String
DefaultValue: ''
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : GET /updates/{id|slug}/forge_updates.json


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Miscellaneous/Get-ModrinthForgeUpdate.html)
