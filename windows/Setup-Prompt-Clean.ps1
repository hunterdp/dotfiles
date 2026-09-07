$ErrorActionPreference = 'Stop'

$LocalAppData = [Environment]::GetFolderPath('LocalApplicationData')
$DocumentsPath = [Environment]::GetFolderPath('MyDocuments')

$SharedPromptDir = Join-Path $LocalAppData 'PowerShellPrompt'
$SharedPromptFile = Join-Path $SharedPromptDir 'prompt.ps1'

$PS5ProfilePath = Join-Path $DocumentsPath 'WindowsPowerShell\Microsoft.PowerShell_profile.ps1'
$PS7ProfilePath = Join-Path $DocumentsPath 'PowerShell\Microsoft.PowerShell_profile.ps1'

$BlockStart = '# >>> PowerShellPrompt >>>'
$BlockEnd = '# <<< PowerShellPrompt <<<'
$LegacySourceLine = '. "' + $SharedPromptFile + '"'

$PromptFunction = @'
function global:prompt {
    $topCorner = [char]0x250C + [char]0x2500 + [char]0x2500
    $bottomCorner = [char]0x2514 + [char]0x2500

    Write-Host $topCorner -NoNewline -ForegroundColor DarkCyan
    Write-Host $env:USERNAME -NoNewline -ForegroundColor DarkMagenta
    Write-Host "@$env:COMPUTERNAME " -NoNewline -ForegroundColor DarkMagenta
    Write-Host $PWD.Path -NoNewline -ForegroundColor DarkCyan

    return "`n$bottomCorner`$ "
}
'@

$SourceBlock = @"
$BlockStart
`$promptScript = Join-Path `$env:LOCALAPPDATA 'PowerShellPrompt\prompt.ps1'

if (Test-Path -LiteralPath `$promptScript) {
    . `$promptScript
}
$BlockEnd
"@.Trim()

function Write-Utf8BomFile {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path,

        [Parameter(Mandatory = $true)]
        [string]$Content
    )

    $parent = Split-Path -Path $Path -Parent

    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }

    $utf8Bom = New-Object System.Text.UTF8Encoding($true)
    [System.IO.File]::WriteAllText($Path, $Content, $utf8Bom)
}

function Set-PromptProfile {
    param(
        [Parameter(Mandatory = $true)]
        [string]$ProfilePath
    )

    $profileDirectory = Split-Path -Path $ProfilePath -Parent

    if (-not (Test-Path -LiteralPath $profileDirectory)) {
        New-Item -ItemType Directory -Path $profileDirectory -Force | Out-Null
    }

    if (Test-Path -LiteralPath $ProfilePath) {
        $existingContent = Get-Content -LiteralPath $ProfilePath -Raw
    }
    else {
        $existingContent = ''
    }

    $legacyPattern = '(?m)^' + [regex]::Escape($LegacySourceLine) + '\r?\n?'
    $existingContent = [regex]::Replace(
        $existingContent,
        $legacyPattern,
        ''
    )

    $managedBlockPattern = '(?ms)^# >>> PowerShellPrompt >>>.*?^# <<< PowerShellPrompt <<<\r?\n?'
    $existingContent = [regex]::Replace(
        $existingContent,
        $managedBlockPattern,
        ''
    ).Trim()

    if ([string]::IsNullOrWhiteSpace($existingContent)) {
        $newContent = $SourceBlock + [Environment]::NewLine
    }
    else {
        $newContent = $existingContent +
            [Environment]::NewLine +
            [Environment]::NewLine +
            $SourceBlock +
            [Environment]::NewLine
    }

    Write-Utf8BomFile -Path $ProfilePath -Content $newContent

    Write-Host "Configured profile: $ProfilePath" -ForegroundColor Green
}

try {
    Write-Host 'Configuring shared Kali-style PowerShell prompt...' -ForegroundColor Cyan
    Write-Host "Prompt location: $SharedPromptFile" -ForegroundColor DarkGray

    New-Item -ItemType Directory -Path $SharedPromptDir -Force | Out-Null

    Write-Utf8BomFile -Path $SharedPromptFile -Content $PromptFunction
    Write-Host "Created prompt script: $SharedPromptFile" -ForegroundColor Green

    Write-Host ''
    Write-Host 'Configuring Windows PowerShell 5.1 profile...' -ForegroundColor Cyan
    Set-PromptProfile -ProfilePath $PS5ProfilePath

    Write-Host ''
    Write-Host 'Configuring PowerShell 7+ profile...' -ForegroundColor Cyan
    Set-PromptProfile -ProfilePath $PS7ProfilePath

    Write-Host ''
    Write-Host 'Setup complete.' -ForegroundColor Green
    Write-Host "Shared prompt: $SharedPromptFile" -ForegroundColor White
    Write-Host "Windows PowerShell profile: $PS5ProfilePath" -ForegroundColor White
    Write-Host "PowerShell 7 profile: $PS7ProfilePath" -ForegroundColor White
    Write-Host ''
    Write-Host 'Close and reopen PowerShell, or reload the current profile with:' -ForegroundColor White
    Write-Host '  . $PROFILE' -ForegroundColor Gray
}
catch {
    Write-Host "Setup failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
