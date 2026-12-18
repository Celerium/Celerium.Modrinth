---
document type: module
Help Version: 1.0.0.0
HelpInfoUri: 
Locale: en-US
Module Guid: c12c936f-8145-44d0-9ab8-dc1d9893543b
Module Name: Celerium.Modrinth
PlatyPS schema version: 2024-05-01
title: Celerium.Modrinth Module
parent: Home
---

# Celerium.Modrinth Module

## Description

This module provides a PowerShell wrapper for the Modrinth (Labrinth) REST API v2, which hosts Minecraft mods, modpacks, resource packs, shaders, & plugins. Every documented endpoint has a function: GET = Get-Modrinth*, POST = New-Modrinth*, PATCH\PUT = Set-Modrinth*, DELETE = Remove-Modrinth*, & every function has a Labrinth alias (Get-Labrinth*). Write functions support -WhatIf & -Confirm. Works on Windows PowerShell 5.1 & PowerShell 7+ on Windows, Linux, & macOS

## Celerium.Modrinth

### [Add-ModrinthAPIKey](site/Internal/Add-ModrinthAPIKey.md)

Sets the token used to authenticate API calls

### [Add-ModrinthBaseURI](site/Internal/Add-ModrinthBaseURI.md)

Sets the base URI for the Modrinth API connection

### [ConvertTo-ModrinthApiParameter](site/Internal/ConvertTo-ModrinthApiParameter.md)

Converts the bound parameters of a function into API parameters

### [ConvertTo-ModrinthMultipartBody](site/Internal/ConvertTo-ModrinthMultipartBody.md)

Creates a multipart/form-data request body

### [ConvertTo-ModrinthQueryString](site/Internal/ConvertTo-ModrinthQueryString.md)

Converts query parameters into a url encoded query string

### [Export-ModrinthModuleSettings](site/Internal/Export-ModrinthModuleSettings.md)

Exports the Modrinth base URI, token, & JSON configuration information to file

### [Get-ModrinthApiInformation](site/Miscellaneous/Get-ModrinthApiInformation.md)

Gets information about the Modrinth API

### [Get-ModrinthAPIKey](site/Internal/Get-ModrinthAPIKey.md)

Gets the Modrinth token

### [Get-ModrinthBaseURI](site/Internal/Get-ModrinthBaseURI.md)

Shows the Modrinth base URI

### [Get-ModrinthForgeUpdate](site/Miscellaneous/Get-ModrinthForgeUpdate.md)

Gets the Forge update checker JSON of a Modrinth project

### [Get-ModrinthImageFile](site/Internal/Get-ModrinthImageFile.md)

Reads an image file that is uploaded to the Modrinth API

### [Get-ModrinthModuleSettings](site/Internal/Get-ModrinthModuleSettings.md)

Gets the saved Modrinth configuration settings

### [Get-ModrinthNotification](site/Notifications/Get-ModrinthNotification.md)

Gets one or more Modrinth notifications

### [Get-ModrinthOAuthAuthorizationUri](site/OAuth/Get-ModrinthOAuthAuthorizationUri.md)

Builds the Modrinth OAuth authorization URL

### [Get-ModrinthProject](site/Projects/Get-ModrinthProject.md)

Gets one or more Modrinth projects

### [Get-ModrinthProjectDependency](site/Projects/Get-ModrinthProjectDependency.md)

Gets all of the dependencies of a Modrinth project

### [Get-ModrinthProjectValidity](site/Projects/Get-ModrinthProjectValidity.md)

Checks if a Modrinth project ID or slug is valid

### [Get-ModrinthRandomProject](site/Projects/Get-ModrinthRandomProject.md)

Gets random Modrinth projects

### [Get-ModrinthReport](site/Threads/Get-ModrinthReport.md)

Gets one or more Modrinth reports

### [Get-ModrinthSearch](site/Projects/Get-ModrinthSearch.md)

Searches for Modrinth projects

### [Get-ModrinthStatistic](site/Miscellaneous/Get-ModrinthStatistic.md)

