---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Projects
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Projects/New-ModrinthProject.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ModrinthProject
---

# New-ModrinthProject

## SYNOPSIS

Creates a new Modrinth project

## SYNTAX

### __AllParameterSets

```
New-ModrinthProject [-Slug] <string> [-Title] <string> [-Description] <string> [-Body] <string>
 [-Categories] <string[]> [[-AdditionalCategories] <string[]>] [-ClientSide] <string>
 [-ServerSide] <string> [-ProjectType] <string> [-LicenseId] <string> [[-LicenseUrl] <string>]
 [[-IssuesUrl] <string>] [[-SourceUrl] <string>] [[-WikiUrl] <string>] [[-DiscordUrl] <string>]
 [[-DonationUrls] <hashtable[]>] [[-Status] <string>] [[-RequestedStatus] <string>]
 [[-IconPath] <string>] [[-AdditionalProperty] <hashtable>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - New-LabrinthProject

## DESCRIPTION

The New-ModrinthProject cmdlet creates a project & optionally uploads its icon

The request is a multipart request with a JSON data part & an optional icon part

The project is always created as a draft (is_draft = true) without initial versions
(initial_versions = an empty list), as the API documentation recommends.
Upload versions with
New-ModrinthVersion & gallery images with New-ModrinthGalleryImage after the project is created,
then submit the project for review by changing its requested status

Requires a token with the PROJECT_CREATE scope

## EXAMPLES

### EXAMPLE 1

```powershell
New-ModrinthProject -Slug 'my_project' -Title 'My Project' -Description 'A short description' -Body 'A long description' -Categories 'technology' -ClientSide required -ServerSide optional -ProjectType mod -LicenseId 'MIT'
```

Creates the draft project my_project after asking for confirmation

### EXAMPLE 2

```powershell
New-ModrinthProject -Slug 'my_pack' -Title 'My Pack' -Description 'A modpack' -Body 'A long description' -Categories 'adventure' -ClientSide required -ServerSide required -ProjectType modpack -LicenseId 'LGPL-3.0-or-later' -IconPath .\icon.png -Confirm:$false
```

Creates the draft modpack my_pack with an icon without asking for confirmation

## PARAMETERS

### -AdditionalCategories

A list of additional categories that the project also has.
These are supplementary
to the featured categories & do not include them again

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 5
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -AdditionalProperty

A hashtable of additional properties to send in the JSON data part, such as the deprecated
is_draft, initial_versions, or gallery_items properties

The parameters of this function replace properties with the same name

```yaml
Type: System.Collections.Hashtable
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 19
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Body

A long form description of the project (markdown)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 3
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Categories

A list of the featured categories that the project has

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 4
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ClientSide

The client side support of the project

Allowed values:
'required', 'optional', 'unsupported'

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

### -Description

A short sentence summarizing the project, no more than a sentence or two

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

### -DiscordUrl

An optional invite link to the project's discord

```yaml
Type: System.String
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

### -DonationUrls

A list of donation links for the project

Each item is a hashtable with the id, platform, & url of the donation link, such as
@{ id = 'patreon'; platform = 'Patreon'; url = 'https://www.patreon.com/my_user' }

```yaml
Type: System.Collections.Hashtable[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 15
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -IconPath

The path of an image file to upload as the icon of the project

The image extension must be one of: png, jpg, jpeg, bmp, gif, webp, svg, svgz, or rgb

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 18
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -IssuesUrl

An optional link to where to submit bugs or issues with the project

```yaml
Type: System.String
DefaultValue: ''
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

### -LicenseId

The SPDX license ID of the project, such as LGPL-3.0-or-later

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 9
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -LicenseUrl

The URL to the license of the project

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

### -ProjectType

The project type of the project

Allowed values:
'mod', 'modpack'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 8
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -RequestedStatus

The requested status when submitting for review or scheduling the project for release.
The approved status refers to "Public" visibility

Allowed values:
'approved', 'archived', 'unlisted', 'private', 'draft'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 17
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ServerSide

The server side support of the project

Allowed values:
'required', 'optional', 'unsupported'

```yaml
Type: System.String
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

### -Slug

The slug of the project, used for vanity URLs

3 to 64 characters: letters, numbers, & the characters !@$()`.+,"-'_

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

### -SourceUrl

An optional link to the source code of the project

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

### -Status

The status of the project

Allowed values:
'approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 16
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Title

The title or name of the project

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

### -WikiUrl

An optional link to the project's wiki page or other relevant information

```yaml
Type: System.String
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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : POST /v2/project
Scope    : PROJECT_CREATE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Projects/New-ModrinthProject.html)
