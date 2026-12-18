---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Versions
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Versions/New-ModrinthVersion.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ModrinthVersion
---

# New-ModrinthVersion

## SYNOPSIS

Creates a new version of a Modrinth project

## SYNTAX

### __AllParameterSets

```
New-ModrinthVersion [-ProjectId] <string> [-Name] <string> [-VersionNumber] <string>
 [[-Changelog] <string>] [[-Dependencies] <hashtable[]>] [-GameVersions] <string[]>
 [-VersionType] <string> [-Loaders] <string[]> [[-Status] <string>] [[-RequestedStatus] <string>]
 [[-Environment] <string>] [[-FilePath] <string[]>] [[-PrimaryFile] <string>]
 [[-FileTypes] <hashtable>] [[-AdditionalProperty] <hashtable>] [-Featured] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - New-LabrinthVersion

## DESCRIPTION

The New-ModrinthVersion cmdlet creates a version on an existing project & uploads its files

The request is a multipart request with a JSON data part & one part for each file.
The part names (file0, file1, ...) are created automatically & listed in file_parts

There must be at least one file, unless the status of the new version is draft.
The API accepts .mrpack, .jar, .zip, & .litemod files

Requires a token with the VERSION_CREATE scope

## EXAMPLES

### EXAMPLE 1

```powershell
New-ModrinthVersion -ProjectId 'AABBCCDD' -Name 'Version 1.0.0' -VersionNumber '1.0.0' -GameVersions '1.20.1' -VersionType release -Loaders 'fabric' -FilePath .\MyMod-1.0.0.jar
```

Creates version 1.0.0 of the project AABBCCDD & uploads MyMod-1.0.0.jar after asking for confirmation

### EXAMPLE 2

```powershell
New-ModrinthVersion -ProjectId 'AABBCCDD' -Name '1.1.0' -VersionNumber '1.1.0' -GameVersions '1.20.1', '1.20.4' -VersionType beta -Loaders 'fabric', 'quilt' -Dependencies @{ project_id = 'P7dR8mSH'; dependency_type = 'required' } -FilePath .\MyMod-1.1.0.jar, .\MyMod-1.1.0-sources.jar -FileTypes @{ 'MyMod-1.1.0-sources.jar' = 'sources-jar' }
```

Creates a beta version with a required dependency, a primary file, & a sources jar

## PARAMETERS

### -AdditionalProperty

A hashtable of additional properties to send in the JSON data part

The parameters of this function replace properties with the same name

```yaml
Type: System.Collections.Hashtable
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 14
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Changelog

The changelog for this version (markdown)

```yaml
Type: System.String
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

### -Dependencies

A list of specific versions of projects that this version depends on

Each item is a hashtable with a dependency_type (required, optional, incompatible, or embedded)
& a version_id, project_id, and/or file_name, such as
@{ project_id = 'AANobbMI'; dependency_type = 'required' }

By default an empty list is sent

```yaml
Type: System.Collections.Hashtable[]
DefaultValue: '@()'
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 4
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Environment

The environment the version supports

Allowed values:
'client_and_server', 'client_only', 'client_only_server_optional', 'singleplayer_only', 'server_only',
'server_only_client_optional', 'dedicated_server_only', 'client_or_server', 'client_or_server_prefers_both'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 10
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Featured

Marks the version as featured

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

### -FilePath

The paths of the files to upload

```yaml
Type: System.String[]
DefaultValue: '@()'
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 11
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FileTypes

A hashtable that maps the file name of an additional file to its file type, such as
@{ 'MyMod-1.0.0-sources.jar' = 'sources-jar' }

Allowed file types:
'required-resource-pack', 'optional-resource-pack', 'sources-jar', 'dev-jar', 'javadoc-jar', 'unknown', 'signature'

```yaml
Type: System.Collections.Hashtable
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 13
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -GameVersions

A list of versions of Minecraft that this version supports, such as 1.20.1

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 5
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Loaders

The mod loaders that this version supports, such as fabric or forge

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 7
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Name

The name of this version

```yaml
Type: System.String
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

### -PrimaryFile

The file name or path of the primary file, which must be one of the -FilePath files

By default the first file is the primary file

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 12
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ProjectId

The ID of the project this version is for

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

### -RequestedStatus

The requested status of the version

Allowed values:
'listed', 'archived', 'draft', 'unlisted'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 9
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Status

The status of the version

Allowed values:
'listed', 'archived', 'draft', 'unlisted', 'scheduled', 'unknown'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 8
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -VersionNumber

The version number.
Ideally will follow semantic versioning

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 2
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -VersionType

The release channel for this version

Allowed values:
'release', 'beta', 'alpha'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 6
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

Endpoint : POST /v2/version
Scope    : VERSION_CREATE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Versions/New-ModrinthVersion.html)
