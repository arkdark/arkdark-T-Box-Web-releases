<#
.SYNOPSIS
    Publica um novo release no repositório de releases do T-Box Web.

.DESCRIPTION
    Copia o binário .exe compilado, gera checksum SHA256, sincroniza
    as notas de versão, atualiza o CHANGELOG e faz commit + tag + push.

.PARAMETER VersionNumber
    Número da versão (ex: "0.0.3", "0.1.0").

.PARAMETER ExePath
    Caminho para o TBoxWeb.exe compilado (output de build_exe.py).

.PARAMETER NotesFile
    Caminho para o arquivo markdown de notas de versão
    (ex: "D:\T-Box Web\versoes\0.0.3.md").

.EXAMPLE
    .\scripts\publish-release.ps1 -VersionNumber "0.0.3" -ExePath "D:\T-Box Web\dist\TBoxWeb.exe" -NotesFile "D:\T-Box Web\versoes\0.0.3.md"
#>
param(
    [Parameter(Mandatory=$true)][string]$VersionNumberNumber,
    [Parameter(Mandatory=$true)][string]$ExePath,
    [Parameter(Mandatory=$true)][string]$NotesFile
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$TagName = "v$VersionNumber"
$ReleaseDir = Join-Path (Join-Path $RepoRoot "releases") "v$VersionNumber"
$ExeName = "TBoxWeb-$VersionNumber.exe"
$ExeDest = Join-Path $ReleaseDir $ExeName
$ChecksumFile = "$ExeDest.sha256"
$NotesDestDir = Join-Path $RepoRoot "versoes"
$NotesDest = Join-Path $NotesDestDir "$VersionNumber.md"
$ChangelogPath = Join-Path $RepoRoot "CHANGELOG.md"

Write-Host "=== Publicando release $TagName ===" -ForegroundColor Green
Write-Host ""

# 1. Verificar arquivos de origem
if (-not (Test-Path $ExePath)) {
    Write-Error "Executável não encontrado em: $ExePath"
    exit 1
}
if (-not (Test-Path $NotesFile)) {
    Write-Error "Arquivo de notas não encontrado em: $NotesFile"
    exit 1
}

# 2. Criar diretório de release
if (-not (Test-Path $ReleaseDir)) {
    New-Item -ItemType Directory -Path $ReleaseDir -Force | Out-Null
}
Write-Host "[1/5] Diretório de release criado: $ReleaseDir" -ForegroundColor Cyan

# 3. Copiar e renomear o .exe
Copy-Item -Path $ExePath -Destination $ExeDest -Force
$size = (Get-Item $ExeDest).Length
Write-Host "[2/5] Executável copiado: $ExeName ($([math]::Round($size/1MB, 1)) MB)" -ForegroundColor Cyan

# 4. Gerar checksum SHA256
$hash = Get-FileHash -Path $ExeDest -Algorithm SHA256 | Select-Object -ExpandProperty Hash
"$hash  $ExeName" | Set-Content -Path $ChecksumFile -Encoding ASCII
Write-Host "[3/5] Checksum SHA256 gerado: $ChecksumFile" -ForegroundColor Cyan

# 5. Copiar notas de versão
if (-not (Test-Path $NotesDestDir)) {
    New-Item -ItemType Directory -Path $NotesDestDir -Force | Out-Null
}
Copy-Item -Path $NotesFile -Destination $NotesDest -Force
Write-Host "[4/5] Notas de versão copiadas: versoes/$VersionNumber.md" -ForegroundColor Cyan

# 6. Atualizar CHANGELOG.md (prepend nova versão)
Write-Host "[5/5] Atualizando CHANGELOG.md..." -ForegroundColor Cyan
$notesContent = Get-Content -Path $NotesFile -Raw
$header = @"
# Changelog

Todas as mudanças notáveis deste projeto são documentadas neste arquivo.

## [$VersionNumber] - $(Get-Date -Format 'yyyy-MM-dd')

"@
$body = $notesContent -replace '^#.*$', ''
$body = ($body -replace '^\s+', '').Trim()
$oldContent = Get-Content -Path $ChangelogPath -Raw
$separator = "`n---`n`n"
$newChangelog = $header + $body + $separator + $oldContent

Set-Content -Path $ChangelogPath -Value $newChangelog -Encoding UTF8

# 7. Git add, commit, tag, push
Write-Host ""
Write-Host "Fazendo commit e tag..." -ForegroundColor Yellow
Push-Location $RepoRoot
git add -A
git commit -m "Release $TagName"
git tag "$TagName"
git push origin main --follow-tags 2>&1
Pop-Location

Write-Host ""
Write-Host "=== Release $TagName publicado com sucesso! ===" -ForegroundColor Green
Write-Host "Arquivos:"
Write-Host "  releases/v$VersionNumber/$ExeName"
Write-Host "  releases/v$VersionNumber/$ExeName.sha256"
Write-Host "  versoes/$VersionNumber.md"
Write-Host "  CHANGELOG.md (atualizado)"
