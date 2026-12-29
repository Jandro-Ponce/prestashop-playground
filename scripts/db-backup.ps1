# Copia de seguridad de la BD local en backups/ (carpeta ignorada por Git).
# Uso: .\scripts\db-backup.ps1 [-Name antes-de-catalogo]
param([string]$Name = 'manual')
. "$PSScriptRoot\_common.ps1"
New-Item -ItemType Directory -Force backups | Out-Null
$file = Join-Path $Root ("backups\{0}-{1:yyyyMMdd-HHmmss}.sql" -f $Name, (Get-Date))
# cmd redirige los bytes tal cual (UTF-8 sin BOM) y descarta el aviso de contraseña.
cmd /c "docker compose exec -T mysql mysqldump -uroot -p$($Env_.DB_ROOT_PASSWORD) --single-transaction --default-character-set=utf8mb4 $($Env_.DB_NAME) > `"$file`" 2>nul"
if ($LASTEXITCODE -ne 0 -or (Get-Item $file).Length -lt 10KB) { throw "El volcado falló o está vacío: $file" }
"Copia creada: $file ($([math]::Round((Get-Item $file).Length/1KB)) KB)"
