@echo off
setlocal EnableExtensions DisableDelayedExpansion

:: ============================================================================
:: DesplegarMorenoPerezEnGithub.bat
::
:: Revisa, compila y publica el repositorio MorenoPerez de forma controlada.
:: El BAT comprueba los errores de Git y npm antes de continuar y solicita
:: confirmación antes de preparar archivos, crear el commit y publicarlo.
::
:: ENTRADA OPCIONAL:
::   Primer parámetro: mensaje descriptivo del commit.
::
:: EJEMPLO:
::   DesplegarMorenoPerezEnGithub.bat "Actualiza la navegación principal"
::
:: SALIDAS:
::   - Commit local opcional.
::   - Publicación opcional en origin/main.
::   - Registro de actividad sin incluir el contenido completo de git diff.
::
:: DEPENDENCIAS:
::   - Windows 11 o compatible.
::   - Git disponible en PATH.
::   - Node.js y npm disponibles en PATH.
::   - PowerShell 5.1 o posterior.
::
:: LIMITACIONES:
::   - La maximización automática puede no funcionar dentro de VS Code o
::     en determinadas configuraciones de Windows Terminal.
::   - Los atajos de tamaño de letra dependen de la terminal utilizada.
::   - El BAT no resuelve conflictos ni ejecuta git pull automáticamente.
::
:: 2026-09-19 - ELIMINADO:
:: Presentación sin colores, detalle completo obligatorio de los cambios y
:: ausencia de resumen visual y registro de ejecución.
::
:: 2026-09-19 - CREADO:
:: Maximización, colores semánticos, pasos numerados, ayuda, visualización
:: opcional del diff completo, resumen final, retirada opcional del área de
:: preparación y registro de cada operación.
:: ============================================================================


:: ============================================================================
:: CONFIGURACIÓN GENERAL
:: ============================================================================

chcp 65001 >nul

:: 2026-09-19 - CREADO:
:: Establece azul claro como fondo predeterminado y blanco como texto.
:: El primer carácter es el fondo; el segundo, el texto.
color 90

set "PROJECT_DIR=D:\__md\_Datos\CodigoFuenteYPlantillas\GitHub\MorenoPerez"
set "ACTIONS_URL=https://github.com/BorkosMoreno/MorenoPerez/actions"
set "EXPECTED_BRANCH=main"
set "COMMIT_MESSAGE=%~1"

set "SCRIPT_DIR=%~dp0"
set "LOG_DIR=%SCRIPT_DIR%registros-despliegue"

set "IN_REPOSITORY=0"
set "LOG_FILE="

:: Obtiene el carácter ESC para utilizar colores ANSI.
for /F "delims=" %%E in ('echo prompt $E^| cmd') do set "ESC=%%E"

:: 2026-09-19 - ELIMINADO:
:: Colores ANSI que no fijaban el fondo y podían restaurarlo a negro.

:: 2026-09-19 - CREADO:
:: Colores oscuros sobre fondo aguamarina claro.
:: El código ANSI 106 mantiene explícitamente el fondo claro.
set "COLOR_RESET=%ESC%[0;30;106m"
set "COLOR_TITLE=%ESC%[34;106m"
set "COLOR_INFO=%ESC%[30;106m"
set "COLOR_COMMAND=%ESC%[90;106m"
set "COLOR_QUESTION=%ESC%[33;106m"
set "COLOR_OK=%ESC%[32;106m"
set "COLOR_WARNING=%ESC%[35;106m"
set "COLOR_ERROR=%ESC%[31;106m"
set "COLOR_VISUAL=%ESC%[34;106m"


title MorenoPerez - Control de compilación y despliegue



:: ============================================================================
:: MENÚ PRINCIPAL
:: ============================================================================

:MENU
cls
echo %COLOR_TITLE%========================================================================%COLOR_RESET%
echo %COLOR_TITLE%  MORENOPEREZ - CONTROL DE COMPILACIÓN Y DESPLIEGUE%COLOR_RESET%
echo %COLOR_TITLE%========================================================================%COLOR_RESET%
echo.
echo %COLOR_INFO%  Repositorio:%COLOR_RESET%
echo %COLOR_COMMAND%  %PROJECT_DIR%%COLOR_RESET%
echo.
echo %COLOR_INFO%  [1] Revisar el estado y los cambios%COLOR_RESET%
echo %COLOR_INFO%  [2] Compilar la web sin publicar%COLOR_RESET%
echo %COLOR_INFO%  [3] Desplegar paso a paso%COLOR_RESET%
echo %COLOR_INFO%  [4] Abrir GitHub Actions%COLOR_RESET%
echo %COLOR_INFO%  [5] Ayuda: explicación de cada operación%COLOR_RESET%
echo %COLOR_INFO%  [0] Salir%COLOR_RESET%
echo.
echo %COLOR_VISUAL%  VISUALIZACIÓN:%COLOR_RESET%
echo %COLOR_INFO%  Maximizar o pantalla completa: F11%COLOR_RESET%
echo %COLOR_INFO%  Aumentar el tamaño de letra: Ctrl + +%COLOR_RESET%
echo %COLOR_INFO%  Disminuir el tamaño de letra: Ctrl + -%COLOR_RESET%
echo %COLOR_COMMAND%  Los atajos pueden depender de la terminal utilizada.%COLOR_RESET%
echo.
choice /C 123450 /N /M "Selecciona una opción [0-5]: "

if errorlevel 6 goto :FIN
if errorlevel 5 goto :AYUDA
if errorlevel 4 goto :ABRIR_ACTIONS
if errorlevel 3 goto :DESPLEGAR
if errorlevel 2 goto :COMPILAR
if errorlevel 1 goto :REVISAR
goto :MENU


:: ============================================================================
:: OPCIÓN 1: REVISAR SIN MODIFICAR EL REPOSITORIO
:: ============================================================================

:REVISAR
cls
call :INICIAR_ESTADO
call :INICIAR_REGISTRO "REVISIÓN"

