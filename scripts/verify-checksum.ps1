<#
.SYNOPSIS
    Verifica a integridade do checksum SHA256 de um binário de release.

.DESCRIPTION
    Compara o hash SHA256 do TBoxWeb-<version>.exe contra o arquivo .sha256
    correspondente e reporta se bate ou não.

.PARAMETER VersionNumber
    Número da versão (ex: "0.0.2", "0.0.1-A").

.PARAMETER Path
    Caminho alternativo para o arquivo .exe. Se omitido, usa
    releases/v<version>/TBoxWeb-<version>.exe.

.EXAMPLE
    .\scripts\verify-checksum.ps1 -VersionNumber "0.0.2"

    Verifica releases/v0.0.2/TBoxWeb-0.0.2.exe contra seu .sha256
#>
param(
    [Parameter(Mandatory=$true)][string]$VersionNumber,
    [string]$Path
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)

if ($Path) {
    $ExePath = $Path
} else {
    $ExePath = Join-Path (Join-Path $RepoRoot "releases") "v$VersionNumber"
    $ExePath = Join-Path $ExePath "TBoxWeb-$VersionNumber.exe"
}

$ChecksumPath = "$ExePath.sha256"

if (-not (Test-Path $ExePath)) {
    Write-Error "Executável não encontrado: $ExePath"
    exit 1
}
if (-not (Test-Path $ChecksumPath)) {
    Write-Error "Arquivo de checksum não encontrado: $ChecksumPath"
    exit 1
}

Write-Host "Verificando: $ExePath" -ForegroundColor Cyan
Write-Host ""

# Ler o hash esperado do arquivo .sha256
$line = Get-Content -Path $ChecksumPath -Raw
$expectedHash = $line.Split()[0].Trim()

# Calcular o hash real
$actualHash = Get-FileHash -Path $ExePath -Algorithm SHA256 | Select-Object -ExpandProperty Hash

if ($expectedHash -eq $actualHash) {
    Write-Host "[OK] Checksum válido!" -ForegroundColor Green
    Write-Host "  Hash: $actualHash"
    Write-Host "  Tamanho: $((Get-Item $ExePath).Length) bytes"
    Write-Host ""
    Write-Output "Verificado com sucesso: $ExePath"
    exit 0
} else {
    Write-Host "[ERRO] Checksum INVÁLIDO!" -ForegroundColor Red
    Write-Host "  Esperado: $expectedHash" -ForegroundColor Red
    Write-Host "  Encontrado: $actualHash" -ForegroundColor Red
    Write-Host ""
    Write-Output "Checksum não confere para $ExePath"
    exit 1
}
