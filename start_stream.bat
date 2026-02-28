@echo off
setlocal EnableDelayedExpansion

:: =============================================
:: CCTVGopro - Script de stream Windows
:: =============================================
:: Edite GOPRO_PASS avec ton mot de passe WiFi GoPro
set GOPRO_IP=10.5.5.9
set GOPRO_PASS=ton_mot_de_passe_ici
set PORT=8080
set OUT_DIR=%TEMP%\cctv_stream

:: Creer le dossier de sortie
if not exist "%OUT_DIR%" mkdir "%OUT_DIR%"

:: Copier la page HTML
copy /Y "%~dp0index.html" "%OUT_DIR%\index.html" >nul 2>&1

echo.
echo  CCTVGopro - Demarrage...
echo  ========================

:: Trouver l'IP Ethernet (ignore les IPs 169.254.x.x et 10.5.5.x)
set ETH_IP=
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /c:"Adresse IPv4" ^| findstr /v "169.254" ^| findstr /v "10.5.5"') do (
    set CANDIDATE=%%a
    set CANDIDATE=!CANDIDATE: =!
    if not defined ETH_IP set ETH_IP=!CANDIDATE!
)

if not defined ETH_IP (
    echo  ERREUR : IP Ethernet non trouvee. Verifie le cable Ethernet.
    pause
    exit /b 1
)

echo  IP serveur : http://%ETH_IP%:%PORT%
echo.

:: Activer le stream sur la GoPro
echo  Activation du stream GoPro...
curl -s "http://%GOPRO_IP%/camera/PV?t=%GOPRO_PASS%&p=%%02" >nul 2>&1

:: Lancer le serveur HTTP en arriere-plan
echo  Demarrage du serveur HTTP sur le port %PORT%...
start /b python -m http.server %PORT% --directory "%OUT_DIR%"
timeout /t 1 >nul

echo.
echo  Ouvre sur iPhone : http://%ETH_IP%:%PORT%
echo  Ctrl+C pour arreter
echo.

:: Boucle FFmpeg avec redemarrage automatique
:STREAM_LOOP
echo  [%TIME%] Connexion au stream GoPro...
ffmpeg -fflags nobuffer ^
  -i "http://%GOPRO_IP%:8080/live/amba.m3u8" ^
  -c:v copy ^
  -c:a aac -b:a 96k ^
  -f hls ^
  -hls_time 2 ^
  -hls_list_size 10 ^
  -hls_flags delete_segments ^
  "%OUT_DIR%\gopro.m3u8"

echo  [%TIME%] Stream perdu. Redemarrage dans 3s...
timeout /t 3 >nul
goto STREAM_LOOP
