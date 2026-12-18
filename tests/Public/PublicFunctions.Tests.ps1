#Requires -Version 5.1
[CmdletBinding()]
param (
    [string]$ModuleName = 'Celerium.Modrinth',
    [string]$Version,
    [ValidateSet('built','notBuilt')][string]$BuildTarget = 'notBuilt'
)

BeforeDiscovery {
    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    $ClientSecret = New-Object -TypeName System.Security.SecureString
    foreach ($Character in 'fake-client-secret-for-tests'.ToCharArray()) { $ClientSecret.AppendChar($Character) }
    $ClientSecret.MakeReadOnly()

    $ScheduleTime   = [datetime]::SpecifyKind((New-Object -TypeName System.DateTime -ArgumentList 2030, 1, 2, 3, 4, 5), [System.DateTimeKind]::Utc)
    $Base           = 'https://api.modrinth.com/v2'
    $Hash           = '619e250c133106bacc3e3b560839bd4b324dfda8'
    $OtherHash      = 'aaaabbbbccccddddeeeeffffgggghhhhiiiijjjj'
    $IdsQuery       = 'ids=%5B%22AABBCCDD%22%2C%22EEFFGGHH%22%5D'
    $GalleryUrl     = 'https://cdn.modrinth.com/data/AABBCCDD/images/image.png'
    $GalleryQuery   = 'url=https%3A%2F%2Fcdn.modrinth.com%2Fdata%2FAABBCCDD%2Fimages%2Fimage.png'

    <#
        One test case for every endpoint (row) of docs\Endpoints.csv that is not Internal

        Endpoint & ExpectedMethod identify the CSV row, ExpectedUri is the full request URI
        Authentication: Required (throws without a token), Optional (token sent when set), None (token never sent)
        BodyType: None, Json, Form, Multipart (BodyKeys = keys of the JSON data part), Image
        File parameters use the files that BeforeAll creates in the TestDrive
    #>
    $EndpointTestCases = @(

        # Miscellaneous
        @{ Function = 'Get-ModrinthApiInformation'; Parameters = @{}; ExpectedMethod = 'GET'; Endpoint = '/'
           ExpectedUri = 'https://api.modrinth.com/'; Authentication = 'Optional'
           Response = '{"about":"Welcome traveler!","documentation":"https://docs.modrinth.com","name":"modrinth-labrinth","version":"2.7.0"}' }
        @{ Function = 'Get-ModrinthForgeUpdate'; Parameters = @{ Id = 'my_project'; NeoForge = 'include' }; ExpectedMethod = 'GET'; Endpoint = '/updates/{id|slug}/forge_updates.json'
           ExpectedUri = 'https://api.modrinth.com/updates/my_project/forge_updates.json?neoforge=include'; Authentication = 'Optional' }
        @{ Function = 'Get-ModrinthStatistic'; Parameters = @{}; ExpectedMethod = 'GET'; Endpoint = '/v2/statistics'
           ExpectedUri = "$Base/statistics"; Authentication = 'Optional' }

        # Notifications
        @{ Function = 'Remove-ModrinthNotification'; Parameters = @{ Id = 'NNOOPPQQ' }; ExpectedMethod = 'DELETE'; Endpoint = '/v2/notification/{id}'
           ExpectedUri = "$Base/notification/NNOOPPQQ"; Authentication = 'Required' }
        @{ Function = 'Get-ModrinthNotification'; Parameters = @{ Id = 'NNOOPPQQ' }; ExpectedMethod = 'GET'; Endpoint = '/v2/notification/{id}'
           ExpectedUri = "$Base/notification/NNOOPPQQ"; Authentication = 'Required' }
        @{ Function = 'Set-ModrinthNotification'; Parameters = @{ Id = 'NNOOPPQQ' }; ExpectedMethod = 'PATCH'; Endpoint = '/v2/notification/{id}'
           ExpectedUri = "$Base/notification/NNOOPPQQ"; Authentication = 'Required' }
        @{ Function = 'Remove-ModrinthNotification'; Parameters = @{ Ids = 'AABBCCDD', 'EEFFGGHH' }; ExpectedMethod = 'DELETE'; Endpoint = '/v2/notifications'
           ExpectedUri = "$Base/notifications?$IdsQuery"; Authentication = 'Required' }
        @{ Function = 'Get-ModrinthNotification'; Parameters = @{ Ids = 'AABBCCDD', 'EEFFGGHH' }; ExpectedMethod = 'GET'; Endpoint = '/v2/notifications'
           ExpectedUri = "$Base/notifications?$IdsQuery"; Authentication = 'Required' }
        @{ Function = 'Set-ModrinthNotification'; Parameters = @{ Ids = 'AABBCCDD', 'EEFFGGHH' }; ExpectedMethod = 'PATCH'; Endpoint = '/v2/notifications'
           ExpectedUri = "$Base/notifications?$IdsQuery"; Authentication = 'Required' }
        @{ Function = 'Get-ModrinthNotification'; Parameters = @{ UserId = 'my_user' }; ExpectedMethod = 'GET'; Endpoint = '/v2/user/{id|username}/notifications'
           ExpectedUri = "$Base/user/my_user/notifications"; Authentication = 'Required' }

        # OAuth
        @{ Function = 'New-ModrinthOAuthToken'; ExpectedMethod = 'POST'; Endpoint = '/_internal/oauth/token'
           Parameters = @{ Code = 'fake-code-for-tests'; ClientId = 'AABBCCDD'; RedirectUri = 'https://localhost:8080/callback'; ClientSecret = $ClientSecret }
           ExpectedUri = 'https://api.modrinth.com/_internal/oauth/token'; Authentication = 'None'; AuthorizationHeader = 'fake-client-secret-for-tests'
           BodyType = 'Form'; BodyKeys = 'code', 'client_id', 'redirect_uri', 'grant_type'
           BodyValues = @{ code = 'fake-code-for-tests'; client_id = 'AABBCCDD'; redirect_uri = 'https://localhost:8080/callback'; grant_type = 'authorization_code' }
           Response = '{"access_token":"fake-access-token-for-tests","token_type":"Bearer","expires_in":3600}' }
        @{ Function = 'Get-ModrinthOAuthAuthorizationUri'; ExpectedMethod = 'GET'; Endpoint = 'https://modrinth.com/auth/authorize'; NoRequest = $true
           Parameters = @{ ClientId = 'AABBCCDD'; RedirectUri = 'https://localhost:8080/callback'; Scope = 'USER_READ', 'PROJECT_READ' } }

        # Projects
        @{ Function = 'New-ModrinthProject'; ExpectedMethod = 'POST'; Endpoint = '/v2/project'
           Parameters = @{ Slug = 'my_project'; Title = 'My Project'; Description = 'A short description'; Body = 'A long description'; Categories = 'technology'
                           ClientSide = 'required'; ServerSide = 'optional'; ProjectType = 'mod'; LicenseId = 'MIT'; IconPath = 'TestDrive:\icon.png' }
           ExpectedUri = "$Base/project"; Authentication = 'Required'; BodyType = 'Multipart'
           BodyKeys = 'slug', 'title', 'description', 'body', 'categories', 'client_side', 'server_side', 'project_type', 'license_id', 'is_draft', 'initial_versions'
           BodyValues = @{ slug = 'my_project'; is_draft = $true }; Parts = 'data', 'icon'; Files = @{ icon = 'icon.png' } }
        @{ Function = 'Remove-ModrinthProject'; Parameters = @{ Id = 'my_project' }; ExpectedMethod = 'DELETE'; Endpoint = '/v2/project/{id|slug}'
           ExpectedUri = "$Base/project/my_project"; Authentication = 'Required' }
        @{ Function = 'Get-ModrinthProject'; Parameters = @{ Id = 'sodium' }; ExpectedMethod = 'GET'; Endpoint = '/v2/project/{id|slug}'
           ExpectedUri = "$Base/project/sodium"; Authentication = 'Optional' }
        @{ Function = 'Set-ModrinthProject'; Parameters = @{ Id = 'my_project'; Title = 'My Project'; Description = 'A short description' }; ExpectedMethod = 'PATCH'; Endpoint = '/v2/project/{id|slug}'
           ExpectedUri = "$Base/project/my_project"; Authentication = 'Required'; BodyType = 'Json'; BodyKeys = 'title', 'description'
           BodyValues = @{ title = 'My Project' } }
        @{ Function = 'Get-ModrinthProjectValidity'; Parameters = @{ Id = 'sodium' }; ExpectedMethod = 'GET'; Endpoint = '/v2/project/{id|slug}/check'
           ExpectedUri = "$Base/project/sodium/check"; Authentication = 'Optional' }
        @{ Function = 'Get-ModrinthProjectDependency'; Parameters = @{ Id = 'my_modpack' }; ExpectedMethod = 'GET'; Endpoint = '/v2/project/{id|slug}/dependencies'
           ExpectedUri = "$Base/project/my_modpack/dependencies"; Authentication = 'Optional' }
        @{ Function = 'Remove-ModrinthProjectFollow'; Parameters = @{ Id = 'sodium' }; ExpectedMethod = 'DELETE'; Endpoint = '/v2/project/{id|slug}/follow'
           ExpectedUri = "$Base/project/sodium/follow"; Authentication = 'Required' }
        @{ Function = 'New-ModrinthProjectFollow'; Parameters = @{ Id = 'sodium' }; ExpectedMethod = 'POST'; Endpoint = '/v2/project/{id|slug}/follow'
           ExpectedUri = "$Base/project/sodium/follow"; Authentication = 'Required' }
        @{ Function = 'Remove-ModrinthGalleryImage'; Parameters = @{ Id = 'my_project'; Url = $GalleryUrl }; ExpectedMethod = 'DELETE'; Endpoint = '/v2/project/{id|slug}/gallery'
           ExpectedUri = "$Base/project/my_project/gallery?$GalleryQuery"; Authentication = 'Required' }
        @{ Function = 'Set-ModrinthGalleryImage'; Parameters = @{ Id = 'my_project'; Url = $GalleryUrl; Title = 'New title'; Featured = $true }; ExpectedMethod = 'PATCH'; Endpoint = '/v2/project/{id|slug}/gallery'
           ExpectedUri = "$Base/project/my_project/gallery?featured=true&title=New%20title&$GalleryQuery"; Authentication = 'Required' }
        @{ Function = 'New-ModrinthGalleryImage'; Parameters = @{ Id = 'my_project'; Path = 'TestDrive:\screenshot.png'; Featured = $false; Title = 'Screenshot' }
           ExpectedMethod = 'POST'; Endpoint = '/v2/project/{id|slug}/gallery'
           ExpectedUri = "$Base/project/my_project/gallery?ext=png&featured=false&title=Screenshot"; Authentication = 'Required'
           BodyType = 'Image'; ImageFile = 'screenshot.png'; ImageType = 'image/png' }
        @{ Function = 'Remove-ModrinthProjectIcon'; Parameters = @{ Id = 'my_project' }; ExpectedMethod = 'DELETE'; Endpoint = '/v2/project/{id|slug}/icon'
           ExpectedUri = "$Base/project/my_project/icon"; Authentication = 'Required' }
        @{ Function = 'Set-ModrinthProjectIcon'; Parameters = @{ Id = 'my_project'; Path = 'TestDrive:\icon.png' }; ExpectedMethod = 'PATCH'; Endpoint = '/v2/project/{id|slug}/icon'
           ExpectedUri = "$Base/project/my_project/icon?ext=png"; Authentication = 'Required'; BodyType = 'Image'; ImageFile = 'icon.png'; ImageType = 'image/png' }
        @{ Function = 'New-ModrinthProjectSchedule'; Parameters = @{ Id = 'my_project'; Time = $ScheduleTime; RequestedStatus = 'approved' }
           ExpectedMethod = 'POST'; Endpoint = '/v2/project/{id|slug}/schedule'
           ExpectedUri = "$Base/project/my_project/schedule"; Authentication = 'Required'; BodyType = 'Json'; BodyKeys = 'time', 'requested_status'
           BodyValues = @{ time = '2030-01-02T03:04:05Z'; requested_status = 'approved' } }
        @{ Function = 'Get-ModrinthProject'; Parameters = @{ Ids = 'AABBCCDD', 'EEFFGGHH' }; ExpectedMethod = 'GET'; Endpoint = '/v2/projects'
           ExpectedUri = "$Base/projects?$IdsQuery"; Authentication = 'Optional' }
        @{ Function = 'Set-ModrinthProjectBulk'; Parameters = @{ Ids = 'AABBCCDD', 'EEFFGGHH'; AddCategories = 'technology' }; ExpectedMethod = 'PATCH'; Endpoint = '/v2/projects'
           ExpectedUri = "$Base/projects?$IdsQuery"; Authentication = 'Required'; BodyType = 'Json'; BodyKeys = 'add_categories' }
        @{ Function = 'Get-ModrinthRandomProject'; Parameters = @{ Count = 10 }; ExpectedMethod = 'GET'; Endpoint = '/v2/projects_random'
           ExpectedUri = "$Base/projects_random?count=10"; Authentication = 'Optional' }
        @{ Function = 'Get-ModrinthSearch'; ExpectedMethod = 'GET'; Endpoint = '/v2/search'
           Parameters = @{ Query = 'sodium'; Index = 'downloads'; Limit = 5; Facets = @(@('categories:fabric'), @('versions:1.20.1', 'versions:1.20.2')) }
           ExpectedUri = "$Base/search?facets=%5B%5B%22categories%3Afabric%22%5D%2C%5B%22versions%3A1.20.1%22%2C%22versions%3A1.20.2%22%5D%5D&index=downloads&limit=5&query=sodium"
           Authentication = 'Optional'; Response = '{"hits":[],"offset":0,"limit":5,"total_hits":0}' }

        # Tags
        @{ Function = 'Get-ModrinthTagCategory'; Parameters = @{}; ExpectedMethod = 'GET'; Endpoint = '/v2/tag/category'
           ExpectedUri = "$Base/tag/category"; Authentication = 'Optional' }
        @{ Function = 'Get-ModrinthTagDonationPlatform'; Parameters = @{}; ExpectedMethod = 'GET'; Endpoint = '/v2/tag/donation_platform'
           ExpectedUri = "$Base/tag/donation_platform"; Authentication = 'Optional' }
        @{ Function = 'Get-ModrinthTagGameVersion'; Parameters = @{}; ExpectedMethod = 'GET'; Endpoint = '/v2/tag/game_version'
           ExpectedUri = "$Base/tag/game_version"; Authentication = 'Optional' }
        @{ Function = 'Get-ModrinthTagLicense'; Parameters = @{}; ExpectedMethod = 'GET'; Endpoint = '/v2/tag/license'
           ExpectedUri = "$Base/tag/license"; Authentication = 'Optional' }
        @{ Function = 'Get-ModrinthTagLicense'; Parameters = @{ Id = 'LGPL-3.0-or-later' }; ExpectedMethod = 'GET'; Endpoint = '/v2/tag/license/{id}'
           ExpectedUri = "$Base/tag/license/LGPL-3.0-or-later"; Authentication = 'Optional' }
        @{ Function = 'Get-ModrinthTagLoader'; Parameters = @{}; ExpectedMethod = 'GET'; Endpoint = '/v2/tag/loader'
           ExpectedUri = "$Base/tag/loader"; Authentication = 'Optional' }
        @{ Function = 'Get-ModrinthTagProjectType'; Parameters = @{}; ExpectedMethod = 'GET'; Endpoint = '/v2/tag/project_type'
           ExpectedUri = "$Base/tag/project_type"; Authentication = 'Optional' }
        @{ Function = 'Get-ModrinthTagReportType'; Parameters = @{}; ExpectedMethod = 'GET'; Endpoint = '/v2/tag/report_type'
           ExpectedUri = "$Base/tag/report_type"; Authentication = 'Optional' }
        @{ Function = 'Get-ModrinthTagSideType'; Parameters = @{}; ExpectedMethod = 'GET'; Endpoint = '/v2/tag/side_type'
           ExpectedUri = "$Base/tag/side_type"; Authentication = 'Optional' }

        # Teams
        @{ Function = 'Get-ModrinthTeamMember'; Parameters = @{ ProjectId = 'sodium' }; ExpectedMethod = 'GET'; Endpoint = '/v2/project/{id|slug}/members'
           ExpectedUri = "$Base/project/sodium/members"; Authentication = 'Optional' }
        @{ Function = 'New-ModrinthTeamJoin'; Parameters = @{ TeamId = 'MMNNOOPP' }; ExpectedMethod = 'POST'; Endpoint = '/v2/team/{id}/join'
           ExpectedUri = "$Base/team/MMNNOOPP/join"; Authentication = 'Required' }
        @{ Function = 'Get-ModrinthTeamMember'; Parameters = @{ TeamId = 'MMNNOOPP' }; ExpectedMethod = 'GET'; Endpoint = '/v2/team/{id}/members'
           ExpectedUri = "$Base/team/MMNNOOPP/members"; Authentication = 'Required' }
        @{ Function = 'New-ModrinthTeamMember'; Parameters = @{ TeamId = 'MMNNOOPP'; UserId = 'EEFFGGHH' }; ExpectedMethod = 'POST'; Endpoint = '/v2/team/{id}/members'
           ExpectedUri = "$Base/team/MMNNOOPP/members"; Authentication = 'Required'; BodyType = 'Json'; BodyKeys = 'user_id'; BodyValues = @{ user_id = 'EEFFGGHH' } }
        @{ Function = 'Remove-ModrinthTeamMember'; Parameters = @{ TeamId = 'MMNNOOPP'; UserId = 'my_user' }; ExpectedMethod = 'DELETE'; Endpoint = '/v2/team/{id}/members/{id|username}'
           ExpectedUri = "$Base/team/MMNNOOPP/members/my_user"; Authentication = 'Required' }
        @{ Function = 'Set-ModrinthTeamMember'; Parameters = @{ TeamId = 'MMNNOOPP'; UserId = 'my_user'; Role = 'Contributor'; Permissions = 127 }
           ExpectedMethod = 'PATCH'; Endpoint = '/v2/team/{id}/members/{id|username}'
           ExpectedUri = "$Base/team/MMNNOOPP/members/my_user"; Authentication = 'Required'; BodyType = 'Json'; BodyKeys = 'role', 'permissions'
           BodyValues = @{ role = 'Contributor'; permissions = 127 } }
        @{ Function = 'Set-ModrinthTeamOwner'; Parameters = @{ TeamId = 'MMNNOOPP'; UserId = 'EEFFGGHH' }; ExpectedMethod = 'PATCH'; Endpoint = '/v2/team/{id}/owner'
           ExpectedUri = "$Base/team/MMNNOOPP/owner"; Authentication = 'Required'; BodyType = 'Json'; BodyKeys = 'user_id'; BodyValues = @{ user_id = 'EEFFGGHH' } }
        @{ Function = 'Get-ModrinthTeamMember'; Parameters = @{ TeamIds = 'AABBCCDD', 'EEFFGGHH' }; ExpectedMethod = 'GET'; Endpoint = '/v2/teams'
           ExpectedUri = "$Base/teams?$IdsQuery"; Authentication = 'Optional' }

        # Threads
        @{ Function = 'Remove-ModrinthThreadMessage'; Parameters = @{ Id = 'IIJJKKLL' }; ExpectedMethod = 'DELETE'; Endpoint = '/v2/message/{id}'
           ExpectedUri = "$Base/message/IIJJKKLL"; Authentication = 'Required' }
        @{ Function = 'Get-ModrinthReport'; Parameters = @{ Count = 5 }; ExpectedMethod = 'GET'; Endpoint = '/v2/report'
           ExpectedUri = "$Base/report?count=5"; Authentication = 'Required' }
        @{ Function = 'New-ModrinthReport'; ExpectedMethod = 'POST'; Endpoint = '/v2/report'
           Parameters = @{ ReportType = 'copyright'; ItemId = 'EEFFGGHH'; ItemType = 'project'; Body = 'This is a reupload of my mod' }
           ExpectedUri = "$Base/report"; Authentication = 'Required'; BodyType = 'Json'; BodyKeys = 'report_type', 'item_id', 'item_type', 'body'
           BodyValues = @{ report_type = 'copyright'; item_type = 'project' } }
        @{ Function = 'Get-ModrinthReport'; Parameters = @{ Id = 'RRSSTTUU' }; ExpectedMethod = 'GET'; Endpoint = '/v2/report/{id}'
           ExpectedUri = "$Base/report/RRSSTTUU"; Authentication = 'Required' }
        @{ Function = 'Set-ModrinthReport'; Parameters = @{ Id = 'RRSSTTUU'; Body = 'Updated explanation'; Closed = $true }; ExpectedMethod = 'PATCH'; Endpoint = '/v2/report/{id}'
           ExpectedUri = "$Base/report/RRSSTTUU"; Authentication = 'Required'; BodyType = 'Json'; BodyKeys = 'body', 'closed'; BodyValues = @{ closed = $true } }
        @{ Function = 'Get-ModrinthReport'; Parameters = @{ Ids = 'AABBCCDD', 'EEFFGGHH' }; ExpectedMethod = 'GET'; Endpoint = '/v2/reports'
           ExpectedUri = "$Base/reports?$IdsQuery"; Authentication = 'Required' }
        @{ Function = 'Get-ModrinthThread'; Parameters = @{ Id = 'QQRRSSTT' }; ExpectedMethod = 'GET'; Endpoint = '/v2/thread/{id}'
           ExpectedUri = "$Base/thread/QQRRSSTT"; Authentication = 'Required' }
        @{ Function = 'New-ModrinthThreadMessage'; Parameters = @{ Id = 'QQRRSSTT'; Body = 'This is the text of the message.' }; ExpectedMethod = 'POST'; Endpoint = '/v2/thread/{id}'
           ExpectedUri = "$Base/thread/QQRRSSTT"; Authentication = 'Required'; BodyType = 'Json'; BodyKeys = 'body', 'type'
           BodyValues = @{ type = 'text'; body = 'This is the text of the message.' } }
        @{ Function = 'Get-ModrinthThread'; Parameters = @{ Ids = 'AABBCCDD', 'EEFFGGHH' }; ExpectedMethod = 'GET'; Endpoint = '/v2/threads'
           ExpectedUri = "$Base/threads?$IdsQuery"; Authentication = 'Required' }

        # Users
        @{ Function = 'Get-ModrinthUser'; Parameters = @{}; ExpectedMethod = 'GET'; Endpoint = '/v2/user'
           ExpectedUri = "$Base/user"; Authentication = 'Required' }
        @{ Function = 'Get-ModrinthUser'; Parameters = @{ Id = 'my_user' }; ExpectedMethod = 'GET'; Endpoint = '/v2/user/{id|username}'
           ExpectedUri = "$Base/user/my_user"; Authentication = 'Optional' }
        @{ Function = 'Set-ModrinthUser'; Parameters = @{ Id = 'my_user'; Bio = 'My short biography' }; ExpectedMethod = 'PATCH'; Endpoint = '/v2/user/{id|username}'
           ExpectedUri = "$Base/user/my_user"; Authentication = 'Required'; BodyType = 'Json'; BodyKeys = 'bio'; BodyValues = @{ bio = 'My short biography' } }
        @{ Function = 'Get-ModrinthUserFollowedProject'; Parameters = @{ Id = 'my_user' }; ExpectedMethod = 'GET'; Endpoint = '/v2/user/{id|username}/follows'
           ExpectedUri = "$Base/user/my_user/follows"; Authentication = 'Required' }
        @{ Function = 'Remove-ModrinthUserIcon'; Parameters = @{ Id = 'my_user' }; ExpectedMethod = 'DELETE'; Endpoint = '/v2/user/{id|username}/icon'
           ExpectedUri = "$Base/user/my_user/icon"; Authentication = 'Required' }
        @{ Function = 'Set-ModrinthUserIcon'; Parameters = @{ Id = 'my_user'; Path = 'TestDrive:\avatar.jpg' }; ExpectedMethod = 'PATCH'; Endpoint = '/v2/user/{id|username}/icon'
           ExpectedUri = "$Base/user/my_user/icon"; Authentication = 'Required'; BodyType = 'Image'; ImageFile = 'avatar.jpg'; ImageType = 'image/jpeg' }
        @{ Function = 'Get-ModrinthUserPayout'; Parameters = @{ Id = 'my_user' }; ExpectedMethod = 'GET'; Endpoint = '/v2/user/{id|username}/payouts'
           ExpectedUri = "$Base/user/my_user/payouts"; Authentication = 'Required' }
        @{ Function = 'New-ModrinthUserPayout'; Parameters = @{ Id = 'my_user'; Amount = 10 }; ExpectedMethod = 'POST'; Endpoint = '/v2/user/{id|username}/payouts'
           ExpectedUri = "$Base/user/my_user/payouts?amount=10"; Authentication = 'Required' }
        @{ Function = 'Get-ModrinthUserProject'; Parameters = @{ Id = 'my_user' }; ExpectedMethod = 'GET'; Endpoint = '/v2/user/{id|username}/projects'
           ExpectedUri = "$Base/user/my_user/projects"; Authentication = 'Optional' }
        @{ Function = 'Get-ModrinthUser'; Parameters = @{ Ids = 'AABBCCDD', 'EEFFGGHH' }; ExpectedMethod = 'GET'; Endpoint = '/v2/users'
           ExpectedUri = "$Base/users?$IdsQuery"; Authentication = 'Optional' }

        # VersionFiles
        @{ Function = 'Remove-ModrinthVersionFile'; Parameters = @{ Hash = $Hash; VersionId = 'IIJJKKLL' }; ExpectedMethod = 'DELETE'; Endpoint = '/v2/version_file/{hash}'
           ExpectedUri = "$Base/version_file/$($Hash)?algorithm=sha1&version_id=IIJJKKLL"; Authentication = 'Required' }
        @{ Function = 'Get-ModrinthVersionFile'; Parameters = @{ Hash = $Hash; Algorithm = 'sha512'; Multiple = $true }; ExpectedMethod = 'GET'; Endpoint = '/v2/version_file/{hash}'
           ExpectedUri = "$Base/version_file/$($Hash)?algorithm=sha512&multiple=true"; Authentication = 'Optional' }
        @{ Function = 'New-ModrinthVersionFileUpdate'; Parameters = @{ Hash = $Hash; Loaders = 'fabric'; GameVersions = '1.20.1' }; ExpectedMethod = 'POST'; Endpoint = '/v2/version_file/{hash}/update'
           ExpectedUri = "$Base/version_file/$Hash/update?algorithm=sha1"; Authentication = 'Optional'; BodyType = 'Json'; BodyKeys = 'loaders', 'game_versions' }
        @{ Function = 'New-ModrinthVersionFileLookup'; Parameters = @{ Hashes = $Hash, $OtherHash }; ExpectedMethod = 'POST'; Endpoint = '/v2/version_files'
           ExpectedUri = "$Base/version_files"; Authentication = 'Optional'; BodyType = 'Json'; BodyKeys = 'hashes', 'algorithm'; BodyValues = @{ algorithm = 'sha1' } }
        @{ Function = 'New-ModrinthVersionFileUpdate'; Parameters = @{ Hashes = $Hash, $OtherHash; Loaders = 'fabric'; GameVersions = '1.20.1' }; ExpectedMethod = 'POST'; Endpoint = '/v2/version_files/update'
           ExpectedUri = "$Base/version_files/update"; Authentication = 'Optional'; BodyType = 'Json'; BodyKeys = 'hashes', 'algorithm', 'loaders', 'game_versions' }

        # Versions
        @{ Function = 'Get-ModrinthVersion'; Parameters = @{ ProjectId = 'sodium'; Loaders = 'fabric'; GameVersions = '1.20.1'; Featured = $true }
           ExpectedMethod = 'GET'; Endpoint = '/v2/project/{id|slug}/version'
           ExpectedUri = "$Base/project/sodium/version?featured=true&game_versions=%5B%221.20.1%22%5D&loaders=%5B%22fabric%22%5D"; Authentication = 'Optional' }
        @{ Function = 'Get-ModrinthVersion'; Parameters = @{ ProjectId = 'sodium'; VersionNumber = '1.0.0' }; ExpectedMethod = 'GET'; Endpoint = '/v2/project/{id|slug}/version/{id|number}'
           ExpectedUri = "$Base/project/sodium/version/1.0.0"; Authentication = 'Optional' }
        @{ Function = 'New-ModrinthVersion'; ExpectedMethod = 'POST'; Endpoint = '/v2/version'
           Parameters = @{ ProjectId = 'AABBCCDD'; Name = 'Version 1.0.0'; VersionNumber = '1.0.0'; GameVersions = '1.20.1'; VersionType = 'release'; Loaders = 'fabric'; FilePath = 'TestDrive:\mod.jar' }
           ExpectedUri = "$Base/version"; Authentication = 'Required'; BodyType = 'Multipart'
           BodyKeys = 'name', 'version_number', 'game_versions', 'version_type', 'loaders', 'project_id', 'dependencies', 'featured', 'file_parts', 'primary_file'
           BodyValues = @{ project_id = 'AABBCCDD'; primary_file = 'file0'; featured = $false }; Parts = 'data', 'file0'; Files = @{ file0 = 'mod.jar' } }
        @{ Function = 'Remove-ModrinthVersion'; Parameters = @{ Id = 'IIJJKKLL' }; ExpectedMethod = 'DELETE'; Endpoint = '/v2/version/{id}'
           ExpectedUri = "$Base/version/IIJJKKLL"; Authentication = 'Required' }
        @{ Function = 'Get-ModrinthVersion'; Parameters = @{ Id = 'IIJJKKLL' }; ExpectedMethod = 'GET'; Endpoint = '/v2/version/{id}'
           ExpectedUri = "$Base/version/IIJJKKLL"; Authentication = 'Optional' }
        @{ Function = 'Set-ModrinthVersion'; Parameters = @{ Id = 'IIJJKKLL'; Name = 'Version 1.0.1'; Changelog = 'Fixed a crash' }; ExpectedMethod = 'PATCH'; Endpoint = '/v2/version/{id}'
           ExpectedUri = "$Base/version/IIJJKKLL"; Authentication = 'Required'; BodyType = 'Json'; BodyKeys = 'name', 'changelog'; BodyValues = @{ changelog = 'Fixed a crash' } }
        @{ Function = 'New-ModrinthVersionFile'; Parameters = @{ Id = 'IIJJKKLL'; FilePath = 'TestDrive:\mod-sources.jar'; FileTypes = @{ 'mod-sources.jar' = 'sources-jar' } }
           ExpectedMethod = 'POST'; Endpoint = '/v2/version/{id}/file'
           ExpectedUri = "$Base/version/IIJJKKLL/file"; Authentication = 'Required'; BodyType = 'Multipart'; BodyKeys = 'file_types'
           Parts = 'data', 'file0'; Files = @{ file0 = 'mod-sources.jar' } }
        @{ Function = 'New-ModrinthVersionSchedule'; Parameters = @{ Id = 'IIJJKKLL'; Time = $ScheduleTime; RequestedStatus = 'listed' }; ExpectedMethod = 'POST'; Endpoint = '/v2/version/{id}/schedule'
           ExpectedUri = "$Base/version/IIJJKKLL/schedule"; Authentication = 'Required'; BodyType = 'Json'; BodyKeys = 'time', 'requested_status'
           BodyValues = @{ time = '2030-01-02T03:04:05Z'; requested_status = 'listed' } }
        @{ Function = 'Get-ModrinthVersion'; Parameters = @{ Ids = 'AABBCCDD', 'EEFFGGHH' }; ExpectedMethod = 'GET'; Endpoint = '/v2/versions'
           ExpectedUri = "$Base/versions?$IdsQuery"; Authentication = 'Optional' }
    )

    $Defaults = @{ BodyType = 'None'; BodyKeys = @(); BodyValues = @{}; Parts = @(); Files = @{}; Response = '{}'; NoRequest = $false; AuthorizationHeader = $null; ImageFile = $null; ImageType = $null; ExpectedUri = $null; Authentication = 'Optional' }
    foreach ($Case in $EndpointTestCases) {
        foreach ($Key in $Defaults.Keys) { if (-not $Case.ContainsKey($Key)) { $Case[$Key] = $Defaults[$Key] } }
    }

    $RequestTestCases   = @($EndpointTestCases | Where-Object { -not $_.NoRequest })
    $RequiredTestCases  = @($RequestTestCases | Where-Object { $_.Authentication -eq 'Required' })
    $OptionalTestCases  = @($RequestTestCases | Where-Object { $_.Authentication -eq 'Optional' })
    $NoneTestCases      = @($RequestTestCases | Where-Object { $_.Authentication -eq 'None' })

    $CsvRows = @(Get-TestEndpointData | Where-Object { $_.Category -ne 'Internal' })
    $CoverageTestCases = @(@{ Cases = $EndpointTestCases; Rows = $CsvRows })

    $RootPath = Get-TestRootPath
    $PublicFunctionNames = @(Get-ChildItem -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath $ModuleName) -ChildPath 'Public') -Filter '*.ps1' -Recurse | ForEach-Object { $_.BaseName } | Sort-Object)
    $ExportedFunctionNames = @((Import-PowerShellDataFile -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath $ModuleName) -ChildPath "$ModuleName.psd1")).FunctionsToExport | Sort-Object)

    $PublicFunctionTestCases = @($PublicFunctionNames | ForEach-Object { @{ Function = $_ } })
    $AliasTestCases = @($ExportedFunctionNames | ForEach-Object {
        @{ Function = $_; AliasName = ($_ -replace '^(\w+)-Modrinth', '$1-Labrinth'); IsPublic = ($PublicFunctionNames -contains $_) }
    })

    # The parameters of the first test case of every public write function
    $WriteFunctionTestCases = @($PublicFunctionNames | Where-Object { $_ -match '^(New|Set|Remove)-' } | ForEach-Object {
        $Name = $_
        $Case = $EndpointTestCases | Where-Object { $_.Function -eq $Name } | Select-Object -First 1
        @{ Function = $Name; Parameters = $(if ($Case) { $Case.Parameters } else { $null }) }
    })
    $RemoveFunctionTestCases = @($PublicFunctionNames | Where-Object { $_ -like 'Remove-*' } | ForEach-Object { @{ Function = $_ } })
}