Gets statistics about Modrinth

### [Get-ModrinthTagCategory](site/Tags/Get-ModrinthTagCategory.md)

Gets the Modrinth categories

### [Get-ModrinthTagDonationPlatform](site/Tags/Get-ModrinthTagDonationPlatform.md)

Gets the Modrinth donation platforms

### [Get-ModrinthTagGameVersion](site/Tags/Get-ModrinthTagGameVersion.md)

Gets the Modrinth game versions

### [Get-ModrinthTagLicense](site/Tags/Get-ModrinthTagLicense.md)

Gets the Modrinth licenses or the text of a license

### [Get-ModrinthTagLoader](site/Tags/Get-ModrinthTagLoader.md)

Gets the Modrinth loaders

### [Get-ModrinthTagProjectType](site/Tags/Get-ModrinthTagProjectType.md)

Gets the Modrinth project types

### [Get-ModrinthTagReportType](site/Tags/Get-ModrinthTagReportType.md)

Gets the Modrinth report types

### [Get-ModrinthTagSideType](site/Tags/Get-ModrinthTagSideType.md)

Gets the Modrinth side types

### [Get-ModrinthTeamMember](site/Teams/Get-ModrinthTeamMember.md)

Gets the members of one or more Modrinth teams

### [Get-ModrinthThread](site/Threads/Get-ModrinthThread.md)

Gets one or more Modrinth threads

### [Get-ModrinthUser](site/Users/Get-ModrinthUser.md)

Gets one or more Modrinth users

### [Get-ModrinthUserFollowedProject](site/Users/Get-ModrinthUserFollowedProject.md)

Gets the projects that a Modrinth user follows

### [Get-ModrinthUserPayout](site/Users/Get-ModrinthUserPayout.md)

Gets the payout history of a Modrinth user

### [Get-ModrinthUserProject](site/Users/Get-ModrinthUserProject.md)

Gets the projects of a Modrinth user

### [Get-ModrinthVersion](site/Versions/Get-ModrinthVersion.md)

Gets one or more Modrinth versions

### [Get-ModrinthVersionFile](site/VersionFiles/Get-ModrinthVersionFile.md)

Gets a Modrinth version from the hash of one of its files

### [Import-ModrinthModuleSettings](site/Internal/Import-ModrinthModuleSettings.md)

Imports the Modrinth base URI, token, & JSON configuration information to the current session

### [Invoke-ModrinthRequest](site/Internal/Invoke-ModrinthRequest.md)

Makes an API request to the Modrinth API

### [New-ModrinthGalleryImage](site/Projects/New-ModrinthGalleryImage.md)

Adds an image to the gallery of a Modrinth project

### [New-ModrinthOAuthToken](site/OAuth/New-ModrinthOAuthToken.md)

Exchanges a Modrinth OAuth authorization code for an access token

### [New-ModrinthProject](site/Projects/New-ModrinthProject.md)

Creates a new Modrinth project

### [New-ModrinthProjectFollow](site/Projects/New-ModrinthProjectFollow.md)

Follows a Modrinth project

### [New-ModrinthProjectSchedule](site/Projects/New-ModrinthProjectSchedule.md)

Schedules the release of a Modrinth project

### [New-ModrinthReport](site/Threads/New-ModrinthReport.md)

Reports a Modrinth project, user, or version

### [New-ModrinthTeamJoin](site/Teams/New-ModrinthTeamJoin.md)

Joins a Modrinth team

### [New-ModrinthTeamMember](site/Teams/New-ModrinthTeamMember.md)

Adds a user to a Modrinth team

### [New-ModrinthThreadMessage](site/Threads/New-ModrinthThreadMessage.md)

Sends a message to a Modrinth thread

### [New-ModrinthUserPayout](site/Users/New-ModrinthUserPayout.md)

Withdraws the payout balance of a Modrinth user to PayPal or Venmo

### [New-ModrinthVersion](site/Versions/New-ModrinthVersion.md)

Creates a new version of a Modrinth project

