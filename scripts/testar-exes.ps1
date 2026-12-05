# Testa cada .exe: sobe, responde na página própria (HTTP 200) e é encerrado.
param([string]$Saida = 'build/out')
$ErrorActionPreference = 'Continue'
$env:RMC_NO_OPEN = '1'   # não abre o Edge durante o teste
$apps = @(
  @{ p = 'Central RMC';          e = 'Central RMC';          u = 'http://127.0.0.1:3000/central.html' },
  @{ p = 'NFC-e RMC';            e = 'NFC-e RMC';            u = 'http://127.0.0.1:3000/' },
  @{ p = 'Orcamentos';           e = 'Orcamentos';           u = 'http://127.0.0.1:3000/orcamentos.html' },
  @{ p = 'Cupom Fiscal';         e = 'Cupom Fiscal';         u = 'http://127.0.0.1:3000/cupom.html' },
  @{ p = 'Cadastro de Produtos'; e = 'Cadastro de Produtos'; u = 'http://127.0.0.1:3000/cadprodutos.html' },
  @{ p = 'Ordens de Servico';    e = 'Ordens de Servico';    u = 'http://127.0.0.1:3000/os.html' },
  @{ p = 'Contas a Receber';     e = 'Contas a Receber';     u = 'http://127.0.0.1:3000/contas.html' },
  @{ p = 'Leitor';               e = 'Leitor';               u = 'http://127.0.0.1:3000/leitor.html' },
  @{ p = 'Agente TEF';           e = 'Agente TEF 4.1.8';     u = 'http://127.0.0.1:3002/' }
)
$falhas = 0
foreach ($a in $apps) {
  $exe = Join-Path $Saida (Join-Path $a.p ($a.e + '.exe'))
  if (-not (Test-Path $exe)) { Write-Host "::error::EXE não gerado: $exe"; $falhas++; continue }
  $proc = Start-Process -FilePath $exe -PassThru -WindowStyle Hidden
  $ok = $false
  for ($i = 0; $i -lt 40 -and -not $ok; $i++) {
    Start-Sleep -Milliseconds 750
    try { if ((Invoke-WebRequest -Uri $a.u -UseBasicParsing -TimeoutSec 3).StatusCode -eq 200) { $ok = $true } } catch {}
  }
  if ($ok) { Write-Host "OK    $($a.e).exe respondeu em $($a.u)" }
  else { Write-Host "::error::$($a.e).exe não respondeu em $($a.u)"; $falhas++ }
  if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue }
}
Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match '^(Central RMC|NFC-e RMC|Orcamentos|Cupom Fiscal|Cadastro de Produtos|Ordens de Servico|Contas a Receber|Leitor|Agente TEF 4\.1\.8)$' } | Stop-Process -Force -ErrorAction SilentlyContinue
if ($falhas -gt 0) { Write-Host "::error::$falhas teste(s) falharam"; exit 1 }
Write-Host "Todos os $($apps.Count) executáveis passaram no teste."
