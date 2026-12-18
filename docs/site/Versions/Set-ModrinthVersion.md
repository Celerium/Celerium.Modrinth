---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Versions
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Versions/Set-ModrinthVersion.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: PATCH
PlatyPS schema version: 2024-05-01
title: Set-ModrinthVersion
---

# Set-ModrinthVersion

## SYNOPSIS

Modifies a Modrinth version

## SYNTAX

### __AllParameterSets

```
Set-ModrinthVersion [-Id] <string> [-Name <string>] [-VersionNumber <string>] [-Changelog <string>]
 [-Dependencies <hashtable[]>] [-GameVersions <string[]>] [-VersionType <string>]
 [-Loaders <string[]>] [-Featured <bool>] [-Status <string>] [-RequestedStatus <string>]
 [-PrimaryFile <string[]>] [-FileTypes <hashtable[]>] [-AdditionalProperty <hashtable>] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-LabrinthVersion

## DESCRIPTION

The Set-ModrinthVersion cmdlet modifies the properties of a version

Only the parameters that are used are sent, all other properties of the version are not changed

Requires a token with the VERSION_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
Set-ModrinthVersion -Id 'IIJJKKLL' -Name 'Version 1.0.1' -Changelog 'Fixed a crash'
```

Changes the name & changelog of the version IIJJKKLL after asking for confirmation

### EXAMPLE 2

```powershell
Set-ModrinthVersion -Id 'IIJJKKLL' -PrimaryFile 'sha1', 'aaaabbbbccccddddeeeeffffgggghhhhiiiijjjj' -Featured $true -Confirm:$false
```

Changes the primary file of the version IIJJKKLL & features it without asking for confirmation

## PARAMETERS

### -AdditionalProperty

A hashtable of additional API properties to send, such as properties that do not have a
parameter or properties that must be sent as $null, such as @{ changelog = $null }

The parameters of this function replace properties with the same name

```yaml
Type: System.Collections.Hashtable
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

### -Changelog

The changelog for this version (markdown)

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

A list of specific versions of projects that this version depends on, this replaces all
of the existing dependencies

Each item is a hashtable with a dependency_type (required, optional, incompatible, or embedded)
& a version_id, project_id, and/or file_name, such as
@{ project_id = 'AANobbMI'; dependency_type = 'required' }

```yaml
Type: System.Collections.Hashtable[]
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

### -Featured

Whether the version is featured or not

```yaml
Type: System.Boolean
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

### -FileTypes

A list of file types to edit

Each item is a hashtable with the algorithm & hash of the file and its file_type, such as
@{ algorithm = 'sha1'; hash = 'aaaabbbbccccddddeeeeffffgggghhhhiiiijjjj'; file_type = 'sources-jar' }

Allowed file types:
'required-resource-pack', 'optional-resource-pack', 'sources-jar', 'dev-jar', 'javadoc-jar', 'unknown', 'signature', or $null

```yaml
Type: System.Collections.Hashtable[]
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

### -GameVersions

A list of versions of Minecraft that this version supports, such as 1.20.1

```yaml
Type: System.String[]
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

### -Id

The ID of the version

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

### -Loaders

The mod loaders that this version supports, such as fabric or forge.
In case of resource packs, use minecraft

```yaml
Type: System.String[]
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

### -Name

The name of this version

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

### -PrimaryFile

The hash algorithm & the hash of the new primary file, such as
'sha1', 'aaaabbbbccccddddeeeeffffgggghhhhiiiijjjj'

```yaml
Type: System.String[]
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
  Position: Named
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
  Position: Named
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
  Position: Named
  IsRequired: false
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : PATCH /v2/version/{id}
Scope    : VERSION_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Versions/Set-ModrinthVersion.html)
