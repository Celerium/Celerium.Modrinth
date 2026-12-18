---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Projects
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthProject.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthProject
---

# Get-ModrinthProject

## SYNOPSIS

Gets one or more Modrinth projects

## SYNTAX

### ById (Default)

```
Get-ModrinthProject [-Id] <string> [<CommonParameters>]
```

### Multiple

```
Get-ModrinthProject -Ids <string[]> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthProject

## DESCRIPTION

The Get-ModrinthProject cmdlet gets a project by its ID or slug, or
gets multiple projects at once by their IDs and/or slugs

A token is not required, but it is sent when it is set so that
private & draft projects that the token can access are returned

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthProject -Id 'sodium'
```

Returns the project with the slug sodium

### EXAMPLE 2

```powershell
'sodium', 'lithium' | Get-ModrinthProject
```

Returns the projects with the slugs sodium & lithium, one request is made for each project

### EXAMPLE 3

```powershell
Get-ModrinthProject -Ids 'sodium', 'AANobbMI'
```

Returns both projects with a single request

## PARAMETERS

### -Id

The ID or slug of the project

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

The IDs and/or slugs of the projects

Projects that are not found are left out of the results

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

Endpoint : GET /v2/project/{id|slug}
Endpoint : GET /v2/projects


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthProject.html)
