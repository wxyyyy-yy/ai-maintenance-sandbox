Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$errors = [System.Collections.Generic.List[string]]::new()

$requiredFiles = @(
    'README.md',
    'AGENTS.md',
    'MAINTENANCE.md',
    'scripts/verify.ps1',
    '.github/workflows/verify.yml',
    '.github/pull_request_template.md',
    '.gitignore',
    '.gitattributes'
)
foreach ($relativePath in $requiredFiles) {
    $path = Join-Path $repoRoot $relativePath
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        $errors.Add("Missing required file: $relativePath")
    }
}

$utf8Strict = [System.Text.UTF8Encoding]::new($false, $true)
$secretPatterns = @(
    ('gh' + '[pousr]_[A-Za-z0-9]{36,}'),
    ('github_pat_' + '[A-Za-z0-9_]{20,}'),
    ('sk-' + '[A-Za-z0-9_-]{20,}'),
    ('-----BEGIN ' + '(?:RSA |EC |OPENSSH )?PRIVATE KEY-----')
)
$conflictPattern = '(?m)^(?:<{7}|={7}|>{7})(?:\s|$)'
$checked = 0

$files = Get-ChildItem -LiteralPath $repoRoot -Recurse -File -Force | Where-Object {
    $_.FullName -notmatch '[\\/]\.git(?:[\\/]|$)'
}
foreach ($file in $files) {
    $relativePath = [System.IO.Path]::GetRelativePath($repoRoot, $file.FullName).Replace('\', '/')
    $checked++
    try {
        $text = [System.IO.File]::ReadAllText($file.FullName, $utf8Strict)
    } catch {
        $errors.Add("Not valid UTF-8 text: $relativePath")
        continue
    }
    if ($text.Contains([char]0xFFFD)) {
        $errors.Add("Replacement character found (possible encoding problem): $relativePath")
    }
    if ([regex]::IsMatch($text, $conflictPattern)) {
        $errors.Add("Merge conflict marker found: $relativePath")
    }
    foreach ($pattern in $secretPatterns) {
        if ([regex]::IsMatch($text, $pattern)) {
            $errors.Add("Potential credential pattern found: $relativePath")
            break
        }
    }
}

if ($errors.Count -gt 0) {
    foreach ($message in $errors) { Write-Host "FAIL $message" }
    Write-Host "RESULT: FAIL ($($errors.Count) issue(s))"
    exit 1
}

Write-Host "PASS required files ($($requiredFiles.Count))"
Write-Host "PASS UTF-8 readability ($checked file(s))"
Write-Host 'PASS no merge conflict markers'
Write-Host 'PASS no obvious credential patterns'
Write-Host 'RESULT: PASS'
exit 0
