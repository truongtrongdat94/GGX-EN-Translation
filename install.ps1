param(
    [string]$GameDir = ""
)
$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "  GGX-QoL - 1-Click Installer (Uncensor + Voice + FullCG)" -ForegroundColor Cyan
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host ""

if ([string]::IsNullOrWhiteSpace($GameDir)) {
    if (Test-Path (Join-Path $ScriptDir "muv_luv_girlsgardenx_cl.exe")) {
        $GameDir = $ScriptDir
    } else {
        $GameDir = (Read-Host "Keo tha thu muc chua file muv_luv_girlsgardenx_cl.exe vao day roi bam Enter").Trim().Trim('"')
    }
}
$GameDir = $GameDir.Trim().Trim('"').TrimEnd('\')

$ExePath = Join-Path $GameDir "muv_luv_girlsgardenx_cl.exe"
if (-not (Test-Path $ExePath)) {
    Write-Host "[LOI] Khong tim thay muv_luv_girlsgardenx_cl.exe trong: $GameDir" -ForegroundColor Red
    Read-Host "Bam Enter de dong"
    exit 1
}

# 1. Install BepInEx 6 IL2CPP if missing
$BepCore = Join-Path $GameDir "BepInEx\core\BepInEx.Unity.IL2CPP.dll"
if (-not (Test-Path $BepCore)) {
    $LocalZip = Get-ChildItem -Path $ScriptDir -Filter "BepInEx-Unity.IL2CPP-win-x64-*.zip" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($LocalZip) {
        Write-Host "[1/4] Dang giai nen BepInEx 6 tu file local: $($LocalZip.Name)..." -ForegroundColor Yellow
        Expand-Archive -Path $LocalZip.FullName -DestinationPath $GameDir -Force
    } else {
        Write-Host "[1/4] Dang tai va cai dat BepInEx 6 (Unity.IL2CPP.win-x64)..." -ForegroundColor Yellow
        $html = (Invoke-WebRequest -UseBasicParsing "https://builds.bepinex.dev/projects/bepinex_be").Content
        $m = [regex]::Match($html, 'href="([^"]*BepInEx-Unity\.IL2CPP-win-x64-[^"]*\.zip)"')
        if (-not $m.Success) {
            throw "Khong tim thay link BepInEx 6 IL2CPP win-x64 tren builds.bepinex.dev"
        }
        $url = $m.Groups[1].Value
        if (-not $url.StartsWith("http")) {
            $url = "https://builds.bepinex.dev" + $url
        }
        $zip = Join-Path $env:TEMP "bepinex6_ggx.zip"
        Write-Host "  URL: $url"
        Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip
        Expand-Archive -Path $zip -DestinationPath $GameDir -Force
        Remove-Item $zip -Force -ErrorAction SilentlyContinue
    }
} else {
    Write-Host "[1/4] BepInEx 6 da co san." -ForegroundColor Green
}

# 2. Generate BepInEx\interop if missing
$Mscorlib = Join-Path $GameDir "BepInEx\interop\Il2Cppmscorlib.dll"
if (-not (Test-Path $Mscorlib)) {
    Write-Host "[2/4] Dang mo game 1 lan de sinh BepInEx\interop (cho 1-3 phut)..." -ForegroundColor Yellow
    $log = Join-Path $GameDir "BepInEx\LogOutput.log"
    Remove-Item $log -Force -ErrorAction SilentlyContinue
    $p = Start-Process -FilePath $ExePath -WorkingDirectory $GameDir -PassThru
    $dl = (Get-Date).AddSeconds(300)
    while ((Get-Date) -lt $dl) {
        if ((Test-Path $log) -and (Select-String -Path $log -Pattern "Chainloader startup complete" -Quiet -ErrorAction SilentlyContinue)) {
            Start-Sleep -Seconds 2
            break
        }
        if ($p.HasExited) { break }
        Start-Sleep -Seconds 3
    }
    if (-not $p.HasExited) {
        Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
    }
} else {
    Write-Host "[2/4] BepInEx\interop da co san." -ForegroundColor Green
}

# 3. Copy or build GGXQoL.dll
$PluginsDir = Join-Path $GameDir "BepInEx\plugins"
New-Item -ItemType Directory -Force -Path $PluginsDir | Out-Null
$OldVi = Join-Path $PluginsDir "GGXViPatch"
if (Test-Path $OldVi) { Remove-Item -Recurse -Force $OldVi }

$Csproj = Join-Path $ScriptDir "src\GGXQoL\GGXQoL.csproj"
$PrebuiltQoL = Join-Path $ScriptDir "prebuilt\GGXQoL.dll"
$Built = $false
if ((Get-Command dotnet -ErrorAction SilentlyContinue) -and (Test-Path $Csproj)) {
    Write-Host "[3/4] Phat hien .NET SDK - dang build GGXQoL.dll theo ban game hien tai..." -ForegroundColor Yellow
    & dotnet build $Csproj -c Release "-p:GameDir=$GameDir" | Out-Null
    if ($LASTEXITCODE -eq 0) {
        $BuiltDll = Join-Path $ScriptDir "src\GGXQoL\bin\Release\net6.0\GGXQoL.dll"
        if (Test-Path $BuiltDll) {
            Copy-Item -Force $BuiltDll (Join-Path $PluginsDir "GGXQoL.dll")
            $Built = $true
        }
    }
}
if (-not $Built) {
    Write-Host "[3/4] Dang chep GGXQoL.dll (prebuilt)..." -ForegroundColor Yellow
    Copy-Item -Force $PrebuiltQoL (Join-Path $PluginsDir "GGXQoL.dll")
}

# 4. Copy MuvluvUnlockCG
Write-Host "[4/4] Dang chep MuvluvUnlockCG (Full CG)..." -ForegroundColor Yellow
Copy-Item -Force (Join-Path $ScriptDir "prebuilt\MuvluvUnlockCG.dll") (Join-Path $PluginsDir "MuvluvUnlockCG.dll")
Copy-Item -Force (Join-Path $ScriptDir "prebuilt\MuvluvUnlockCG.Core.dll") (Join-Path $PluginsDir "MuvluvUnlockCG.Core.dll")

Write-Host ""
Write-Host "========================================================" -ForegroundColor Green
Write-Host "  HOAN TAT! Da cai xong Uncensor + Voice + Full CG vao:" -ForegroundColor Green
Write-Host "  $PluginsDir" -ForegroundColor Green
Write-Host "  Mo muv_luv_girlsgardenx_cl.exe de choi!" -ForegroundColor Green
Write-Host "========================================================" -ForegroundColor Green
Read-Host "Bam Enter de dong"
