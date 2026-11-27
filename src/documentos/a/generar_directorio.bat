@echo off
REM ==============================================================================
# Este script ha sido creado para vosotros.
# Su única función es ejecutar el procesador de PowerShell de forma transparente,
# ignorando las políticas restrictivas de ejecución de Windows.
REM ==============================================================================

SET SCRIPT_PATH="D:\__md\_Datos\CodigoFuenteYPlantillas\GitHub\MorenoPerez\src\documentos\generar_directorio.ps1"

echo Procesando directorio de enlaces...
powershell -NoProfile -ExecutionPolicy Bypass -File %SCRIPT_PATH%
pause