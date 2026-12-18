---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Versions
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Versions/New-ModrinthVersionFile.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ModrinthVersionFile
---

# New-ModrinthVersionFile

## SYNOPSIS

Adds files to a Modrinth version

## SYNTAX

### __AllParameterSets

```
New-ModrinthVersionFile [-Id] <string> -FilePath <string[]> [-FileTypes <hashtable>] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - New-LabrinthVersionFile

## DESCRIPTION

The New-ModrinthVersionFile cmdlet uploads one or more files to an existing version

The request is a multipart request with a JSON data part & one part for each file.
The part names (file0, file1, ...) are created automatically

The API accepts .mrpack & .jar files

Requires a token with the VERSION_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
New-ModrinthVersionFile -Id 'IIJJKKLL' -FilePath .\MyMod-1.0.0-sources.jar -FileTypes @{ 'MyMod-1.0.0-sources.jar' = 'sources-jar' }
```

Uploads a sources jar to the version IIJJKKLL after asking for confirmation

### EXAMPLE 2

```powershell
New-ModrinthVersionFile -Id 'IIJJKKLL' -FilePath .\MyMod-1.0.0-dev.jar, .\MyMod-1.0.0-javadoc.jar -Confirm:$false
```

Uploads two files to the version IIJJKKLL without asking for confirmation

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

### -FilePath

The paths of the files to upload

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FileTypes

A hashtable that maps the file name of an uploaded file to its file type, such as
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

Endpoint : POST /v2/version/{id}/file
Scope    : VERSION_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Versions/New-ModrinthVersionFile.html)