echo %COLOR_TITLE%========================================================================%COLOR_RESET%
echo %COLOR_TITLE%  REVISIÓN DEL REPOSITORIO%COLOR_RESET%
echo %COLOR_TITLE%========================================================================%COLOR_RESET%
echo.
echo %COLOR_INFO%Esta opción no prepara archivos, no crea commits y no publica nada.%COLOR_RESET%
echo.

call :MOSTRAR_PASO "1" "2" "Comprobar el repositorio"
call :ENTRAR_EN_REPOSITORIO
if errorlevel 1 (
    set "FINAL_STATE=ERROR: no se pudo comprobar el repositorio."
    goto :FINAL_ERROR
)

set "ST_CHECK=OK"
call :LOG "Repositorio comprobado correctamente."

echo.
call :MOSTRAR_PASO "2" "2" "Mostrar el resumen de cambios"

echo.
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_TITLE% ESTADO RESUMIDO%COLOR_RESET%
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
git status --short
if errorlevel 1 goto :ERROR_GIT

echo.
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_TITLE% RESUMEN DE CAMBIOS NO PREPARADOS%COLOR_RESET%
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
git --no-pager diff --stat
if errorlevel 1 goto :ERROR_GIT

echo.
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_TITLE% RESUMEN DE CAMBIOS YA PREPARADOS%COLOR_RESET%
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
git --no-pager diff --cached --stat
if errorlevel 1 goto :ERROR_GIT

set "ST_REVIEW=OK"
call :LOG "Resumen de cambios mostrado."

echo.
echo %COLOR_QUESTION%¿Quieres ver el contenido completo de los cambios?%COLOR_RESET%
echo %COLOR_COMMAND%Puede ser extenso. No modifica ningún archivo.%COLOR_RESET%
choice /C SN /N /M "Mostrar git diff completo [S/N]: "

if errorlevel 2 goto :REVISION_COMPLETADA

echo.
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_TITLE% CONTENIDO COMPLETO DE LOS CAMBIOS NO PREPARADOS%COLOR_RESET%
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
git --no-pager diff
if errorlevel 1 goto :ERROR_GIT

echo.
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_TITLE% CONTENIDO COMPLETO DE LOS CAMBIOS PREPARADOS%COLOR_RESET%
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
git --no-pager diff --cached
if errorlevel 1 goto :ERROR_GIT

:REVISION_COMPLETADA
set "FINAL_STATE=REVISIÓN COMPLETADA: no se ha modificado ni publicado nada."
call :LOG "%FINAL_STATE%"
goto :FINAL_INFORMATIVO


:: ============================================================================
:: OPCIÓN 2: COMPILAR SIN CREAR COMMIT NI PUBLICAR
:: ============================================================================

:COMPILAR
cls
call :INICIAR_ESTADO
call :INICIAR_REGISTRO "COMPILACIÓN LOCAL"

echo %COLOR_TITLE%========================================================================%COLOR_RESET%
echo %COLOR_TITLE%  COMPILACIÓN LOCAL DE MORENOPEREZ%COLOR_RESET%
echo %COLOR_TITLE%========================================================================%COLOR_RESET%
echo.
echo %COLOR_INFO%Esta opción comprobará que Eleventy puede generar la web.%COLOR_RESET%
echo %COLOR_INFO%No preparará archivos, no creará commits y no publicará nada.%COLOR_RESET%
echo.

call :MOSTRAR_PASO "1" "2" "Comprobar el repositorio y las herramientas"
call :ENTRAR_EN_REPOSITORIO
if errorlevel 1 (
    set "FINAL_STATE=ERROR: no se pudo comprobar el repositorio."
    goto :FINAL_ERROR
)

call :COMPROBAR_NPM
if errorlevel 1 (
    set "FINAL_STATE=ERROR: Node.js o npm no están disponibles."
    goto :FINAL_ERROR
)

set "ST_CHECK=OK"
call :LOG "Repositorio, Node.js y npm comprobados."

echo.
call :MOSTRAR_PASO "2" "2" "Compilar la web"

echo.
echo %COLOR_QUESTION%SIGUIENTE ACCIÓN:%COLOR_RESET%
echo %COLOR_INFO%Se ejecutará npm run build.%COLOR_RESET%
echo %COLOR_INFO%Eleventy volverá a generar la carpeta _site.%COLOR_RESET%
echo %COLOR_INFO%_site no se añadirá a Git porque está incluida en .gitignore.%COLOR_RESET%
echo.
choice /C SN /N /M "¿Ejecutar la compilación? [S/N]: "

if errorlevel 2 (
    set "FINAL_STATE=OPERACIÓN CANCELADA: no se ha compilado ni publicado nada."
    call :LOG "%FINAL_STATE%"
    goto :FINAL_INFORMATIVO
)

call :EJECUTAR_COMPILACION
if errorlevel 1 (
    set "FINAL_STATE=ERROR: la compilación de Eleventy ha fallado."
    goto :FINAL_ERROR
)

set "ST_BUILD=OK"
set "FINAL_STATE=COMPILACIÓN LOCAL COMPLETADA: no se ha publicado nada."
call :LOG "%FINAL_STATE%"
goto :FINAL_COMPILACION


:: ============================================================================
:: OPCIÓN 3: DESPLIEGUE COMPLETO Y CONTROLADO
:: ============================================================================

:DESPLEGAR
cls
call :INICIAR_ESTADO
call :INICIAR_REGISTRO "DESPLIEGUE"

