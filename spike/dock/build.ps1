# Desart Pascal IDE
# Copyright (C) 2026 DESART0115
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

$ErrorActionPreference = 'Stop'

$src  = 'E:\OPEN CODE\Desart\spike\dock'
$out  = Join-Path $src 'bin'
$fpc  = 'E:\lazarus\fpc\3.2.2\bin\x86_64-win64\fpc.exe'
$repo = 'E:\OPEN CODE\Desart'

New-Item -ItemType Directory -Force $out | Out-Null

# generar version.inc
$hash = 'dev'
try {
  $h = git -C $repo rev-parse --short HEAD 2>$null
  if ($LASTEXITCODE -eq 0 -and $h) { $hash = $h.Trim() }
} catch {}
$dirty = ''
try {
  $d = git -C $repo status --porcelain 2>$null
  if ($LASTEXITCODE -eq 0 -and $d) { $dirty = '-dirty' }
} catch {}
$ver = "0.1.0-dev ($hash$dirty)"
$inc = Join-Path $src 'version.inc'
"const DESART_VERSION = '$ver';" | Set-Content -Path $inc -Encoding ASCII
Write-Host "Version: $ver"

$args = @(
  '-WG'
  '-CX'
  '-XX'
  '-gl'
  '-g'
  '-dLCL'
  '-dLCLwin32'
  '-FuE:\lazarus\lcl\units\x86_64-win64\win32'
  '-FuE:\lazarus\lcl\units\x86_64-win64'
  '-FuE:\lazarus\components\lazutils\lib\x86_64-win64'
  '-FuE:\lazarus\components\synedit\units\x86_64-win64\win32'
  '-FuE:\lazarus\components\datetimectrls'
  "-Fu$src"
  "-FE$out"
  "-FU$out"
  (Join-Path $src 'DockSpike.pas')
)

& $fpc @args
if ($LASTEXITCODE -ne 0) {
  'FALLO: el compilador devolvio {0}' -f $LASTEXITCODE
  exit $LASTEXITCODE
}

$exe = Join-Path $out 'DockSpike.exe'
if (Test-Path $exe) {
  $f = Get-Item $exe
  'OK  {0}  ({1:N0} KB)' -f $exe, ($f.Length / 1kb)
} else {
  'FALLO: no se genero el exe'
  exit 1
}
