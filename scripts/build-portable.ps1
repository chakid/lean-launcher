param(
    [Parameter(Mandatory=$true)][string]$ToolchainRoot,
    [string]$OutputDirectory = 'out',
    [switch]$SkipTests
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
$toolchain = (Resolve-Path $ToolchainRoot).Path
$cc = Join-Path $toolchain 'bin\clang++.exe'
$rc = Join-Path $toolchain 'bin\llvm-windres.exe'
$output = (New-Item -ItemType Directory -Force $OutputDirectory).FullName
$appResource = Join-Path $output 'app.res'
$manifestResource = Join-Path $output 'manifest.res'
$launcher = Join-Path $output 'LeanLauncher.exe'
& $rc -I src -i src/LeanLauncher.rc -o $appResource -O coff
if ($LASTEXITCODE) { throw 'Icon/version resource compilation failed' }
& $rc -I src -i src/manifest.rc -o $manifestResource -O coff
if ($LASTEXITCODE) { throw 'Manifest compilation failed' }
$common = @('-std=c++17','-O2','-DNDEBUG','-D_WIN32_WINNT=0x0A00','-DUNICODE','-D_UNICODE','-DNOMINMAX','-DWIN32_LEAN_AND_MEAN','-Isrc','-static','-Wall','-Wextra','-Wno-missing-field-initializers')
$release = @('-Oz','-flto','-ffunction-sections','-fdata-sections','-Wl,--gc-sections','-Wl,--icf=all')
$libs = @('-ldwmapi','-lshell32','-lshlwapi','-luser32','-lgdi32','-lole32','-ld2d1','-ldwrite','-lwindowscodecs','-limm32','-ladvapi32','-lwinhttp','-lpowrprof','-lversion','-luuid')
& $cc @common @release src/main.cpp $appResource $manifestResource -municode -mwindows -o $launcher @libs
if ($LASTEXITCODE) { throw 'Launcher compilation failed' }
& (Join-Path $toolchain 'bin\llvm-strip.exe') --strip-all $launcher
if ($LASTEXITCODE) { throw 'Stripping launcher symbols failed' }
if (-not $SkipTests) {
    $fixture = Join-Path $output 'LeanLauncherUiTests.exe'
    $coreTests = Join-Path $output 'LeanLauncherCoreTests.exe'
    & $cc @common @release -DLEANLAUNCHER_UI_TEST src/main.cpp $appResource $manifestResource -municode -mwindows -o $fixture @libs
    if ($LASTEXITCODE) { throw 'UI fixture compilation failed' }
    & $cc @common tests/core_tests.cpp -o $coreTests @libs
    if ($LASTEXITCODE) { throw 'Core test compilation failed' }
    & $coreTests
    if ($LASTEXITCODE) { throw 'Core tests failed' }
}
Get-Item $launcher | Select-Object FullName,Length
