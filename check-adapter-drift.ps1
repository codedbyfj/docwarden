# Verifies every adapter still points at skills/docwarden/SKILL.md instead of
# having its own copy of the rules pasted in (which would drift over time).
# Run this in CI or before committing changes to the docwarden package.

$ErrorActionPreference = 'Stop'

$Canonical = 'skills/docwarden/SKILL.md'
$Fail = 0

if (-not (Test-Path $Canonical)) {
    Write-Error "Missing canonical file: $Canonical"
    exit 1
}

$Adapters = @(
    '.agents/rules/docwarden.md',
    '.opencode/command/docwarden.md',
    '.github/prompts/docwarden.prompt.md',
    '.cursor/commands/docwarden.md',
    '.antigravity/workflows/docwarden.md',
    'commands/docwarden.md'
)

foreach ($f in $Adapters) {
    if (-not (Test-Path $f)) {
        Write-Host "MISSING adapter: $f"
        $Fail = 1
        continue
    }
    if (-not (Select-String -Path $f -Pattern 'skills/docwarden/SKILL\.md' -Quiet)) {
        Write-Host "DRIFT: $f no longer references the canonical file"
        $Fail = 1
    }
}

if ($Fail -eq 0) {
    Write-Host "All adapters point at $Canonical. No drift."
} else {
    Write-Host "Fix the files above so they reference $Canonical instead of duplicating rules."
}

$Manifests = @(
    'plugin.json',
    '.claude-plugin/plugin.json',
    '.codex-plugin/plugin.json',
    '.devin-plugin/plugin.json'
)

foreach ($f in $Manifests) {
    if (-not (Test-Path $f)) {
        Write-Host "MISSING manifest: $f"
        $Fail = 1
        continue
    }
    if (-not (Select-String -Path $f -Pattern 'Bootstraps AGENTS\.md' -Quiet)) {
        Write-Host "DRIFT: $f no longer matches the canonical plugin description"
        $Fail = 1
    }
}

exit $Fail
