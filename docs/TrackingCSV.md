---
title: Tracking CSV
parent: Home
nav_order: 2
---

# Tracking CSV

When updating the documentation for this project, the tracking CSV plays a huge part in organizing of the markdown documents. Any new functions or endpoints should be added to the tracking CSV when publishing an updated module or documentation version

{: .warning }
I recommend downloading the CSV from the link provided rather then viewing the table below

[Tracking CSV](https://github.com/Celerium/Celerium.Modrinth/blob/main/docs/endpoints.csv)

---

## CSV markdown table

|Category|EndpointUri|Method|Function|Complete|OperationId|Scope|Notes|
|--------|-----------|------|--------|--------|-----------|-----|-----|
|Internal||DELETE|Remove-ModrinthAPIKey|Yes|||Module helper, no API endpoint|
|Internal||DELETE|Remove-ModrinthBaseURI|Yes|||Module helper, no API endpoint|
|Internal||DELETE|Remove-ModrinthModuleSettings|Yes|||Module helper, no API endpoint|
|Internal||GET|ConvertTo-ModrinthApiParameter|Yes|||Module helper, no API endpoint|
|Internal||GET|ConvertTo-ModrinthMultipartBody|Yes|||Module helper, no API endpoint|
|Internal||GET|ConvertTo-ModrinthQueryString|Yes|||Module helper, no API endpoint|
|Internal||GET|Get-ModrinthAPIKey|Yes|||Module helper, no API endpoint|
|Internal||GET|Get-ModrinthBaseURI|Yes|||Module helper, no API endpoint|
|Internal||GET|Get-ModrinthImageFile|Yes|||Module helper, no API endpoint|
|Internal||GET|Get-ModrinthModuleSettings|Yes|||Module helper, no API endpoint|
|Internal||GET|Import-ModrinthModuleSettings|Yes|||Module helper, no API endpoint|
|Internal||GET|Invoke-ModrinthRequest|Yes|||Module helper, no API endpoint|
|Internal||PUT|Add-ModrinthAPIKey|Yes|||Module helper, no API endpoint|
|Internal||PUT|Add-ModrinthBaseURI|Yes|||Module helper, no API endpoint|
|Internal||PUT|Export-ModrinthModuleSettings|Yes|||Module helper, no API endpoint|
|Internal|/v2/user|GET|Test-ModrinthAPIKey|Yes|getUserFromAuth|USER_READ|Get user from authorization header|
|Miscellaneous|/|GET|Get-ModrinthApiInformation|Yes|||API information (documented in the info.description of the OpenAPI spec)|
|Miscellaneous|/updates/{id\|slug}/forge_updates.json|GET|Get-ModrinthForgeUpdate|Yes|forgeUpdates||Forge Updates JSON file|
|Miscellaneous|/v2/statistics|GET|Get-ModrinthStatistic|Yes|statistics||Various statistics about this Modrinth instance|
|Notifications|/v2/notification/{id}|DELETE|Remove-ModrinthNotification|Yes|deleteNotification|NOTIFICATION_WRITE|Delete notification|
|Notifications|/v2/notification/{id}|GET|Get-ModrinthNotification|Yes|getNotification|NOTIFICATION_READ|Get notification from ID|
|Notifications|/v2/notification/{id}|PATCH|Set-ModrinthNotification|Yes|readNotification|NOTIFICATION_WRITE|Mark notification as read|
|Notifications|/v2/notifications|DELETE|Remove-ModrinthNotification|Yes|deleteNotifications|NOTIFICATION_WRITE|Delete multiple notifications|
|Notifications|/v2/notifications|GET|Get-ModrinthNotification|Yes|getNotifications|NOTIFICATION_READ|Get multiple notifications|
|Notifications|/v2/notifications|PATCH|Set-ModrinthNotification|Yes|readNotifications|NOTIFICATION_WRITE|Mark multiple notifications as read|
|Notifications|/v2/user/{id\|username}/notifications|GET|Get-ModrinthNotification|Yes|getUserNotifications|NOTIFICATION_READ|Get user's notifications|
|OAuth|/_internal/oauth/token|POST|New-ModrinthOAuthToken|Yes|||Exchange an OAuth authorization code for an access token (https://docs.modrinth.com/guide/oauth/)|
|OAuth|https://modrinth.com/auth/authorize|GET|Get-ModrinthOAuthAuthorizationUri|Yes|||OAuth authorization page, a browser page so the function only builds the URL (https://docs.modrinth.com/guide/oauth/)|
|Projects|/v2/project|POST|New-ModrinthProject|Yes|createProject|PROJECT_CREATE|Create a project|
|Projects|/v2/project/{id\|slug}|DELETE|Remove-ModrinthProject|Yes|deleteProject|PROJECT_DELETE|Delete a project|
|Projects|/v2/project/{id\|slug}|GET|Get-ModrinthProject|Yes|getProject||Get a project|
|Projects|/v2/project/{id\|slug}|PATCH|Set-ModrinthProject|Yes|modifyProject|PROJECT_WRITE|Modify a project|
|Projects|/v2/project/{id\|slug}/check|GET|Get-ModrinthProjectValidity|Yes|checkProjectValidity||Check project slug/ID validity|
|Projects|/v2/project/{id\|slug}/dependencies|GET|Get-ModrinthProjectDependency|Yes|getDependencies||Get all of a project's dependencies|
|Projects|/v2/project/{id\|slug}/follow|DELETE|Remove-ModrinthProjectFollow|Yes|unfollowProject|USER_WRITE|Unfollow a project|
|Projects|/v2/project/{id\|slug}/follow|POST|New-ModrinthProjectFollow|Yes|followProject|USER_WRITE|Follow a project|
|Projects|/v2/project/{id\|slug}/gallery|DELETE|Remove-ModrinthGalleryImage|Yes|deleteGalleryImage|PROJECT_WRITE|Delete a gallery image|
|Projects|/v2/project/{id\|slug}/gallery|PATCH|Set-ModrinthGalleryImage|Yes|modifyGalleryImage|PROJECT_WRITE|Modify a gallery image|
|Projects|/v2/project/{id\|slug}/gallery|POST|New-ModrinthGalleryImage|Yes|addGalleryImage|PROJECT_WRITE|Add a gallery image|
|Projects|/v2/project/{id\|slug}/icon|DELETE|Remove-ModrinthProjectIcon|Yes|deleteProjectIcon|PROJECT_WRITE|Delete project's icon|
|Projects|/v2/project/{id\|slug}/icon|PATCH|Set-ModrinthProjectIcon|Yes|changeProjectIcon|PROJECT_WRITE|Change project's icon|
|Projects|/v2/project/{id\|slug}/schedule|POST|New-ModrinthProjectSchedule|Yes|scheduleProject|PROJECT_WRITE|Schedule a project|
|Projects|/v2/projects|GET|Get-ModrinthProject|Yes|getProjects||Get multiple projects|
|Projects|/v2/projects|PATCH|Set-ModrinthProjectBulk|Yes|patchProjects|PROJECT_WRITE|Bulk-edit multiple projects|
|Projects|/v2/projects_random|GET|Get-ModrinthRandomProject|Yes|randomProjects||Get a list of random projects|
|Projects|/v2/search|GET|Get-ModrinthSearch|Yes|searchProjects||Search projects|
|Tags|/v2/tag/category|GET|Get-ModrinthTagCategory|Yes|categoryList||Get a list of categories|
|Tags|/v2/tag/donation_platform|GET|Get-ModrinthTagDonationPlatform|Yes|donationPlatformList||Get a list of donation platforms|
|Tags|/v2/tag/game_version|GET|Get-ModrinthTagGameVersion|Yes|versionList||Get a list of game versions|
|Tags|/v2/tag/license|GET|Get-ModrinthTagLicense|Yes|licenseList||Get a list of licenses|
|Tags|/v2/tag/license/{id}|GET|Get-ModrinthTagLicense|Yes|licenseText||Get the text and title of a license|
|Tags|/v2/tag/loader|GET|Get-ModrinthTagLoader|Yes|loaderList||Get a list of loaders|
|Tags|/v2/tag/project_type|GET|Get-ModrinthTagProjectType|Yes|projectTypeList||Get a list of project types|
|Tags|/v2/tag/report_type|GET|Get-ModrinthTagReportType|Yes|reportTypeList||Get a list of report types|
|Tags|/v2/tag/side_type|GET|Get-ModrinthTagSideType|Yes|sideTypeList||Get a list of side types|
|Teams|/v2/project/{id\|slug}/members|GET|Get-ModrinthTeamMember|Yes|getProjectTeamMembers||Get a project's team members|
|Teams|/v2/team/{id}/join|POST|New-ModrinthTeamJoin|Yes|joinTeam|PROJECT_WRITE|Join a team|
|Teams|/v2/team/{id}/members|GET|Get-ModrinthTeamMember|Yes|getTeamMembers|PROJECT_READ|Get a team's members|
|Teams|/v2/team/{id}/members|POST|New-ModrinthTeamMember|Yes|addTeamMember|PROJECT_WRITE|Add a user to a team|
|Teams|/v2/team/{id}/members/{id\|username}|DELETE|Remove-ModrinthTeamMember|Yes|deleteTeamMember|PROJECT_WRITE|Remove a member from a team|
|Teams|/v2/team/{id}/members/{id\|username}|PATCH|Set-ModrinthTeamMember|Yes|modifyTeamMember|PROJECT_WRITE|Modify a team member's information|
|Teams|/v2/team/{id}/owner|PATCH|Set-ModrinthTeamOwner|Yes|transferTeamOwnership|PROJECT_WRITE|Transfer team's ownership to another user|
|Teams|/v2/teams|GET|Get-ModrinthTeamMember|Yes|getTeams||Get the members of multiple teams|
|Threads|/v2/message/{id}|DELETE|Remove-ModrinthThreadMessage|Yes|deleteThreadMessage|THREAD_WRITE|Delete a thread message|
|Threads|/v2/report|GET|Get-ModrinthReport|Yes|getOpenReports|REPORT_READ|Get your open reports|
|Threads|/v2/report|POST|New-ModrinthReport|Yes|submitReport|REPORT_CREATE|Report a project, user, or version|
|Threads|/v2/report/{id}|GET|Get-ModrinthReport|Yes|getReport|REPORT_READ|Get report from ID|
|Threads|/v2/report/{id}|PATCH|Set-ModrinthReport|Yes|modifyReport|REPORT_WRITE|Modify a report|
|Threads|/v2/reports|GET|Get-ModrinthReport|Yes|getReports|REPORT_READ|Get multiple reports|
|Threads|/v2/thread/{id}|GET|Get-ModrinthThread|Yes|getThread|THREAD_READ|Get a thread|
|Threads|/v2/thread/{id}|POST|New-ModrinthThreadMessage|Yes|sendThreadMessage|THREAD_WRITE|Send a text message to a thread|
|Threads|/v2/threads|GET|Get-ModrinthThread|Yes|getThreads|THREAD_READ|Get multiple threads|
|Users|/v2/user|GET|Get-ModrinthUser|Yes|getUserFromAuth|USER_READ|Get user from authorization header|
|Users|/v2/user/{id\|username}|GET|Get-ModrinthUser|Yes|getUser||Get a user|
|Users|/v2/user/{id\|username}|PATCH|Set-ModrinthUser|Yes|modifyUser|USER_WRITE|Modify a user|
|Users|/v2/user/{id\|username}/follows|GET|Get-ModrinthUserFollowedProject|Yes|getFollowedProjects|USER_READ|Get user's followed projects|
|Users|/v2/user/{id\|username}/icon|DELETE|Remove-ModrinthUserIcon|Yes|deleteUserIcon|USER_WRITE|Remove user's avatar|
|Users|/v2/user/{id\|username}/icon|PATCH|Set-ModrinthUserIcon|Yes|changeUserIcon|USER_WRITE|Change user's avatar|
|Users|/v2/user/{id\|username}/payouts|GET|Get-ModrinthUserPayout|Yes|getPayoutHistory|PAYOUTS_READ|Get user's payout history|
|Users|/v2/user/{id\|username}/payouts|POST|New-ModrinthUserPayout|Yes|withdrawPayout|PAYOUTS_WRITE|Withdraw payout balance to PayPal or Venmo|
|Users|/v2/user/{id\|username}/projects|GET|Get-ModrinthUserProject|Yes|getUserProjects||Get user's projects|
|Users|/v2/users|GET|Get-ModrinthUser|Yes|getUsers||Get multiple users|
|VersionFiles|/v2/version_file/{hash}|DELETE|Remove-ModrinthVersionFile|Yes|deleteFileFromHash|VERSION_WRITE|Delete a file from its hash|
|VersionFiles|/v2/version_file/{hash}|GET|Get-ModrinthVersionFile|Yes|versionFromHash||Get version from hash|
|VersionFiles|/v2/version_file/{hash}/update|POST|New-ModrinthVersionFileUpdate|Yes|getLatestVersionFromHash||Latest version of a project from a hash, loader(s), and game version(s)|
|VersionFiles|/v2/version_files|POST|New-ModrinthVersionFileLookup|Yes|versionsFromHashes||Get versions from hashes|
|VersionFiles|/v2/version_files/update|POST|New-ModrinthVersionFileUpdate|Yes|getLatestVersionsFromHashes||Latest versions of multiple projects from hashes, loader(s), and game version(s)|
|Versions|/v2/project/{id\|slug}/version|GET|Get-ModrinthVersion|Yes|getProjectVersions||List project's versions|
|Versions|/v2/project/{id\|slug}/version/{id\|number}|GET|Get-ModrinthVersion|Yes|getVersionFromIdOrNumber||Get a version given a version number or ID|
|Versions|/v2/version|POST|New-ModrinthVersion|Yes|createVersion|VERSION_CREATE|Create a version|
|Versions|/v2/version/{id}|DELETE|Remove-ModrinthVersion|Yes|deleteVersion|VERSION_DELETE|Delete a version|
|Versions|/v2/version/{id}|GET|Get-ModrinthVersion|Yes|getVersion||Get a version|
|Versions|/v2/version/{id}|PATCH|Set-ModrinthVersion|Yes|modifyVersion|VERSION_WRITE|Modify a version|
|Versions|/v2/version/{id}/file|POST|New-ModrinthVersionFile|Yes|addFilesToVersion|VERSION_WRITE|Add files to version|
|Versions|/v2/version/{id}/schedule|POST|New-ModrinthVersionSchedule|Yes|scheduleVersion|VERSION_WRITE|Schedule a version|
|Versions|/v2/versions|GET|Get-ModrinthVersion|Yes|getVersions||Get multiple versions|