echo %COLOR_TITLE%========================================================================%COLOR_RESET%
echo %COLOR_TITLE%  DESPLIEGUE CONTROLADO DE MORENOPEREZ%COLOR_RESET%
echo %COLOR_TITLE%========================================================================%COLOR_RESET%
echo.
echo %COLOR_INFO%El proceso tendrá seis fases:%COLOR_RESET%
echo %COLOR_INFO%  1. Comprobar el repositorio%COLOR_RESET%
echo %COLOR_INFO%  2. Consultar GitHub%COLOR_RESET%
echo %COLOR_INFO%  3. Revisar los cambios%COLOR_RESET%
echo %COLOR_INFO%  4. Compilar la web%COLOR_RESET%
echo %COLOR_INFO%  5. Crear el commit%COLOR_RESET%
echo %COLOR_INFO%  6. Publicar en GitHub%COLOR_RESET%
echo.

call :MOSTRAR_PASO "1" "6" "Comprobar el repositorio y las herramientas"

call :ENTRAR_EN_REPOSITORIO
if errorlevel 1 (
    set "FINAL_STATE=ERROR: no se pudo comprobar el repositorio."
    goto :FINAL_ERROR
)

call :COMPROBAR_NPM
if errorlevel 1 (
    set "FINAL_STATE=ERROR: Node.js o npm no están disponibles."
    goto :FINAL_ERROR
)

set "ST_CHECK=OK"
call :LOG "Repositorio, rama, remoto, Node.js y npm comprobados."

echo.
call :MOSTRAR_PASO "2" "6" "Consultar el estado de GitHub"

echo.
echo %COLOR_QUESTION%SIGUIENTE ACCIÓN:%COLOR_RESET%
echo %COLOR_INFO%Se ejecutará git fetch origin.%COLOR_RESET%
echo %COLOR_INFO%Solo se consultará GitHub; no se modificarán tus archivos.%COLOR_RESET%
echo %COLOR_INFO%Se necesita conexión a Internet.%COLOR_RESET%
echo.
choice /C SN /N /M "¿Consultar el repositorio remoto? [S/N]: "

if errorlevel 2 (
    set "FINAL_STATE=OPERACIÓN CANCELADA: no se ha modificado ni publicado nada."
    call :LOG "%FINAL_STATE%"
    goto :FINAL_INFORMATIVO
)

echo.
echo %COLOR_COMMAND%COMANDO: git fetch origin%COLOR_RESET%
git fetch origin

if errorlevel 1 (
    set "FINAL_STATE=ERROR: no se ha podido consultar origin."
    call :LOG "Falló git fetch origin."
    goto :FINAL_ERROR
)

set "ST_FETCH=OK"
call :LOG "git fetch origin completado."

git show-ref --verify --quiet refs/remotes/origin/main
if errorlevel 1 (
    set "FINAL_STATE=ERROR: no existe la referencia origin/main."
    call :LOG "%FINAL_STATE%"
    goto :FINAL_ERROR
)

call :CALCULAR_DIFERENCIAS_REMOTAS
if errorlevel 1 (
    set "FINAL_STATE=ERROR: no se pudo comparar main con origin/main."
    goto :FINAL_ERROR
)

echo.
echo %COLOR_INFO%Situación respecto a origin/main:%COLOR_RESET%
echo %COLOR_INFO%  Commits locales pendientes de publicar: %AHEAD%%COLOR_RESET%
echo %COLOR_INFO%  Commits remotos pendientes de integrar:  %BEHIND%%COLOR_RESET%
call :LOG "Commits locales pendientes: %AHEAD%. Commits remotos pendientes: %BEHIND%."

if not "%BEHIND%"=="0" (
    set "FINAL_STATE=ERROR: origin/main contiene commits que no están en la copia local."
    echo.
    echo %COLOR_ERROR%El proceso se detiene por seguridad.%COLOR_RESET%
    echo %COLOR_WARNING%Este BAT no ejecuta git pull ni resuelve conflictos automáticamente.%COLOR_RESET%
    echo %COLOR_INFO%Revisa la situación mediante VS Code o Git antes de publicar.%COLOR_RESET%
    call :LOG "%FINAL_STATE%"
    goto :FINAL_ERROR
)

echo.
call :MOSTRAR_PASO "3" "6" "Revisar los cambios"

set "HAS_CHANGES=0"
for /F "delims=" %%A in ('git status --porcelain') do set "HAS_CHANGES=1"

if "%HAS_CHANGES%"=="0" goto :DESPLEGAR_SIN_CAMBIOS


:: ----------------------------------------------------------------------------
:: DESPLIEGUE CON ARCHIVOS MODIFICADOS
:: ----------------------------------------------------------------------------

echo.
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_TITLE% ARCHIVOS MODIFICADOS, NUEVOS O ELIMINADOS%COLOR_RESET%
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
git status --short
if errorlevel 1 goto :ERROR_GIT

echo.
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_TITLE% RESUMEN DE CAMBIOS NO PREPARADOS%COLOR_RESET%
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
git --no-pager diff --stat
if errorlevel 1 goto :ERROR_GIT

echo.
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_TITLE% RESUMEN DE CAMBIOS YA PREPARADOS%COLOR_RESET%
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
git --no-pager diff --cached --stat
if errorlevel 1 goto :ERROR_GIT

set "ST_REVIEW=OK"
call :LOG "Resumen de los cambios mostrado."

echo.
echo %COLOR_QUESTION%¿Quieres ver el contenido completo de git diff?%COLOR_RESET%
echo %COLOR_COMMAND%No es obligatorio y puede ocupar muchas pantallas.%COLOR_RESET%
choice /C SN /N /M "Mostrar el contenido completo [S/N]: "

if errorlevel 2 goto :CONTINUAR_A_COMPILACION

echo.
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_TITLE% CAMBIOS NO PREPARADOS%COLOR_RESET%
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
git --no-pager diff
if errorlevel 1 goto :ERROR_GIT

echo.
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_TITLE% CAMBIOS YA PREPARADOS%COLOR_RESET%
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
git --no-pager diff --cached
if errorlevel 1 goto :ERROR_GIT


:CONTINUAR_A_COMPILACION
echo.
call :MOSTRAR_PASO "4" "6" "Compilar la web"