BeforeAll {
    $TestsPath = $PSScriptRoot; while ($TestsPath -and -not (Test-Path (Join-Path $TestsPath 'TestHelper.ps1'))) { $TestsPath = Split-Path $TestsPath -Parent }
    . (Join-Path $TestsPath 'TestHelper.ps1')
    if (-not $Version) { $Version = Get-TestModuleVersion }
    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    $FakeToken  = 'fake-token-for-tests'
    $Requests   = New-Object -TypeName System.Collections.ArrayList

    # Records the parameters that the functions send to the mocked Invoke-WebRequest
    function Add-TestRequest {
        param ($Method, $Uri, $Headers, $UserAgent, $Body, $ContentType)

        $HeaderCopy = @{}
        if ($Headers) { foreach ($Key in $Headers.Keys) { $HeaderCopy[[string]$Key] = $Headers[$Key] } }

        [void]$Requests.Add([PSCustomObject]@{
            Method      = [string]$Method
            Uri         = $(if ($Uri -is [uri]) { $Uri.OriginalString } else { [string]$Uri })
            Headers     = $HeaderCopy
            UserAgent   = $UserAgent
            Body        = $Body
            ContentType = $ContentType
        })
    }

    # Adds -Confirm:$false to the parameters of the functions that support it
    function Get-TestSplat {
        param ([string]$Function, [hashtable]$Parameters, [switch]$AddWhatIf)

        $Splat = @{}
        if ($Parameters) { foreach ($Key in $Parameters.Keys) { $Splat[$Key] = $Parameters[$Key] } }
        $CommandParameters = (Get-Command -Name $Function).Parameters
        if ($AddWhatIf) { $Splat['WhatIf'] = $true }
        elseif ($CommandParameters.ContainsKey('Confirm')) { $Splat['Confirm'] = $false }
        return $Splat
    }

    function ConvertTo-TestSecureString {
        param ([string]$Text)
        $SecureString = New-Object -TypeName System.Security.SecureString
        foreach ($Character in $Text.ToCharArray()) { $SecureString.AppendChar($Character) }
        $SecureString.MakeReadOnly()
        return $SecureString
    }

    function ConvertFrom-TestSecureString {
        param ([securestring]$SecureString)
        $Bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecureString)
        try     { [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($Bstr) }
        finally { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($Bstr) }
    }

    # Splits a multipart/form-data body into its parts, ISO-8859-1 maps every byte to one character so binary content is kept
    function ConvertFrom-TestMultipartBody {
        param ([byte[]]$Body, [string]$ContentType)

        $Boundary   = [regex]::Match($ContentType, '^multipart/form-data; boundary=(.+)$').Groups[1].Value
        $Latin1     = [System.Text.Encoding]::GetEncoding(28591)
        $Sections   = [regex]::Split($Latin1.GetString($Body), [regex]::Escape("--$Boundary"))

        foreach ($Section in $Sections[1..($Sections.Count - 2)]) {
            $Section    = $Section.Substring(2, $Section.Length - 4)
            $HeaderEnd  = $Section.IndexOf("`r`n`r`n")
            $HeaderText = $Section.Substring(0, $HeaderEnd)
            $Bytes      = $Latin1.GetBytes($Section.Substring($HeaderEnd + 4))

            [PSCustomObject]@{
                Name        = [regex]::Match($HeaderText, '(?<![a-z])name="([^"]*)"').Groups[1].Value
                FileName    = $(if ($HeaderText -match 'filename="([^"]*)"') { $Matches[1] } else { $null })
                ContentType = [regex]::Match($HeaderText, '(?m)^Content-Type: (.+)$').Groups[1].Value
                Bytes       = $Bytes
                Text        = [System.Text.Encoding]::UTF8.GetString($Bytes)
            }
        }
    }

    function Get-TestSortedText {
        param ([object[]]$Value)
        return (@($Value | Sort-Object) -join ',')
    }

    # Asserts that the JSON text contains the key with the JSON value, the text is used because PowerShell 7 converts dates
    function Assert-TestJsonValue {
        param ([string]$Json, [hashtable]$Values)
        foreach ($Key in $Values.Keys) {
            $Expected = '"' + $Key + '":' + (ConvertTo-Json -InputObject $Values[$Key] -Compress)
            $Json.Contains($Expected) | Should -BeTrue -Because "the JSON $Json must contain $Expected"
        }
    }

    $TestFiles = @{
        'icon.png'          = [byte[]](0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x01, 0x02)
        'screenshot.png'    = [byte[]](0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x03, 0x04)
        'avatar.jpg'        = [byte[]](0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46)
        'mod.jar'           = [byte[]](0x50, 0x4B, 0x03, 0x04, 0x00, 0xFF, 0x0D, 0x0A, 0x2D, 0x2D)
        'mod-sources.jar'   = [byte[]](0x50, 0x4B, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08)
    }
    foreach ($Name in $TestFiles.Keys) { [System.IO.File]::WriteAllBytes((Join-Path -Path $TestDrive -ChildPath $Name), $TestFiles[$Name]) }
}

