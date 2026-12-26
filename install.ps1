param(
    [string]$GameDir = ""
)
$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "  GGX-QoL - 1-Click Installer (Uncensor + Voice + FullCG + EN)" -ForegroundColor Cyan
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host ""

if ([string]::IsNullOrWhiteSpace($GameDir)) {
    if (Test-Path (Join-Path $ScriptDir "muv_luv_girlsgardenx_cl.exe")) {
        $GameDir = $ScriptDir
    } else {
        $GameDir = (Read-Host "Drag and drop the folder containing muv_luv_girlsgardenx_cl.exe here and press Enter").Trim().Trim('"')
    }
}
$GameDir = $GameDir.Trim().Trim('"').TrimEnd('\')

$ExePath = Join-Path $GameDir "muv_luv_girlsgardenx_cl.exe"
if (-not (Test-Path $ExePath)) {
    Write-Host "[ERROR] muv_luv_girlsgardenx_cl.exe not found in: $GameDir" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# 1. Install BepInEx 6 IL2CPP if missing
$BepCore = Join-Path $GameDir "BepInEx\core\BepInEx.Unity.IL2CPP.dll"
if (-not (Test-Path $BepCore)) {
    $LocalZip = Get-ChildItem -Path $ScriptDir -Filter "BepInEx-Unity.IL2CPP-win-x64-*.zip" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($LocalZip) {
        Write-Host "[1/5] Extracting BepInEx 6 from local file: $($LocalZip.Name)..." -ForegroundColor Yellow
        Expand-Archive -Path $LocalZip.FullName -DestinationPath $GameDir -Force
    } else {
        Write-Host "[1/5] Downloading and installing BepInEx 6 (Unity.IL2CPP.win-x64)..." -ForegroundColor Yellow
        $html = (Invoke-WebRequest -UseBasicParsing "https://builds.bepinex.dev/projects/bepinex_be").Content
        $m = [regex]::Match($html, 'href="([^"]*BepInEx-Unity\.IL2CPP-win-x64-[^"]*\.zip)"')
        if (-not $m.Success) {
            throw "Could not find BepInEx 6 IL2CPP win-x64 download link on builds.bepinex.dev"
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
    Write-Host "[1/5] BepInEx 6 is already installed." -ForegroundColor Green
}

# 2. Generate BepInEx\interop if missing
$Mscorlib = Join-Path $GameDir "BepInEx\interop\Il2Cppmscorlib.dll"
if (-not (Test-Path $Mscorlib)) {
    Write-Host "[2/5] Launching the game once to generate BepInEx\interop (please wait 1-3 minutes)..." -ForegroundColor Yellow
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
    Write-Host "[2/5] BepInEx\interop is already generated." -ForegroundColor Green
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
    Write-Host "[3/5] .NET SDK detected - building GGXQoL.dll for the current game version..." -ForegroundColor Yellow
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
    Write-Host "[3/5] Copying GGXQoL.dll (prebuilt)..." -ForegroundColor Yellow
    Copy-Item -Force $PrebuiltQoL (Join-Path $PluginsDir "GGXQoL.dll")
}

# 4. Copy MuvluvUnlockCG
Write-Host "[4/5] Copying MuvluvUnlockCG (Full CG)..." -ForegroundColor Yellow
Copy-Item -Force (Join-Path $ScriptDir "prebuilt\MuvluvUnlockCG.dll") (Join-Path $PluginsDir "MuvluvUnlockCG.dll")
Copy-Item -Force (Join-Path $ScriptDir "prebuilt\MuvluvUnlockCG.Core.dll") (Join-Path $PluginsDir "MuvluvUnlockCG.Core.dll")

# 5. Install latest GGXEnPatch (English translation) from sorakee/MLGG-EnTL
$EnDll = Join-Path $PluginsDir "GGXEnPatch\GGXEnPatch.dll"
$LocalEnZip = Get-ChildItem -Path $ScriptDir -Filter "GGXEnPatch-*.zip" -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
if ($LocalEnZip) {
    Write-Host "[5/5] Extracting GGXEnPatch (English) from local file: $($LocalEnZip.Name)..." -ForegroundColor Yellow
    Expand-Archive -Path $LocalEnZip.FullName -DestinationPath $GameDir -Force
} else {
    Write-Host "[5/5] Downloading latest GGXEnPatch (English) from sorakee/MLGG-EnTL..." -ForegroundColor Yellow
    try {
        $rel = Invoke-RestMethod -Uri "https://api.github.com/repos/sorakee/MLGG-EnTL/releases/latest" -Headers @{"User-Agent"="GGX-EN-Installer"} -TimeoutSec 20
        $asset = $rel.assets | Where-Object { $_.name -like "GGXEnPatch-*.zip" } | Select-Object -First 1
        if (-not $asset) {
            throw "Could not find GGXEnPatch-*.zip in release $($rel.tag_name)"
        }
        $enZip = Join-Path $env:TEMP "ggx_en_patch.zip"
        Write-Host "  Version: $($rel.tag_name) ($($asset.name))"
        Invoke-WebRequest -UseBasicParsing -Uri $asset.browser_download_url -OutFile $enZip
        Expand-Archive -Path $enZip -DestinationPath $GameDir -Force
        Remove-Item $enZip -Force -ErrorAction SilentlyContinue
    } catch {
        if (Test-Path $EnDll) {
            Write-Host "  [WARNING] Failed to download latest release, keeping existing GGXEnPatch.dll: $_" -ForegroundColor Yellow
        } else {
            throw "Failed to download GGXEnPatch: $_"
        }
    }
}

Write-Host ""
Write-Host "========================================================" -ForegroundColor Green
Write-Host "  DONE! Installed Uncensor + Voice + Full CG + EN to:" -ForegroundColor Green
Write-Host "  $PluginsDir" -ForegroundColor Green
Write-Host "  Launch muv_luv_girlsgardenx_cl.exe to play!" -ForegroundColor Green
Write-Host "  (On first launch, GGXEnPatch downloads the English text packs)" -ForegroundColor Cyan
Write-Host "========================================================" -ForegroundColor Green
Read-Host "Press Enter to exit"