echo.
echo %COLOR_QUESTION%SIGUIENTE ACCIÓN:%COLOR_RESET%
echo %COLOR_INFO%Se ejecutará npm run build para comprobar la web.%COLOR_RESET%
echo %COLOR_INFO%Todavía no se prepararán archivos ni se creará el commit.%COLOR_RESET%
echo.
choice /C SN /N /M "¿Compilar la web ahora? [S/N]: "

if errorlevel 2 (
    set "FINAL_STATE=OPERACIÓN CANCELADA: no se ha creado ni publicado ningún commit."
    call :LOG "%FINAL_STATE%"
    goto :FINAL_INFORMATIVO
)

call :EJECUTAR_COMPILACION
if errorlevel 1 (
    set "FINAL_STATE=ERROR: la compilación ha fallado; no se ha creado el commit."
    goto :FINAL_ERROR
)

set "ST_BUILD=OK"

echo.
call :MOSTRAR_PASO "5" "6" "Preparar los archivos y crear el commit"

echo.
echo %COLOR_QUESTION%SIGUIENTE ACCIÓN:%COLOR_RESET%
echo %COLOR_INFO%Se ejecutará git add -A.%COLOR_RESET%
echo %COLOR_INFO%Se prepararán los archivos nuevos, modificados y eliminados.%COLOR_RESET%
echo %COLOR_INFO%Todavía no se creará el commit ni se publicará nada.%COLOR_RESET%
echo.
choice /C SN /N /M "¿Preparar todos los cambios? [S/N]: "

if errorlevel 2 (
    set "FINAL_STATE=OPERACIÓN CANCELADA: los cambios no se han preparado."
    call :LOG "%FINAL_STATE%"
    goto :FINAL_INFORMATIVO
)

echo.
echo %COLOR_COMMAND%COMANDO: git add -A%COLOR_RESET%
git add -A

if errorlevel 1 (
    set "FINAL_STATE=ERROR: git add -A no ha terminado correctamente."
    call :LOG "%FINAL_STATE%"
    goto :FINAL_ERROR
)

set "ST_STAGE=OK"
call :LOG "Archivos preparados mediante git add -A."

echo.
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_TITLE% CONTENIDO PREPARADO PARA EL COMMIT%COLOR_RESET%
echo %COLOR_TITLE%------------------------------------------------------------------------%COLOR_RESET%
git status --short
if errorlevel 1 goto :ERROR_GIT

echo.
git --no-pager diff --cached --stat
if errorlevel 1 goto :ERROR_GIT

git diff --cached --quiet
if not errorlevel 1 (
    set "FINAL_STATE=OPERACIÓN FINALIZADA: no hay cambios preparados para el commit."
    call :LOG "%FINAL_STATE%"
    goto :FINAL_INFORMATIVO
)

echo.
echo %COLOR_QUESTION%¿Quieres ver ahora el contenido completo del commit propuesto?%COLOR_RESET%
choice /C SN /N /M "Mostrar git diff --cached completo [S/N]: "

if errorlevel 2 goto :DECIDIR_SOBRE_COMMIT

echo.
git --no-pager diff --cached
if errorlevel 1 goto :ERROR_GIT


:DECIDIR_SOBRE_COMMIT
echo.
echo %COLOR_QUESTION%ELIGE QUÉ HACER CON LOS ARCHIVOS PREPARADOS:%COLOR_RESET%
echo.
echo %COLOR_INFO%  [1] Continuar y crear el commit%COLOR_RESET%
echo %COLOR_INFO%  [2] Retirar todos los archivos del área de preparación%COLOR_RESET%
echo %COLOR_INFO%      Los cambios del disco NO se borrarán.%COLOR_RESET%
echo %COLOR_INFO%  [3] Volver al menú y dejarlos preparados%COLOR_RESET%
echo.
choice /C 123 /N /M "Selecciona una opción [1-3]: "

if errorlevel 3 goto :DEJAR_PREPARADOS
if errorlevel 2 goto :RETIRAR_PREPARADOS
if errorlevel 1 goto :SOLICITAR_MENSAJE


:RETIRAR_PREPARADOS
echo.
echo %COLOR_QUESTION%CONFIRMACIÓN:%COLOR_RESET%
echo %COLOR_INFO%Se ejecutará git restore --staged .%COLOR_RESET%
echo %COLOR_INFO%Se retirarán todos los archivos del área de preparación.%COLOR_RESET%
echo %COLOR_INFO%Los cambios realizados en los archivos permanecerán intactos.%COLOR_RESET%
echo.
choice /C SN /N /M "¿Retirar todos los archivos preparados? [S/N]: "

if errorlevel 2 goto :DECIDIR_SOBRE_COMMIT

git restore --staged .

if errorlevel 1 (
    set "FINAL_STATE=ERROR: no se pudieron retirar los archivos preparados."
    call :LOG "%FINAL_STATE%"
    goto :FINAL_ERROR
)

set "ST_STAGE=RETIRADO"
set "FINAL_STATE=OPERACIÓN CANCELADA: los cambios se han retirado del área de preparación."
call :LOG "%FINAL_STATE%"
goto :FINAL_INFORMATIVO


:DEJAR_PREPARADOS
set "FINAL_STATE=COMMIT NO CREADO: los cambios permanecen preparados localmente."
call :LOG "%FINAL_STATE%"
goto :FINAL_COMMIT_LOCAL


:SOLICITAR_MENSAJE
if defined COMMIT_MESSAGE goto :CONFIRMAR_COMMIT

echo.
set /P "COMMIT_MESSAGE=Introduce el mensaje descriptivo del commit: "

if not defined COMMIT_MESSAGE (
    echo.
    echo %COLOR_ERROR%ERROR: el mensaje no puede estar vacío.%COLOR_RESET%
    goto :DECIDIR_SOBRE_COMMIT
)


:CONFIRMAR_COMMIT
echo.
echo %COLOR_INFO%Mensaje del commit:%COLOR_RESET%
powershell.exe -NoProfile -Command "Write-Host ('  ' + $env:COMMIT_MESSAGE)"

