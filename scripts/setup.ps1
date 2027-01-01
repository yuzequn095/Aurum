$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path

function Assert-Command {
  param([string]$Name, [string]$InstallHint)

  if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
    throw "$Name is required but was not found. $InstallHint"
  }
}

function Copy-ExampleIfMissing {
  param([string]$ExamplePath, [string]$TargetPath)

  if (-not (Test-Path $TargetPath)) {
    Copy-Item $ExamplePath $TargetPath
    Write-Host "Created $TargetPath"
  }
}

Push-Location $repoRoot
try {
  Assert-Command 'node' 'Install Node.js 20 and ensure it is available on PATH.'
  Assert-Command 'pnpm' 'Install pnpm 9 and ensure it is available on PATH.'
  Assert-Command 'docker' 'Install and start Docker Desktop, then run this setup again.'

  $nodeMajor = [int]((node --version).TrimStart('v').Split('.')[0])
  if ($nodeMajor -lt 20) {
    throw "Node.js 20 or newer is required. Found: $(node --version)"
  }

  Copy-ExampleIfMissing 'apps/api/.env.example' 'apps/api/.env'
  Copy-ExampleIfMissing 'apps/web/.env.local.example' 'apps/web/.env.local'

  Write-Host 'Installing workspace dependencies...'
  pnpm install --frozen-lockfile

  Write-Host 'Generating the Prisma Client...'
  pnpm --filter api exec prisma generate

  Write-Host 'Starting PostgreSQL and Redis...'
  docker compose -f infra/docker/docker-compose.yml up -d

  Write-Host 'Applying database migrations...'
  pnpm --filter api exec prisma migrate deploy

  Write-Host 'Aurum setup is complete. Run: aurum --start'
} finally {
  Pop-Location
}
