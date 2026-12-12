$ErrorActionPreference = 'Stop'
$ROOT = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location (Join-Path $ROOT 'game')
$JAVA = Join-Path $ROOT 'jre\bin\java.exe'
if (-not (Test-Path $JAVA)) { $JAVA = 'java' }
$USERNAME = 'Tester'
if ($env:OPAI_NAME) { $USERNAME = $env:OPAI_NAME }
$CP = (Join-Path $ROOT 'launch\bootstrap.jar') + ';' +
       (Join-Path $ROOT 'libs\Opai_New.jar') + ';' +
       (Join-Path $ROOT 'libs\minecraft-1.8.9-unsigned.jar') + ';' +
       (Join-Path $ROOT 'libs\*')
$LOGDIR = Join-Path $ROOT 'runlogs'
New-Item -ItemType Directory -Force -Path $LOGDIR | Out-Null
$LOG = Join-Path $LOGDIR ('mp-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.log')

try { [Console]::OutputEncoding = [System.Text.Encoding]::GetEncoding(936) } catch { }

$jvm = @(
  '-Xmx4G',
  ('-javaagent:' + (Join-Path $ROOT 'launch\agent34.jar')),
  ('-Dopai.home=' + (Join-Path $ROOT 'game')),
  ('-Dopai.root=' + $ROOT),
  '-Dopai.threadprobe=true',
  '-Dopai.hxpool=6',
  '-Dopai.fixview=false',
  '-Dopai.javalogin=true',
  '-Dopai.javalogin.remote=true',
  '-Dopai.javalogin.fixstate=true',
  '-Dopai.javalogin.encryption=true',
  '-Dopai.fastclose=true',
  '-Dopai.via.split=true',
  '-Dopai.via.local=false',
  '-Dopai.fixplaystate=true',
  '-Dopai.stateprobe=true',
  ('-Djava.library.path=' + (Join-Path $ROOT 'natives')),
  ('-Dorg.lwjgl.librarypath=' + (Join-Path $ROOT 'natives')),
  '-cp', $CP,
  'dev.opai.offline.OfflineBootstrap',
  '--gameDir', (Join-Path $ROOT 'game'),
  '--assetsDir', (Join-Path $ROOT 'assets'),
  '--username', $USERNAME
)

Write-Host ('[run] stdout -> ' + $LOG)
Write-Host '[run] keep this window open while playing - closing it kills the game'
$ErrorActionPreference = 'SilentlyContinue'
& $JAVA @jvm 2>&1 | Out-File -FilePath $LOG -Encoding utf8
$code = $LASTEXITCODE
$ErrorActionPreference = 'Stop'
Write-Host ''
Write-Host ('[run] java exited, code=' + $code)
Write-Host ('[run] log kept at: ' + $LOG)
