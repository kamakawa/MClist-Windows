# Compila o McLics com GPU (NVIDIA/CUDA) no Windows: dist\win-x64\mc_sim.exe
#
# Uso:  make GPU      (ou: powershell -ExecutionPolicy Bypass -File windows\build-gpu.ps1)
#
# Só quem compila precisa destas ferramentas; o executável gerado roda com apenas o driver da NVIDIA:
#   - CUDA Toolkit 13.x (nvcc)
#   - Visual Studio 2022 ou Build Tools 2022, com "Desenvolvimento para desktop com C++"
#   - vcpkg, para baixar e compilar a GSL na primeira vez (VCPKG_ROOT ou %USERPROFILE%\vcpkg)
#
# Os fontes de src\ e include\ são compilados sem alteração; o que o MSVC não tem está em windows\include.
$ErrorActionPreference = "Stop"
$backend = Split-Path -Parent $PSScriptRoot
Set-Location $backend

function Fail($message) {
  [Console]::Error.WriteLine("[GPU] $message")
  exit 1
}

# ---- nvcc ----
$nvcc = if ($env:CUDA_PATH) { Join-Path $env:CUDA_PATH "bin\nvcc.exe" } else { "" }
if (-not $nvcc -or -not (Test-Path $nvcc)) {
  Fail "CUDA Toolkit nao encontrado (variavel CUDA_PATH). Instale o CUDA Toolkit 13 ou use o modo CPU."
}

# ---- Visual Studio 2022 ----
$vswhere = Join-Path ${env:ProgramFiles(x86)} "Microsoft Visual Studio\Installer\vswhere.exe"
$vs = if (Test-Path $vswhere) {
  & $vswhere -latest -products * -version "[17.0,18.0)" -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
}
if (-not $vs) { Fail "Visual Studio 2022 (ou Build Tools 2022) com C++ nao encontrado. Instale-o ou use o modo CPU." }

# Ambiente do compilador (INCLUDE, LIB, PATH), como no "x64 Native Tools Command Prompt".
# Menos o VCPKG_ROOT: ele passaria a apontar para o vcpkg do Visual Studio, que nao instala pacotes avulsos (--classic).
$vcvars = Join-Path $vs "VC\Auxiliary\Build\vcvars64.bat"
& "$env:SystemRoot\System32\cmd.exe" /c "`"$vcvars`" >nul && set" | ForEach-Object {
  if ($_ -match "^([^=]+)=(.*)$" -and $matches[1] -ne "VCPKG_ROOT") { Set-Item -LiteralPath "Env:$($matches[1])" -Value $matches[2] }
}
if (-not $env:VCToolsVersion) { Fail "Nao foi possivel preparar o ambiente do Visual Studio ($vcvars)." }

# ---- GSL (biblioteca estatica, fora da pasta do projeto) ----
$triplet = "x64-windows-static"
$gslInstall = Join-Path $env:LOCALAPPDATA "McLiCS-build\vcpkg"
$gsl = if ($env:GSL_ROOT) { $env:GSL_ROOT } else { Join-Path $gslInstall $triplet }
if (-not (Test-Path (Join-Path $gsl "lib\gsl.lib"))) {
  $vcpkg = @($env:VCPKG_ROOT, (Join-Path $env:USERPROFILE "vcpkg")) |
    Where-Object { $_ } | ForEach-Object { Join-Path $_ "vcpkg.exe" } | Where-Object { Test-Path $_ } | Select-Object -First 1
  if (-not $vcpkg) { Fail "vcpkg nao encontrado (VCPKG_ROOT). Ele e usado para obter a GSL; ou defina GSL_ROOT." }
  # O mesmo Visual Studio do nvcc, para as bibliotecas combinarem
  $triplets = Join-Path $gslInstall "triplets"
  New-Item -ItemType Directory -Force $triplets | Out-Null
  @"
set(VCPKG_TARGET_ARCHITECTURE x64)
set(VCPKG_CRT_LINKAGE static)
set(VCPKG_LIBRARY_LINKAGE static)
set(VCPKG_BUILD_TYPE release)
set(VCPKG_VISUAL_STUDIO_PATH "$($vs -replace '\\', '\\')")
set(VCPKG_PLATFORM_TOOLSET v143)
"@ | Set-Content -Encoding ascii (Join-Path $triplets "$triplet.cmake")
  Write-Output "[GPU] Compilando a GSL (so na primeira vez)..."
  & $vcpkg install "gsl:$triplet" --classic "--x-install-root=$gslInstall" "--overlay-triplets=$triplets"
  if ($LASTEXITCODE -ne 0) { Fail "O vcpkg nao conseguiu compilar a GSL." }
}

# ---- McLics ----
# sm_75: GTX 16 e RTX 20 | sm_80 e sm_86: RTX 30 | sm_89: RTX 40 | sm_120: RTX 50
$archs = 75, 80, 86, 89, 120 | ForEach-Object { "-gencode", "arch=compute_$_,code=sm_$_" }
$objDir = "build\win-x64\gpu"
$outDir = "dist\win-x64"
New-Item -ItemType Directory -Force $objDir, $outDir | Out-Null

$include = @("-Iwindows\include", "-I$gsl\include")
$objects = @()
foreach ($source in Get-ChildItem src -File | Where-Object { $_.Extension -in ".cpp", ".cu" } | Sort-Object Name) {
  $object = "$objDir\$($source.BaseName)$(if ($source.Extension -eq '.cu') { '.cuda' }).obj"
  $objects += $object
  if ($source.Extension -eq ".cu") {
    # setNni existe em evolve.cpp (CPU) e em evolve.cu (GPU); no MSVC os dois nomes colidem ao montar o executavel
    & $nvcc -O3 -std=c++17 -t 3 @archs -DCUDA__=CUDA -DsetNni=setNni_GPU -include win_compat.h @include -Xcompiler "/MT,/EHsc,/utf-8,/Zc:preprocessor,/wd4819" -dc -c "src\$($source.Name)" -o $object
  } else {
    & cl /nologo /O2 /MT /EHsc /utf-8 /wd4068 /DCUDA__=CUDA /FIwin_compat.h @include "-I$env:CUDA_PATH\include" /c "src\$($source.Name)" "/Fo$object"
  }
  if ($LASTEXITCODE -ne 0) { Fail "Erro ao compilar src\$($source.Name)." }
}
$objects += "$objDir\high_performance.obj"
& cl /nologo /O2 /MT /EHsc /utf-8 /c windows\high_performance.cpp "/Fo$objDir\high_performance.obj"
if ($LASTEXITCODE -ne 0) { Fail "Erro ao compilar windows\high_performance.cpp." }
& $nvcc -O3 @archs @objects "$gsl\lib\gsl.lib" "$gsl\lib\gslcblas.lib" -Xcompiler "/MT" -o "$outDir\mc_sim.exe"
if ($LASTEXITCODE -ne 0) { Fail "Erro ao montar o mc_sim.exe." }
Remove-Item "$outDir\mc_sim.lib", "$outDir\mc_sim.exp" -ErrorAction SilentlyContinue
Write-Output "[GPU] Pronto: backend\$outDir\mc_sim.exe"
