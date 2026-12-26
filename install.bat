@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

echo ========================================================
echo   GGX-QoL - 1-Click Installer (Uncensor + Voice + FullCG)
echo ========================================================
echo.

set "GAMEDIR=%~1"
if "%GAMEDIR%"=="" (
    if exist "%~dp0muv_luv_girlsgardenx_cl.exe" (
        set "GAMEDIR=%~dp0"
        if "!GAMEDIR:~-1!"=="\" set "GAMEDIR=!GAMEDIR:~0,-1!"
    )
)
if "%GAMEDIR%"=="" (
    echo Keo tha thu muc chua file muv_luv_girlsgardenx_cl.exe vao day roi bam Enter:
    set /p "GAMEDIR=> "
)
set "GAMEDIR=%GAMEDIR:"=%"

if not exist "%GAMEDIR%\muv_luv_girlsgardenx_cl.exe" (
    echo [LOI] Khong tim thay muv_luv_girlsgardenx_cl.exe trong: %GAMEDIR%
    pause
    exit /b 1
)

:: 1. Install BepInEx 6 IL2CPP if missing
if not exist "%GAMEDIR%\BepInEx\core\BepInEx.Unity.IL2CPP.dll" (
    echo [1/4] Dang tai va cai dat BepInEx 6 ^(Unity.IL2CPP.win-x64^)...
    powershell -NoProfile -ExecutionPolicy Bypass -Command ^
        "$ErrorActionPreference='Stop';" ^
        "$html = Invoke-WebRequest -UseBasicParsing 'https://builds.bepinex.dev/projects/bepinex_be';" ^
        "$m = [regex]::Match($html.Content, 'href=\"([^\"]*BepInEx-Unity\.IL2CPP-win-x64-[^\"]*\.zip)\"');" ^
        "if (-not $m.Success) { throw 'Khong tim thay link BepInEx 6 IL2CPP win-x64'; }" ^
        "$url = $m.Groups[1].Value; if (-not $url.StartsWith('http')) { $url = 'https://builds.bepinex.dev' + $url };" ^
        "$zip = Join-Path $env:TEMP 'bepinex6_ggx.zip';" ^
        "Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip;" ^
        "Expand-Archive -Path $zip -DestinationPath '%GAMEDIR%' -Force;" ^
        "Remove-Item $zip -Force -ErrorAction SilentlyContinue"
    if errorlevel 1 (
        echo [LOI] Tai BepInEx 6 that bai!
        pause
        exit /b 1
    )
) else (
    echo [1/4] BepInEx 6 da co san.
)

:: 2. Generate BepInEx\interop if missing
if not exist "%GAMEDIR%\BepInEx\interop\Il2Cppmscorlib.dll" (
    echo [2/4] Dang mo game 1 lan de sinh BepInEx\interop ^(cho 1-3 phut^)...
    powershell -NoProfile -ExecutionPolicy Bypass -Command ^
        "$g = '%GAMEDIR%'; $exe = Join-Path $g 'muv_luv_girlsgardenx_cl.exe';" ^
        "$log = Join-Path $g 'BepInEx\LogOutput.log';" ^
        "$mscorlib = Join-Path $g 'BepInEx\interop\Il2Cppmscorlib.dll';" ^
        "Remove-Item $log -Force -ErrorAction SilentlyContinue;" ^
        "$p = Start-Process -FilePath $exe -WorkingDirectory $g -PassThru;" ^
        "$dl = (Get-Date).AddSeconds(300);" ^
        "while ((Get-Date) -lt $dl) {" ^
        "  if ((Test-Path $log) -and (Select-String -Path $log -Pattern 'Chainloader startup complete' -Quiet -ErrorAction SilentlyContinue)) { Start-Sleep 2; break }" ^
        "  if ($p.HasExited) { break }" ^
        "  Start-Sleep 3" ^
        "}" ^
        "if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force }"
) else (
    echo [2/4] BepInEx\interop da co san.
)

:: 3. Build GGXQoL.dll if .NET SDK is available, else use prebuilt
set "PLUGINS=%GAMEDIR%\BepInEx\plugins"
if not exist "%PLUGINS%" mkdir "%PLUGINS%"
if exist "%PLUGINS%\GGXViPatch" rmdir /s /q "%PLUGINS%\GGXViPatch"

where dotnet >nul 2>&1
if %errorlevel%==0 if exist "%~dp0src\GGXQoL\GGXQoL.csproj" (
    echo [3/4] Phat hien .NET SDK - dang build GGXQoL.dll theo ban game hien tai...
    dotnet build "%~dp0src\GGXQoL\GGXQoL.csproj" -c Release -p:GameDir="%GAMEDIR%" >nul
    if %errorlevel%==0 (
        copy /Y "%~dp0src\GGXQoL\bin\Release\net6.0\GGXQoL.dll" "%PLUGINS%\GGXQoL.dll" >nul
    ) else (
        copy /Y "%~dp0prebuilt\GGXQoL.dll" "%PLUGINS%\GGXQoL.dll" >nul
    )
) else (
    echo [3/4] Dang chep GGXQoL.dll...
    copy /Y "%~dp0prebuilt\GGXQoL.dll" "%PLUGINS%\GGXQoL.dll" >nul
)

echo [4/4] Dang chep MuvluvUnlockCG ^(Full CG^)...
copy /Y "%~dp0prebuilt\MuvluvUnlockCG.dll" "%PLUGINS%\MuvluvUnlockCG.dll" >nul
copy /Y "%~dp0prebuilt\MuvluvUnlockCG.Core.dll" "%PLUGINS%\MuvluvUnlockCG.Core.dll" >nul

echo.
echo ========================================================
echo   HOAN TAT! Da cai xong Uncensor + Voice + Full CG vao:
echo   %PLUGINS%
echo   Mo muv_luv_girlsgardenx_cl.exe de choi!
echo ========================================================
pause
