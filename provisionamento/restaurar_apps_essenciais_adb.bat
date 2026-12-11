@echo off
chcp 65001 > nul
title Restaurador de Apps Essenciais via ADB
color 0A

echo =====================================================================
echo    RESTAURADOR DE APLICATIVOS ESSENCIAIS VIA ADB
echo    Camera, Files, Gravador de Voz, Calculadora, Relogio e e-SUS
echo =====================================================================
echo.

set "PASTA_KIT=%~dp0"
set "ADB=%PASTA_KIT%adb.exe"

if not exist "%ADB%" (
    if exist "C:\platform-tools\adb.exe" (
        set "ADB=C:\platform-tools\adb.exe"
    ) else (
        where adb.exe >nul 2>&1
        if not errorlevel 1 (
            set "ADB=adb"
        ) else (
            set "ADB="
        )
    )
)

if not defined ADB (
    echo [ERRO] O executavel adb.exe nao foi encontrado na pasta:
    echo        %PASTA_KIT%
    pause
    exit /b 1
)

echo [ADB] Detectado: "%ADB%"
echo.
echo [1/3] Verificando comunicacao com o tablet via USB...
"%ADB%" wait-for-device
echo Tablet detectado com sucesso:
"%ADB%" devices -l
echo.

echo [2/3] Restaurando pacotes essenciais do perfil ACS...
echo.

for %%P in (
    com.tcl.camera
    com.google.android.GoogleCamera
    com.android.camera
    com.android.camera2
    com.mediatek.camera
    com.google.android.documentsui
    com.android.documentsui
    com.google.android.apps.nbu.files
    com.tcl.filemanager
    com.android.filemanager
    com.jrdcom.filemanager
    com.sec.android.app.myfiles
    com.tcl.soundrecorder
    com.android.soundrecorder
    com.google.android.soundrecorder
    com.jrdcom.soundrecorder
    com.tcl.calculator
    com.google.android.calculator
    com.android.calculator2
    com.jrdcom.calculator
    com.sec.android.app.popupcalculator
    com.tcl.deskclock
    com.google.android.deskclock
    com.android.deskclock
    com.jrdcom.deskclock
    com.sec.android.app.clockpackage
    com.tcl.gallery
    com.android.gallery3d
    com.android.chrome
    br.gov.saude.esus.territorio
    br.gov.datasus.esusatendimentomobile
    br.gov.saude.acs
    br.gov.saude.ad2
    com.whatsapp
    com.whatsapp.w4b
    com.mdm.corporativo
) do (
    echo Restaurando: %%P
    "%ADB%" shell cmd package install-existing %%P >nul 2>&1
    "%ADB%" shell pm install-existing %%P >nul 2>&1
    "%ADB%" shell pm unsuspend %%P >nul 2>&1
    "%ADB%" shell pm unhide %%P >nul 2>&1
    "%ADB%" shell pm default-state --user 0 %%P >nul 2>&1
    "%ADB%" shell pm enable %%P >nul 2>&1
)

echo.
echo [3/3] Reiniciando servico MDM e sincronizando politicas...
"%ADB%" shell am start -n com.mdm.corporativo/.ui.AtividadeProvisionamentoPrincipal >nul 2>&1
"%ADB%" shell am broadcast -a android.intent.action.BOOT_COMPLETED -n com.mdm.corporativo/.receptor.ReceptorInicializacaoSistema >nul 2>&1

echo.
echo =====================================================================
echo    RESTAURACAO CONCLUIDA COM SUCESSO!
echo    Verifique no tablet: Camera, Files, Gravador, Calculadora e Relogio.
echo =====================================================================
echo.
pause
