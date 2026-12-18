---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Versions
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Versions/Get-ModrinthVersion.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthVersion
---

# Get-ModrinthVersion

## SYNOPSIS

Gets one or more Modrinth versions

## SYNTAX

### ById (Default)

```
Get-ModrinthVersion [-Id] <string> [<CommonParameters>]
```

### Multiple

```
Get-ModrinthVersion -Ids <string[]> [<CommonParameters>]
```

### ByProjectVersion

```
Get-ModrinthVersion -ProjectId <string> -VersionNumber <string> [<CommonParameters>]
```

### ByProject

```
Get-ModrinthVersion -ProjectId <string> [-Loaders <string[]>] [-GameVersions <string[]>]
 [-Featured <bool>] [-IncludeChangelog <bool>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthVersion

## DESCRIPTION

The Get-ModrinthVersion cmdlet gets a version by its ID, gets multiple versions at once
by their IDs, lists the versions of a project, or gets a version of a project by its
ID or version number

When a version number matches multiple versions of a project, only the oldest
matching version is returned

A token is not required, but it is sent when it is set so that
private & draft versions that the token can access are returned

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthVersion -Id 'IIJJKKLL'
```

Returns the version with the ID IIJJKKLL

### EXAMPLE 2

```powershell
Get-ModrinthVersion -Ids 'IIJJKKLL', 'MMNNOOPP'
```

Returns both versions with a single request

### EXAMPLE 3

```powershell
Get-ModrinthVersion -ProjectId 'sodium' -Loaders 'fabric' -GameVersions '1.20.1' -IncludeChangelog $false
```

Returns the Fabric versions of the project sodium for Minecraft 1.20.1 without their changelogs

### EXAMPLE 4

```powershell
Get-ModrinthVersion -ProjectId 'sodium' -VersionNumber 'mc1.20.1-0.5.3'
```

Returns the version of the project sodium with the version number mc1.20.1-0.5.3

## PARAMETERS

### -Featured

Filters for featured ($true) or non-featured ($false) versions only

```yaml
Type: System.Boolean
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByProject
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -GameVersions

The game versions to filter for, such as 1.20.1

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByProject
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

The ID of the version

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ById
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Ids

The IDs of the versions

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Multiple
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -IncludeChangelog

Includes the changelog of each version in the response

The API includes the changelog by default, $false is highly recommended
unless the changelog of every version is needed

```yaml
Type: System.Boolean
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByProject
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Loaders

The types of loaders to filter for, such as fabric

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByProject
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ProjectId

The ID or slug of the project

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByProjectVersion
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: ByProject
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -VersionNumber

The version ID or version number

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByProjectVersion
  Position: Named
  IsRequired: true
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

Endpoint : GET /v2/version/{id}
Endpoint : GET /v2/versions
Endpoint : GET /v2/project/{id|slug}/version
Endpoint : GET /v2/project/{id|slug}/version/{id|number}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Versions/Get-ModrinthVersion.html)
