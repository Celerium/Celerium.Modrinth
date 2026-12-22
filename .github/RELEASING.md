# Releasing Celerium.Modrinth

Every publication of the module to the PowerShell Gallery runs the same release logic in
[release.yml](workflows/release.yml). Because the publish step only runs inside that
workflow, a published version always gets its GitHub release (with the built module as a zip) & its
`CHANGELOG.md` entry. The build output itself is not committed to the repository.

## Starting a release

Releases are started by a version tag or manually, merging a new `ModuleVersion` to `main` only runs a dry run:

- Push a `v<ModuleVersion>` tag (such as `v1.0.0`)
- GitHub: **Actions > Release > Run workflow** (`dry_run` is on by default)
- From a workstation: `./build/Publish-CeleriumModule.ps1 -Wait` (requires the GitHub CLI)

`./build/Publish-CeleriumModule.ps1 -NuGetApiKey ...` (direct publishing) refuses to run outside GitHub Actions.

## What the release workflow does

1. **CI** - validates the generated files & runs the tests on Windows PowerShell 5.1 & PowerShell 7+ on Windows, Linux, & macOS
2. **Build** - `build/Celerium.Modrinth/<Version>/` with only the `.psd1` & `.psm1`, then tests the built module
3. **State** - [Get-ReleaseState.ps1](../build/workflows/Get-ReleaseState.ps1) checks the Gallery, the tag, the GitHub release, & the changelog. It fails when
   - the `v<Version>` tag already exists on a different commit, or
   - the version is already in the Gallery with a different `.psm1` than this build (SHA256)
4. **Publish** - to the PowerShell Gallery (skipped when this exact build is already published)
5. **GitHub release** - `v<Version>` with generated notes & the built module as a zip, only after a successful publish (skipped when it exists)
6. **Changelog** - [Update-Changelog.ps1](../build/workflows/Update-Changelog.ps1) adds the release notes to `CHANGELOG.md`, which is committed to the default branch with `[skip ci]` (skipped when already done)

Every step is skipped when it is already done, so a failed run can be re-run safely without duplicate
publications, releases, or changelog entries. Releases run one at a time (`concurrency: release-<repository>`).

## Steps

1. Increase `ModuleVersion` in `Celerium.Modrinth/Celerium.Modrinth.psd1` ([semantic versioning](https://semver.org))
2. Run the checks locally (`./build/Invoke-PesterTests.ps1`, `./build/Invoke-ModuleBuild.ps1`, `./build/Invoke-PesterTests.ps1 -BuildTarget built`)
3. Merge to `main`, then run the **Release** workflow with `dry_run` on to validate, then again with `dry_run` off to release
4. Check the GitHub release, the Gallery page, & the `release: v<Version>` commit on `main`

## Required secrets & permissions

| Setting                         | Purpose                                                                                     |
|---------------------------------|---------------------------------------------------------------------------------------------|
| `PSGALLERY_API_KEY` secret      | PowerShell Gallery API key scoped to push `Celerium.Modrinth` only. Never printed to the log |
| `GITHUB_TOKEN` `contents: write`| Creates the tag & release & pushes the changelog commit (set by the workflows)               |
| Branch protection               | Allow `github-actions[bot]` to push to `main`, or the changelog step fails (re-run after allowing it) |
| GitHub CLI (`gh`)               | Only for `./build/Publish-CeleriumModule.ps1` on a workstation (`gh auth login`)             |

Workflows use the minimum permissions they need, every other workflow is `contents: read` except the
documentation & changelog workflows, which commit generated files.

## Recovery

| Problem                                         | Fix                                                                     |
|-------------------------------------------------|-------------------------------------------------------------------------|
| The changelog commit could not be pushed        | Re-run the workflow, publishing & the release are skipped               |
| The tag exists on another commit                | Increase `ModuleVersion`, a version is never moved to a new commit      |
| The version is published with different content | Increase `ModuleVersion`, a Gallery version cannot be replaced          |
| The Release workflow completed successfully     | The [ChangeLog](workflows/changelog.yml) workflow adds its entry        |