AfterAll { Remove-TestModule -ModuleName $ModuleName }

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ PublicFunctions ]" {

    BeforeEach {
        $Requests.Clear()
        Remove-ModrinthAPIKey -Confirm:$false -WarningAction SilentlyContinue
        Add-ModrinthBaseURI
        Mock -ModuleName $ModuleName Start-Sleep {}
        Mock -ModuleName $ModuleName Invoke-WebRequest {
            Add-TestRequest -Method $Method -Uri $Uri -Headers $Headers -UserAgent $UserAgent -Body $Body -ContentType $ContentType
            ConvertTo-TestWebResponse -Content '{}'
        }
    }

    AfterAll {
        Remove-ModrinthAPIKey -Confirm:$false -WarningAction SilentlyContinue
    }

    Context 'Endpoint coverage' {

        It 'Has a test case for every endpoint of docs\Endpoints.csv that is not Internal' -ForEach $CoverageTestCases {
            $Rows.Count | Should -BeGreaterThan 0
            $Missing = @($Rows | Where-Object {
                $Row = $_
                -not ($Cases | Where-Object { $_.Function -eq $Row.Function -and $_.ExpectedMethod -eq $Row.Method -and $_.Endpoint -eq $Row.EndpointUri })
            } | ForEach-Object { "$($_.Method) $($_.EndpointUri) $($_.Function)" })
            $Missing | Should -BeNullOrEmpty -Because 'every endpoint needs a dispatch test case'
        }

        It 'Has no test case for an endpoint that is not in docs\Endpoints.csv' -ForEach $CoverageTestCases {
            $Unknown = @($Cases | Where-Object {
                $Case = $_
                -not ($Rows | Where-Object { $_.Function -eq $Case.Function -and $_.Method -eq $Case.ExpectedMethod -and $_.EndpointUri -eq $Case.Endpoint })
            } | ForEach-Object { "$($_.ExpectedMethod) $($_.Endpoint) $($_.Function)" })
            $Unknown | Should -BeNullOrEmpty
            $Cases.Count | Should -Be $Rows.Count
        }

    }

    Context 'Request of <Function> for <ExpectedMethod> <Endpoint>' -ForEach $RequestTestCases {

        It 'Sends one <ExpectedMethod> request to <ExpectedUri>' {
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                Add-TestRequest -Method $Method -Uri $Uri -Headers $Headers -UserAgent $UserAgent -Body $Body -ContentType $ContentType
                ConvertTo-TestWebResponse -Content $Response
            }
            Add-ModrinthAPIKey -ApiKey $FakeToken
            $Splat = Get-TestSplat -Function $Function -Parameters $Parameters

            $null = & $Function @Splat

            $Requests.Count | Should -Be 1
            $Requests[0].Method | Should -Be $ExpectedMethod
            $Requests[0].Uri | Should -BeExactly $ExpectedUri
            $Requests[0].UserAgent | Should -BeLike 'Celerium.Modrinth/*'
        }

        It 'Sends the expected Authorization header (<Authentication>)' {
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                Add-TestRequest -Method $Method -Uri $Uri -Headers $Headers -UserAgent $UserAgent -Body $Body -ContentType $ContentType
                ConvertTo-TestWebResponse -Content $Response
            }
            Add-ModrinthAPIKey -ApiKey $FakeToken
            $Splat = Get-TestSplat -Function $Function -Parameters $Parameters

            $null = & $Function @Splat

            if ($Authentication -eq 'None') {
                $Requests[0].Headers['Authorization'] | Should -Not -Be $FakeToken
                $Requests[0].Headers['Authorization'] | Should -BeExactly $AuthorizationHeader
            }
            else {
                $Requests[0].Headers['Authorization'] | Should -BeExactly $FakeToken
            }
        }

        It 'Sends the expected <BodyType> body' {
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                Add-TestRequest -Method $Method -Uri $Uri -Headers $Headers -UserAgent $UserAgent -Body $Body -ContentType $ContentType
                ConvertTo-TestWebResponse -Content $Response
            }
            Add-ModrinthAPIKey -ApiKey $FakeToken
            $Splat = Get-TestSplat -Function $Function -Parameters $Parameters

            $null = & $Function @Splat

            $Request = $Requests[0]
            switch ($BodyType) {
                'None' {
                    $Request.Body | Should -BeNullOrEmpty
                    $Request.ContentType | Should -BeNullOrEmpty
                }
                'Json' {
                    $Request.ContentType | Should -BeExactly 'application/json; charset=utf-8'
                    $Json = [System.Text.Encoding]::UTF8.GetString([byte[]]$Request.Body)
                    Get-TestSortedText -Value (ConvertFrom-Json -InputObject $Json).PSObject.Properties.Name | Should -Be (Get-TestSortedText -Value $BodyKeys)
                    Assert-TestJsonValue -Json $Json -Values $BodyValues
                }
                'Form' {
                    $Request.ContentType | Should -BeExactly 'application/x-www-form-urlencoded'
                    $Form = @{}
                    foreach ($Pair in ([System.Text.Encoding]::UTF8.GetString([byte[]]$Request.Body) -split '&')) {
                        $KeyValue = $Pair -split '=', 2
                        $Form[[System.Uri]::UnescapeDataString($KeyValue[0])] = [System.Uri]::UnescapeDataString($KeyValue[1])
                    }
                    Get-TestSortedText -Value $Form.Keys | Should -Be (Get-TestSortedText -Value $BodyKeys)
                    foreach ($Key in $BodyValues.Keys) { $Form[$Key] | Should -BeExactly $BodyValues[$Key] }
                }
                'Multipart' {
                    $Request.ContentType | Should -Match '^multipart/form-data; boundary=\S+$'
                    $BodyParts = @(ConvertFrom-TestMultipartBody -Body ([byte[]]$Request.Body) -ContentType $Request.ContentType)
                    @($BodyParts | ForEach-Object { $_.Name }) -join ',' | Should -Be (@($Parts) -join ',')

                    $DataPart = $BodyParts | Where-Object { $_.Name -eq 'data' }
                    $DataPart.ContentType | Should -BeExactly 'application/json'
                    Get-TestSortedText -Value (ConvertFrom-Json -InputObject $DataPart.Text).PSObject.Properties.Name | Should -Be (Get-TestSortedText -Value $BodyKeys)
                    Assert-TestJsonValue -Json $DataPart.Text -Values $BodyValues

                    foreach ($PartName in $Files.Keys) {
                        $FilePart = $BodyParts | Where-Object { $_.Name -eq $PartName }
                        $FilePart.FileName | Should -BeExactly $Files[$PartName]
                        [System.Convert]::ToBase64String($FilePart.Bytes) | Should -BeExactly ([System.Convert]::ToBase64String($TestFiles[$Files[$PartName]]))
                    }
                }
                'Image' {
                    $Request.ContentType | Should -BeExactly $ImageType
                    [System.Convert]::ToBase64String([byte[]]$Request.Body) | Should -BeExactly ([System.Convert]::ToBase64String($TestFiles[$ImageFile]))
                }
                default { throw "Unknown body type [ $BodyType ]" }
            }
        }

    }

    Context 'Authentication of <Function> for <ExpectedMethod> <Endpoint> (Required)' -ForEach $RequiredTestCases {

        It 'Throws before any request when no token is set' {
            $Splat = Get-TestSplat -Function $Function -Parameters $Parameters
            { & $Function @Splat } | Should -Throw '*requires a token*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

    Context 'Authentication of <Function> for <ExpectedMethod> <Endpoint> (Optional)' -ForEach $OptionalTestCases {

        It 'Sends no Authorization header when no token is set' {
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                Add-TestRequest -Method $Method -Uri $Uri -Headers $Headers -UserAgent $UserAgent -Body $Body -ContentType $ContentType
                ConvertTo-TestWebResponse -Content $Response
            }
            $Splat = Get-TestSplat -Function $Function -Parameters $Parameters

            $null = & $Function @Splat

            $Requests.Count | Should -Be 1
            $Requests[0].Headers.ContainsKey('Authorization') | Should -BeFalse
        }

    }

    Context 'Authentication of <Function> for <ExpectedMethod> <Endpoint> (None)' -ForEach $NoneTestCases {

        It 'Never sends the token even when no token is set' {
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                Add-TestRequest -Method $Method -Uri $Uri -Headers $Headers -UserAgent $UserAgent -Body $Body -ContentType $ContentType
                ConvertTo-TestWebResponse -Content $Response
            }
            $Splat = Get-TestSplat -Function $Function -Parameters $Parameters

            $null = & $Function @Splat

            $Requests[0].Headers['Authorization'] | Should -BeExactly $AuthorizationHeader
        }

    }

    Context 'Get-ModrinthApiInformation' {

        It 'Returns the API information from the root of the API host' {
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                Add-TestRequest -Method $Method -Uri $Uri -Headers $Headers
                ConvertTo-TestWebResponse -Content '{"about":"Welcome traveler!","name":"modrinth-labrinth","version":"2.7.0"}'
            }
            $Result = Get-ModrinthApiInformation
            $Result.name | Should -BeExactly 'modrinth-labrinth'
            $Result.version | Should -BeExactly '2.7.0'
            $Requests[0].Uri | Should -BeExactly 'https://api.modrinth.com/'
        }

        It 'Uses the root of the staging API host' {
            Add-ModrinthBaseURI -Environment Staging
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                Add-TestRequest -Method $Method -Uri $Uri -Headers $Headers
                ConvertTo-TestWebResponse -Content '{"name":"modrinth-labrinth"}'
            }
            $null = Get-ModrinthApiInformation
            $Requests[0].Uri | Should -BeExactly 'https://staging-api.modrinth.com/'
        }

        It 'Writes an error when the API host returns <Name>' -ForEach @(
            @{ Name = 'an HTML page';         Content = '<!DOCTYPE html><html><body>Documentation</body></html>'; ResponseType = 'text/html' }
            @{ Name = 'an empty response';    Content = $null; ResponseType = $null }
            @{ Name = 'JSON without a name';  Content = '{"about":"Welcome"}'; ResponseType = 'application/json' }
        ) {
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                $ResponseHeaders = @{}
                if ($ResponseType) { $ResponseHeaders['Content-Type'] = $ResponseType }
                ConvertTo-TestWebResponse -Content $Content -Headers $ResponseHeaders
            }
            { Get-ModrinthApiInformation -ErrorAction Stop } | Should -Throw '*did not return the API information*'
            Get-ModrinthApiInformation -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

    }

    Context 'Get-ModrinthOAuthAuthorizationUri' {

        It 'Builds the authorization URL without sending a request' {
            $Result = Get-ModrinthOAuthAuthorizationUri -ClientId 'AABBCCDD' -RedirectUri 'https://localhost:8080/callback' -Scope 'USER_READ', 'PROJECT_READ' -State 'fake-state-for-tests'

            $Result.Uri | Should -BeExactly 'https://modrinth.com/auth/authorize?response_type=code&client_id=AABBCCDD&scope=USER_READ+PROJECT_READ&redirect_uri=https%3A%2F%2Flocalhost%3A8080%2Fcallback&state=fake-state-for-tests'
            $Result.State | Should -BeExactly 'fake-state-for-tests'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It 'Creates a random State when no State is given' {
            $First  = Get-ModrinthOAuthAuthorizationUri -ClientId 'AABBCCDD' -RedirectUri 'https://localhost:8080/callback' -Scope 'USER_READ'
            $Second = Get-ModrinthOAuthAuthorizationUri -ClientId 'AABBCCDD' -RedirectUri 'https://localhost:8080/callback' -Scope 'USER_READ'

            $First.State | Should -Match '^[0-9a-f]{64}$'
            $Second.State | Should -Match '^[0-9a-f]{64}$'
            $First.State | Should -Not -Be $Second.State
            $First.Uri | Should -BeLike "*&state=$($First.State)"
        }

        It 'Joins the scopes with + & splits scopes that are separated by spaces, commas, or +' {
            $Result = Get-ModrinthOAuthAuthorizationUri -ClientId 'AABBCCDD' -RedirectUri 'https://localhost:8080/callback' -Scope 'USER_READ PROJECT_READ', 'VERSION_READ,ANALYTICS+PAYOUTS_READ' -State 'x'
            $Result.Uri | Should -BeLike '*&scope=USER_READ+PROJECT_READ+VERSION_READ+ANALYTICS+PAYOUTS_READ&*'
        }

        It 'Url encodes the client ID, redirect URI, & State' {
            $Result = Get-ModrinthOAuthAuthorizationUri -ClientId 'a b' -RedirectUri 'https://localhost/callback?x=1&y=2' -Scope 'USER_READ' -State 'state&value'
            $Result.Uri | Should -BeLike '*client_id=a%20b&*'
            $Result.Uri | Should -BeLike '*redirect_uri=https%3A%2F%2Flocalhost%2Fcallback%3Fx%3D1%26y%3D2&*'
            $Result.Uri | Should -BeLike '*&state=state%26value'
        }

        It 'Appends the query to an authorization URI that has a query' {
            $Result = Get-ModrinthOAuthAuthorizationUri -ClientId 'AABBCCDD' -RedirectUri 'https://localhost:8080/callback' -Scope 'USER_READ' -State 'x' -AuthorizationUri 'https://staging.modrinth.com/auth/authorize?lang=en'
            $Result.Uri | Should -BeLike 'https://staging.modrinth.com/auth/authorize?lang=en&response_type=code&*'
        }

        It 'Rejects an authorization URI that is not https' {
            { Get-ModrinthOAuthAuthorizationUri -ClientId 'AABBCCDD' -RedirectUri 'https://localhost:8080/callback' -Scope 'USER_READ' -AuthorizationUri 'http://modrinth.com/auth/authorize' } | Should -Throw '*https*'
        }

    }

    Context 'New-ModrinthOAuthToken' {

        BeforeEach {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                Add-TestRequest -Method $Method -Uri $Uri -Headers $Headers -UserAgent $UserAgent -Body $Body -ContentType $ContentType
                ConvertTo-TestWebResponse -Content '{"access_token":"fake-access-token-for-tests","token_type":"Bearer","expires_in":3600}'
            }
            $TokenParams = @{
                Code            = 'fake-code-for-tests'
                ClientId        = 'AABBCCDD'
                RedirectUri     = 'https://localhost:8080/callback'
                ClientSecret    = ConvertTo-TestSecureString -Text 'fake-client-secret-for-tests'
                Confirm         = $false
            }
        }

        It 'Sends the client secret as the Authorization header instead of the token' {
            $null = New-ModrinthOAuthToken @TokenParams

            $Requests[0].Method | Should -Be 'POST'
            $Requests[0].Uri | Should -BeExactly 'https://api.modrinth.com/_internal/oauth/token'
            $Requests[0].Headers['Authorization'] | Should -BeExactly 'fake-client-secret-for-tests'
            $Requests[0].Headers['Authorization'] | Should -Not -BeLike '*Bearer*'
            $Requests[0].Headers['Authorization'] | Should -Not -BeLike "*$FakeToken*"
        }

        It 'Sends the authorization code in an url encoded form' {
            $null = New-ModrinthOAuthToken @TokenParams

            $Requests[0].ContentType | Should -BeExactly 'application/x-www-form-urlencoded'
            [System.Text.Encoding]::UTF8.GetString([byte[]]$Requests[0].Body) | Should -BeExactly 'client_id=AABBCCDD&code=fake-code-for-tests&grant_type=authorization_code&redirect_uri=https%3A%2F%2Flocalhost%3A8080%2Fcallback'
        }

        It 'Returns the access token as a SecureString with its expiry' {
            $Before = (Get-Date).ToUniversalTime()
            $Result = New-ModrinthOAuthToken @TokenParams
            $After = (Get-Date).ToUniversalTime()

            $Result.AccessToken | Should -BeOfType [securestring]
            ConvertFrom-TestSecureString -SecureString $Result.AccessToken | Should -BeExactly 'fake-access-token-for-tests'
            $Result.TokenType | Should -BeExactly 'Bearer'
            $Result.ExpiresIn | Should -Be 3600
            $Result.ExpiresAt | Should -BeGreaterOrEqual $Before.AddSeconds(3600)
            $Result.ExpiresAt | Should -BeLessOrEqual $After.AddSeconds(3600)
            ($Result | Out-String) | Should -Not -BeLike '*fake-access-token-for-tests*'
        }

        It 'Does not keep the code, client secret, or tokens in the debug variable' {
            $null = New-ModrinthOAuthToken @TokenParams

            $DebugParams = Get-Variable -Name 'Invoke_ModrinthRequest_Parameters' -Scope Global -ValueOnly
            $DebugParams.Body | Should -BeExactly '*******'
            $DebugParams.Headers['Authorization'] | Should -BeExactly '*******'
            $Json = ConvertTo-Json -InputObject $DebugParams -Depth 10
            foreach ($Secret in 'fake-code-for-tests', 'fake-client-secret-for-tests', 'fake-access-token-for-tests', $FakeToken) {
                $Json | Should -Not -BeLike "*$Secret*"
            }
        }

        It 'Does not change the module token' {
            $null = New-ModrinthOAuthToken @TokenParams
            Get-ModrinthAPIKey -AsPlainText | Should -BeExactly $FakeToken
        }

        It 'Throws when the response has no access token' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { ConvertTo-TestWebResponse -Content '{"token_type":"Bearer"}' }
            { New-ModrinthOAuthToken @TokenParams } | Should -Throw '*did not contain an access token*'
        }

        It 'Throws an API error that contains no secrets' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { throw (New-TestHttpError -StatusCode 400 -Body '{"error":"invalid_request","description":"The code is not valid"}') }

            $Caught = $null
            try { $null = New-ModrinthOAuthToken @TokenParams } catch { $Caught = $_ }

            $Caught | Should -Not -BeNullOrEmpty
            $Caught.FullyQualifiedErrorId | Should -BeLike 'ModrinthApi.400*'
            $Caught.Exception.Message | Should -BeLike '*invalid_request - The code is not valid*'
            $Text = ($Caught | Out-String) + $Caught.Exception.ToString()
            foreach ($Secret in 'fake-code-for-tests', 'fake-client-secret-for-tests', $FakeToken) {
                $Text | Should -Not -BeLike "*$Secret*"
            }
        }

        It 'Sends nothing with -WhatIf' {
            $TokenParams.Remove('Confirm')
            New-ModrinthOAuthToken @TokenParams -WhatIf
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

    Context 'Exported functions' {

        It 'Exports the public function <Function>' -ForEach $PublicFunctionTestCases {
            (Get-Module -Name $ModuleName).ExportedFunctions.Keys | Should -Contain $Function
        }

        It 'Resolves the alias <AliasName> to <Function>' -ForEach $AliasTestCases {
            $Alias = Get-Alias -Name $AliasName -ErrorAction SilentlyContinue
            $Alias | Should -Not -BeNullOrEmpty
            $Alias.ResolvedCommandName | Should -BeExactly $Function
            $Alias.ModuleName | Should -Be $ModuleName
            if ($IsPublic) {
                @(Get-Alias -Definition $Function -ErrorAction SilentlyContinue | ForEach-Object { $_.Name }) | Should -Be @($AliasName)
            }
        }

    }

    Context 'Write function <Function>' -ForEach $WriteFunctionTestCases {

        It 'Supports ShouldProcess' {
            $Command = Get-Command -Name $Function
            $Command.Parameters.ContainsKey('WhatIf') | Should -BeTrue
            $Command.Parameters.ContainsKey('Confirm') | Should -BeTrue
            $Binding = $Command.ScriptBlock.Attributes | Where-Object { $_ -is [System.Management.Automation.CmdletBindingAttribute] }
            $Binding.SupportsShouldProcess | Should -BeTrue
        }

        It 'Sends no request with -WhatIf' {
            $Parameters | Should -Not -BeNullOrEmpty -Because 'every write function needs an endpoint test case'
            Add-ModrinthAPIKey -ApiKey $FakeToken
            $Splat = Get-TestSplat -Function $Function -Parameters $Parameters -AddWhatIf

            $null = & $Function @Splat

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

    Context 'Remove function <Function>' -ForEach $RemoveFunctionTestCases {

        It 'Has the High ConfirmImpact' {
            $Binding = (Get-Command -Name $Function).ScriptBlock.Attributes | Where-Object { $_ -is [System.Management.Automation.CmdletBindingAttribute] }
            $Binding.ConfirmImpact | Should -Be 'High'
        }

    }

    Context 'New-ModrinthUserPayout' {

        It 'Sends nothing with -WhatIf' {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            New-ModrinthUserPayout -Id 'my_user' -Amount 10 -WhatIf
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
            $Requests.Count | Should -Be 0
        }

        It 'Has the High ConfirmImpact' {
            $Binding = (Get-Command -Name 'New-ModrinthUserPayout').ScriptBlock.Attributes | Where-Object { $_ -is [System.Management.Automation.CmdletBindingAttribute] }
            $Binding.ConfirmImpact | Should -Be 'High'
        }

    }

}
