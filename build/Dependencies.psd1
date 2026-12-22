# Pinned versions of the modules used to build, test, & document Celerium.Modrinth
#
# The CI & release workflows install exactly these versions so that a new release of a dependency
# cannot silently change a build. Run ./build/Install-Prerequisites.ps1 -Latest to test the latest
# stable versions, then update the versions below in a pull request
@{
    Modules = @{
        'ModuleBuilder'                 = '3.2.18'
        'Pester'                        = '6.3.0'
        'PSScriptAnalyzer'              = '1.25.0'
        'Microsoft.PowerShell.PlatyPS'  = '1.0.4'
        'Microsoft.PowerShell.PSResourceGet' = '1.3.1'
        'powershell-yaml'               = '0.4.12'
    }
}