### [New-ModrinthVersionFile](site/Versions/New-ModrinthVersionFile.md)

Adds files to a Modrinth version

### [New-ModrinthVersionFileLookup](site/VersionFiles/New-ModrinthVersionFileLookup.md)

Gets Modrinth versions from the hashes of their files

### [New-ModrinthVersionFileUpdate](site/VersionFiles/New-ModrinthVersionFileUpdate.md)

Gets the latest Modrinth version of one or more projects from file hashes

### [New-ModrinthVersionSchedule](site/Versions/New-ModrinthVersionSchedule.md)

Schedules the release of a Modrinth version

### [Remove-ModrinthAPIKey](site/Internal/Remove-ModrinthAPIKey.md)

Removes the Modrinth token from memory

### [Remove-ModrinthBaseURI](site/Internal/Remove-ModrinthBaseURI.md)

Removes the Modrinth base URI from memory

### [Remove-ModrinthGalleryImage](site/Projects/Remove-ModrinthGalleryImage.md)

Deletes a gallery image of a Modrinth project

### [Remove-ModrinthModuleSettings](site/Internal/Remove-ModrinthModuleSettings.md)

Removes the stored Modrinth configuration folder

### [Remove-ModrinthNotification](site/Notifications/Remove-ModrinthNotification.md)

Deletes one or more Modrinth notifications

### [Remove-ModrinthProject](site/Projects/Remove-ModrinthProject.md)

Deletes a Modrinth project

### [Remove-ModrinthProjectFollow](site/Projects/Remove-ModrinthProjectFollow.md)

Unfollows a Modrinth project

### [Remove-ModrinthProjectIcon](site/Projects/Remove-ModrinthProjectIcon.md)

Deletes the icon of a Modrinth project

### [Remove-ModrinthTeamMember](site/Teams/Remove-ModrinthTeamMember.md)

Removes a member from a Modrinth team

### [Remove-ModrinthThreadMessage](site/Threads/Remove-ModrinthThreadMessage.md)

Deletes a Modrinth thread message

### [Remove-ModrinthUserIcon](site/Users/Remove-ModrinthUserIcon.md)

Removes the avatar of a Modrinth user

### [Remove-ModrinthVersion](site/Versions/Remove-ModrinthVersion.md)

Deletes a Modrinth version

### [Remove-ModrinthVersionFile](site/VersionFiles/Remove-ModrinthVersionFile.md)

Deletes a file of a Modrinth version by its hash

### [Set-ModrinthGalleryImage](site/Projects/Set-ModrinthGalleryImage.md)

Modifies a gallery image of a Modrinth project

### [Set-ModrinthNotification](site/Notifications/Set-ModrinthNotification.md)

Marks one or more Modrinth notifications as read

### [Set-ModrinthProject](site/Projects/Set-ModrinthProject.md)

Modifies a Modrinth project

### [Set-ModrinthProjectBulk](site/Projects/Set-ModrinthProjectBulk.md)

Modifies multiple Modrinth projects at once

### [Set-ModrinthProjectIcon](site/Projects/Set-ModrinthProjectIcon.md)

Changes the icon of a Modrinth project

### [Set-ModrinthReport](site/Threads/Set-ModrinthReport.md)

Modifies a Modrinth report

### [Set-ModrinthTeamMember](site/Teams/Set-ModrinthTeamMember.md)

Modifies a member of a Modrinth team

### [Set-ModrinthTeamOwner](site/Teams/Set-ModrinthTeamOwner.md)

Transfers the ownership of a Modrinth team to another user

### [Set-ModrinthUser](site/Users/Set-ModrinthUser.md)

Modifies a Modrinth user

### [Set-ModrinthUserIcon](site/Users/Set-ModrinthUserIcon.md)

Changes the avatar of a Modrinth user

### [Set-ModrinthVersion](site/Versions/Set-ModrinthVersion.md)

Modifies a Modrinth version

### [Test-ModrinthAPIKey](site/Internal/Test-ModrinthAPIKey.md)

Tests the Modrinth token