if errorlevel 1 (
    set "FINAL_STATE=ERROR: no se ha podido procesar el mensaje del commit."
    goto :FINAL_ERROR
)

echo.
echo %COLOR_INFO%Git añadirá automáticamente la fecha y hora al mensaje.%COLOR_RESET%
echo.
echo %COLOR_QUESTION%SIGUIENTE ACCIÓN:%COLOR_RESET%
echo %COLOR_INFO%Se creará un commit local.%COLOR_RESET%
echo %COLOR_INFO%Todavía no se publicará nada en GitHub.%COLOR_RESET%
echo.
choice /C SN /N /M "¿Crear el commit? [S/N]: "

if errorlevel 2 goto :DECIDIR_SOBRE_COMMIT

echo.
echo %COLOR_COMMAND%Creando el commit local...%COLOR_RESET%

:: PowerShell construye el mensaje para evitar que caracteres habituales
:: del texto sean interpretados como operadores por CMD.
powershell.exe -NoProfile -Command ^
  "$mensaje = $env:COMMIT_MESSAGE; " ^
  "$fecha = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'; " ^
  "& git commit -m ($mensaje + ' (' + $fecha + ')'); " ^
  "exit $LASTEXITCODE"

if errorlevel 1 (
    set "FINAL_STATE=ERROR: no se ha podido crear el commit."
    call :LOG "%FINAL_STATE%"
    goto :FINAL_ERROR
)

set "ST_COMMIT=OK"
call :LOG "Commit local creado correctamente."

for /F "delims=" %%H in ('git rev-parse --short HEAD 2^>nul') do set "COMMIT_HASH=%%H"
if defined COMMIT_HASH call :LOG "Commit creado: %COMMIT_HASH%."

call :CALCULAR_DIFERENCIAS_REMOTAS
if errorlevel 1 (
    set "FINAL_STATE=ERROR: no se pudo comprobar el commit creado."
    goto :FINAL_ERROR
)

goto :CONFIRMAR_PUSH


:: ----------------------------------------------------------------------------
:: NO HAY ARCHIVOS MODIFICADOS
:: ----------------------------------------------------------------------------

:DESPLEGAR_SIN_CAMBIOS
set "ST_REVIEW=OK"

echo.
echo %COLOR_OK%No hay archivos modificados, nuevos o eliminados.%COLOR_RESET%
call :LOG "El directorio de trabajo no contiene cambios."

if "%AHEAD%"=="0" (
    set "FINAL_STATE=OPERACIÓN FINALIZADA: no hay cambios ni commits pendientes."
    call :LOG "%FINAL_STATE%"
    goto :FINAL_INFORMATIVO
)

echo.
echo %COLOR_WARNING%Hay %AHEAD% commit o commits locales pendientes de publicar.%COLOR_RESET%
echo %COLOR_INFO%La web se compilará antes de ofrecer la publicación.%COLOR_RESET%

echo.
call :MOSTRAR_PASO "4" "6" "Compilar la web"

echo.
choice /C SN /N /M "¿Compilar antes de publicar los commits pendientes? [S/N]: "

if errorlevel 2 (
    set "FINAL_STATE=COMMIT LOCAL: no se ha publicado en GitHub."
    call :LOG "%FINAL_STATE%"
    goto :FINAL_COMMIT_LOCAL
)

call :EJECUTAR_COMPILACION
if errorlevel 1 (
    set "FINAL_STATE=ERROR: la compilación ha fallado; no se ha publicado."
    goto :FINAL_ERROR
)

set "ST_BUILD=OK"
set "ST_COMMIT=YA EXISTÍA"


:: ----------------------------------------------------------------------------
:: PUBLICACIÓN EN GITHUB
:: ----------------------------------------------------------------------------

:CONFIRMAR_PUSH
echo.
call :MOSTRAR_PASO "6" "6" "Publicar en GitHub"

echo.
echo %COLOR_QUESTION%SIGUIENTE ACCIÓN:%COLOR_RESET%
echo %COLOR_INFO%Se ejecutará git push origin main.%COLOR_RESET%
echo %COLOR_INFO%Se publicarán todos los commits locales pendientes.%COLOR_RESET%
echo %COLOR_INFO%GitHub Actions comenzará automáticamente el despliegue.%COLOR_RESET%
echo.
choice /C SN /N /M "¿Publicar ahora en origin/main? [S/N]: "

if errorlevel 2 (
    set "ST_PUSH=NO EJECUTADO"
    set "FINAL_STATE=COMMIT LOCAL CREADO: todavía no se ha publicado en GitHub."
    call :LOG "%FINAL_STATE%"
    goto :FINAL_COMMIT_LOCAL
)

echo.
echo %COLOR_COMMAND%COMANDO: git push origin main%COLOR_RESET%
git push origin main

if errorlevel 1 (
    set "ST_PUSH=ERROR"
    set "FINAL_STATE=ERROR: git push ha fallado; no se puede confirmar el despliegue."
    call :LOG "%FINAL_STATE%"
    goto :FINAL_ERROR
)

set "ST_PUSH=OK"
set "FINAL_STATE=PUBLICACIÓN COMPLETADA: GitHub Actions está procesando el despliegue."
call :LOG "%FINAL_STATE%"
goto :FINAL_PUBLICACION


:: ============================================================================
:: OPCIÓN 4: ABRIR GITHUB ACTIONS
:: ============================================================================

:ABRIR_ACTIONS
start "" "%ACTIONS_URL%"

if errorlevel 1 (
    echo.
    echo %COLOR_ERROR%No se ha podido abrir el navegador.%COLOR_RESET%
    echo %COLOR_INFO%Abre manualmente:%COLOR_RESET%
    echo %COLOR_COMMAND%%ACTIONS_URL%%COLOR_RESET%
    echo.
    pause
)

goto :MENU


:: ============================================================================
:: OPCIÓN 5: AYUDA
:: ============================================================================

:AYUDA
cls
echo %COLOR_TITLE%========================================================================%COLOR_RESET%
echo %COLOR_TITLE%  AYUDA DEL DESPLIEGUE DE MORENOPEREZ%COLOR_RESET%
echo %COLOR_TITLE%========================================================================%COLOR_RESET%
echo.
echo %COLOR_TITLE%[1] REVISAR EL ESTADO Y LOS CAMBIOS%COLOR_RESET%
echo %COLOR_INFO%Muestra qué archivos han cambiado y un resumen de las diferencias.%COLOR_RESET%
echo %COLOR_INFO%No modifica el repositorio.%COLOR_RESET%
echo.
echo %COLOR_TITLE%[2] COMPILAR LA WEB SIN PUBLICAR%COLOR_RESET%
echo %COLOR_INFO%Ejecuta npm run build para comprobar que Eleventy puede generar _site.%COLOR_RESET%
echo %COLOR_INFO%No crea commits y no publica nada.%COLOR_RESET%
echo.
echo %COLOR_TITLE%[3] DESPLEGAR PASO A PASO%COLOR_RESET%
echo %COLOR_INFO%Comprueba Git, consulta GitHub, revisa los cambios, compila,%COLOR_RESET%
echo %COLOR_INFO%crea el commit y, solo con tu confirmación, ejecuta git push.%COLOR_RESET%
echo.
echo %COLOR_TITLE%CONCEPTOS%COLOR_RESET%
echo.
echo %COLOR_INFO%Preparar cambios:%COLOR_RESET%
echo %COLOR_COMMAND%git add -A selecciona los archivos que formarán el commit.%COLOR_RESET%
echo.
echo %COLOR_INFO%Commit:%COLOR_RESET%
echo %COLOR_COMMAND%Guarda una versión local de los cambios en el historial de Git.%COLOR_RESET%
echo.
echo %COLOR_INFO%Push:%COLOR_RESET%
echo %COLOR_COMMAND%Envía los commits locales a GitHub. Este es el paso que activa%COLOR_RESET%
echo %COLOR_COMMAND%el despliegue mediante GitHub Actions.%COLOR_RESET%
echo.
echo %COLOR_INFO%GitHub Actions:%COLOR_RESET%
echo %COLOR_COMMAND%Instala las dependencias, compila la web y la publica en Pages.%COLOR_RESET%
echo.
echo %COLOR_TITLE%SIGNIFICADO DE LOS COLORES%COLOR_RESET%
echo.
echo %COLOR_TITLE%  Cian:     títulos y pasos%COLOR_RESET%
echo %COLOR_INFO%  Blanco:   información normal%COLOR_RESET%
echo %COLOR_QUESTION%  Amarillo: preguntas y confirmaciones%COLOR_RESET%
echo %COLOR_OK%  Verde:    operación correcta%COLOR_RESET%
echo %COLOR_WARNING%  Magenta:  aviso importante%COLOR_RESET%
echo %COLOR_ERROR%  Rojo:     error que detiene el proceso%COLOR_RESET%
echo %COLOR_COMMAND%  Gris:     comandos o información secundaria%COLOR_RESET%
echo.
echo %COLOR_TITLE%VISUALIZACIÓN%COLOR_RESET%
echo %COLOR_INFO%  F11: pantalla completa o maximización, según la terminal.%COLOR_RESET%
echo %COLOR_INFO%  Ctrl + +: aumentar el tamaño de la letra.%COLOR_RESET%
echo %COLOR_INFO%  Ctrl + -: disminuir el tamaño de la letra.%COLOR_RESET%
echo.
echo %COLOR_WARNING%El BAT no ejecuta git pull ni resuelve conflictos automáticamente.%COLOR_RESET%
echo %COLOR_WARNING%Si origin/main está adelantado, el proceso se detiene.%COLOR_RESET%
echo.
pause
goto :MENU


:: ============================================================================
:: SUBRUTINAS DE ESTADO Y PRESENTACIÓN
:: ============================================================================

:INICIAR_ESTADO
set "ST_CHECK=--"
set "ST_FETCH=--"
set "ST_REVIEW=--"
set "ST_BUILD=--"
set "ST_STAGE=--"
set "ST_COMMIT=--"
set "ST_PUSH=--"
set "FINAL_STATE="
set "COMMIT_HASH="
set "AHEAD="
set "BEHIND="
exit /B 0


:MOSTRAR_PASO
echo.
echo %COLOR_TITLE%========================================================================%COLOR_RESET%
echo %COLOR_TITLE%  PASO %~1 DE %~2 - %~3%COLOR_RESET%
echo %COLOR_TITLE%========================================================================%COLOR_RESET%
exit /B 0


:MOSTRAR_RESUMEN
echo.
echo %COLOR_TITLE%========================================================================%COLOR_RESET%
echo %COLOR_TITLE%  RESUMEN DE LA OPERACIÓN%COLOR_RESET%
echo %COLOR_TITLE%========================================================================%COLOR_RESET%
echo.
call :MOSTRAR_LINEA_ESTADO "%ST_CHECK%" "Repositorio y herramientas comprobados"
call :MOSTRAR_LINEA_ESTADO "%ST_FETCH%" "Repositorio remoto consultado"
call :MOSTRAR_LINEA_ESTADO "%ST_REVIEW%" "Cambios revisados"
call :MOSTRAR_LINEA_ESTADO "%ST_BUILD%" "Web compilada"
call :MOSTRAR_LINEA_ESTADO "%ST_STAGE%" "Archivos preparados"
call :MOSTRAR_LINEA_ESTADO "%ST_COMMIT%" "Commit local"
call :MOSTRAR_LINEA_ESTADO "%ST_PUSH%" "Publicación en GitHub"
echo.
exit /B 0


:MOSTRAR_LINEA_ESTADO
if /I "%~1"=="OK" (
    echo %COLOR_OK%  [OK] %~2%COLOR_RESET%
    exit /B 0
)

if /I "%~1"=="ERROR" (
    echo %COLOR_ERROR%  [ERROR] %~2%COLOR_RESET%
    exit /B 0
)

if /I "%~1"=="RETIRADO" (
    echo %COLOR_WARNING%  [RETIRADO] %~2%COLOR_RESET%
    exit /B 0
)

if /I "%~1"=="NO EJECUTADO" (
    echo %COLOR_WARNING%  [NO] %~2%COLOR_RESET%
    exit /B 0
)

if /I "%~1"=="YA EXISTÍA" (
    echo %COLOR_OK%  [LOCAL] %~2%COLOR_RESET%
    exit /B 0
)

echo %COLOR_COMMAND%  [--] %~2%COLOR_RESET%
exit /B 0


:: ============================================================================
:: SUBRUTINAS DEL REGISTRO
:: ============================================================================

:INICIAR_REGISTRO
if not exist "%LOG_DIR%\" mkdir "%LOG_DIR%" >nul 2>&1

set "LOG_TIMESTAMP="
for /F "delims=" %%T in ('powershell.exe -NoProfile -Command "Get-Date -Format yyyy-MM-dd--HH-mm-ss"') do set "LOG_TIMESTAMP=%%T"

if not defined LOG_TIMESTAMP set "LOG_TIMESTAMP=fecha-desconocida"

set "LOG_FILE=%LOG_DIR%\despliegue-%LOG_TIMESTAMP%.txt"

> "%LOG_FILE%" echo ============================================================
>>"%LOG_FILE%" echo Registro de MorenoPerez
>>"%LOG_FILE%" echo Operación: %~1
>>"%LOG_FILE%" echo Inicio: %DATE% %TIME%
>>"%LOG_FILE%" echo Repositorio: %PROJECT_DIR%
>>"%LOG_FILE%" echo ============================================================
>>"%LOG_FILE%" echo.

exit /B 0


:LOG
if not defined LOG_FILE exit /B 0
>>"%LOG_FILE%" echo [%DATE% %TIME%] %~1
exit /B 0


:ESCRIBIR_RESUMEN_REGISTRO
if not defined LOG_FILE exit /B 0

>>"%LOG_FILE%" echo.
>>"%LOG_FILE%" echo -------------------- RESUMEN --------------------
>>"%LOG_FILE%" echo Comprobación: %ST_CHECK%
>>"%LOG_FILE%" echo Consulta remota: %ST_FETCH%
>>"%LOG_FILE%" echo Revisión: %ST_REVIEW%
>>"%LOG_FILE%" echo Compilación: %ST_BUILD%
>>"%LOG_FILE%" echo Preparación: %ST_STAGE%
>>"%LOG_FILE%" echo Commit: %ST_COMMIT%
>>"%LOG_FILE%" echo Push: %ST_PUSH%
if defined COMMIT_HASH >>"%LOG_FILE%" echo Hash del commit: %COMMIT_HASH%
>>"%LOG_FILE%" echo Resultado: %FINAL_STATE%
>>"%LOG_FILE%" echo Fin: %DATE% %TIME%
>>"%LOG_FILE%" echo -------------------------------------------------
exit /B 0


:: ============================================================================
:: SUBRUTINAS DE COMPROBACIÓN
:: ============================================================================

:ENTRAR_EN_REPOSITORIO
set "IN_REPOSITORY=0"
set "CURRENT_BRANCH="

where git.exe >nul 2>&1
if errorlevel 1 (
    echo %COLOR_ERROR%ERROR: Git no está disponible en PATH.%COLOR_RESET%
    echo %COLOR_INFO%Comprueba la instalación de Git y reinicia la consola.%COLOR_RESET%
    exit /B 1
)

if not exist "%PROJECT_DIR%\" (
    echo %COLOR_ERROR%ERROR: no existe el directorio configurado:%COLOR_RESET%
    echo %COLOR_COMMAND%%PROJECT_DIR%%COLOR_RESET%
    exit /B 1
)

pushd "%PROJECT_DIR%"
if errorlevel 1 (
    echo %COLOR_ERROR%ERROR: no se ha podido acceder al directorio.%COLOR_RESET%
    exit /B 1
)

set "IN_REPOSITORY=1"

git rev-parse --is-inside-work-tree >nul 2>&1
if errorlevel 1 (
    echo %COLOR_ERROR%ERROR: el directorio no es un repositorio Git válido.%COLOR_RESET%
    call :SALIR_DEL_REPOSITORIO
    exit /B 1
)

for /F "delims=" %%B in ('git branch --show-current 2^>nul') do set "CURRENT_BRANCH=%%B"

if not defined CURRENT_BRANCH (
    echo %COLOR_ERROR%ERROR: no se ha podido determinar la rama actual.%COLOR_RESET%
    call :SALIR_DEL_REPOSITORIO
    exit /B 1
)

if /I not "%CURRENT_BRANCH%"=="%EXPECTED_BRANCH%" (
    echo %COLOR_ERROR%ERROR: la rama actual es "%CURRENT_BRANCH%".%COLOR_RESET%
    echo %COLOR_INFO%Este BAT solo permite publicar desde "%EXPECTED_BRANCH%".%COLOR_RESET%
    call :SALIR_DEL_REPOSITORIO
    exit /B 1
)

git remote get-url origin >nul 2>&1
if errorlevel 1 (
    echo %COLOR_ERROR%ERROR: no está configurado el remoto origin.%COLOR_RESET%
    call :SALIR_DEL_REPOSITORIO
    exit /B 1
)

echo %COLOR_INFO%Directorio:%COLOR_RESET%
echo %COLOR_COMMAND%  %CD%%COLOR_RESET%
echo.
echo %COLOR_INFO%Rama actual:%COLOR_RESET%
echo %COLOR_COMMAND%  %CURRENT_BRANCH%%COLOR_RESET%
echo.
echo %COLOR_INFO%Remoto origin:%COLOR_RESET%
git remote get-url origin

exit /B 0


:COMPROBAR_NPM
where node.exe >nul 2>&1
if errorlevel 1 (
    echo %COLOR_ERROR%ERROR: Node.js no está disponible en PATH.%COLOR_RESET%
    exit /B 1
)

where npm.cmd >nul 2>&1
if errorlevel 1 (
    echo %COLOR_ERROR%ERROR: npm no está disponible en PATH.%COLOR_RESET%
    exit /B 1
)

if not exist "package.json" (
    echo %COLOR_ERROR%ERROR: no se encuentra package.json.%COLOR_RESET%
    exit /B 1
)

echo.
echo %COLOR_INFO%Versión de Node.js:%COLOR_RESET%
node --version

echo %COLOR_INFO%Versión de npm:%COLOR_RESET%
call npm --version

exit /B 0


:EJECUTAR_COMPILACION
echo.
echo %COLOR_COMMAND%COMANDO: npm run build%COLOR_RESET%
echo.

call npm run build

if errorlevel 1 (
    set "ST_BUILD=ERROR"
    echo.
    echo %COLOR_ERROR%ERROR: la compilación de Eleventy ha fallado.%COLOR_RESET%
    call :LOG "La compilación npm run build ha fallado."
    exit /B 1
)

echo.
echo %COLOR_OK%[OK] Compilación completada correctamente.%COLOR_RESET%
call :LOG "Compilación npm run build completada."
exit /B 0


:CALCULAR_DIFERENCIAS_REMOTAS
set "AHEAD="
set "BEHIND="

for /F "delims=" %%A in ('git rev-list --count origin/main..HEAD 2^>nul') do set "AHEAD=%%A"
for /F "delims=" %%B in ('git rev-list --count HEAD..origin/main 2^>nul') do set "BEHIND=%%B"

if not defined AHEAD (
    echo %COLOR_ERROR%ERROR: no se pudieron calcular los commits locales.%COLOR_RESET%
    exit /B 1
)

if not defined BEHIND (
    echo %COLOR_ERROR%ERROR: no se pudieron calcular los commits remotos.%COLOR_RESET%
    exit /B 1
)

exit /B 0


:SALIR_DEL_REPOSITORIO
if "%IN_REPOSITORY%"=="1" (
    popd
    set "IN_REPOSITORY=0"
)
exit /B 0


:: ============================================================================
:: RESULTADOS FINALES
:: ============================================================================

:FINAL_COMPILACION
call :MOSTRAR_RESUMEN
echo.
echo %COLOR_OK%========================================================================%COLOR_RESET%
echo %COLOR_OK%  %FINAL_STATE%%COLOR_RESET%
echo %COLOR_OK%========================================================================%COLOR_RESET%
goto :CERRAR_OPERACION


:FINAL_COMMIT_LOCAL
call :MOSTRAR_RESUMEN
echo.
echo %COLOR_WARNING%========================================================================%COLOR_RESET%
echo %COLOR_WARNING%  %FINAL_STATE%%COLOR_RESET%
echo %COLOR_WARNING%========================================================================%COLOR_RESET%
echo.
echo %COLOR_INFO%No se ha iniciado un nuevo despliegue en GitHub Actions.%COLOR_RESET%
goto :CERRAR_OPERACION


:FINAL_PUBLICACION
call :MOSTRAR_RESUMEN
echo.
echo %COLOR_OK%========================================================================%COLOR_RESET%
echo %COLOR_OK%  %FINAL_STATE%%COLOR_RESET%
echo %COLOR_OK%========================================================================%COLOR_RESET%
echo.
echo %COLOR_INFO%Estado de los despliegues:%COLOR_RESET%
echo %COLOR_COMMAND%%ACTIONS_URL%%COLOR_RESET%
echo.
choice /C SN /N /M "¿Abrir GitHub Actions en el navegador? [S/N]: "

if errorlevel 2 goto :CERRAR_OPERACION

start "" "%ACTIONS_URL%"
goto :CERRAR_OPERACION


:FINAL_ERROR
call :MOSTRAR_RESUMEN
echo.
echo %COLOR_ERROR%========================================================================%COLOR_RESET%
echo %COLOR_ERROR%  %FINAL_STATE%%COLOR_RESET%
echo %COLOR_ERROR%========================================================================%COLOR_RESET%
echo.
echo %COLOR_WARNING%El proceso se ha detenido para evitar continuar en un estado incierto.%COLOR_RESET%
goto :CERRAR_OPERACION


:FINAL_INFORMATIVO
call :MOSTRAR_RESUMEN
echo.
echo %COLOR_INFO%========================================================================%COLOR_RESET%
echo %COLOR_INFO%  %FINAL_STATE%%COLOR_RESET%
echo %COLOR_INFO%========================================================================%COLOR_RESET%
goto :CERRAR_OPERACION


:ERROR_GIT
set "FINAL_STATE=ERROR: un comando Git no ha terminado correctamente."
call :LOG "%FINAL_STATE%"
goto :FINAL_ERROR


:CERRAR_OPERACION
call :ESCRIBIR_RESUMEN_REGISTRO
call :SALIR_DEL_REPOSITORIO

echo.
if defined LOG_FILE (
    echo %COLOR_INFO%Registro guardado en:%COLOR_RESET%
    echo %COLOR_COMMAND%"%LOG_FILE%"%COLOR_RESET%
)

echo.
pause
goto :MENU


:: ============================================================================
:: SALIDA DEL PROGRAMA
:: ============================================================================

:FIN
call :SALIR_DEL_REPOSITORIO
echo.
echo %COLOR_INFO%Programa finalizado.%COLOR_RESET%

:: 2026-09-19 - CREADO:
:: Restaura el esquema habitual de consola: fondo negro y texto gris claro.
color 07

endlocal
exit /B 0