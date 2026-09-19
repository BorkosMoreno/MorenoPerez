MORENOPEREZ.ES — ENTORNO Y MEDIOS DE TRABAJO (RESUMEN RÁPIDO)

Versión 1.0 — 06/09/2026 — Autor: BorkosMoreno


1. OBJETIVO DE LA WEB

La web www.morenoperez.es es una web general que sirve como contenedor de los
proyectos. Está alojada en GitHub Pages y se genera con Eleventy (sitio
estático). Contiene hoy:

   •   Proyecto "Monitores eléctricos" (página del monitor de consumo)
   •   Carpeta de utilidades de despliegue (scripts .bat, fuera del repo)
   •   Proyecto CloudflareMonitorShelly (backend independiente, ver punto 6)

Este documento describe el entorno, las herramientas, las cuentas y la forma
de trabajar. Sirve como punto de partida para cualquier persona nueva o para
cualquier proyecto futuro.


2. LA WEB Y EL DOMINIO

   •   Dominio: morenoperez.es, comprado en Ionos.
   •   Alojamiento: GitHub Pages (gratuito), despliegue automático con
       GitHub Actions.
   •   DNS en Ionos (verificado): la web apunta a las 4 IP de GitHub Pages:
       185.199.108.153 / 185.199.109.153 / 185.199.110.153 / 185.199.111.153
       (tanto morenoperez.es como www.morenoperez.es).
   •   Correo del dominio: gestionado por Ionos (registros MX mx00.ionos.es y
       mx01.ionos.es). No modificar esos registros.
   •   HTTPS forzado: activado en GitHub (Settings ? Pages ? Enforce HTTPS).
   •   Web en producción: https://morenoperez.es
   •   Repositorio: https://github.com/BorkosMoreno/MorenoPerez
   •   Estado de los despliegues:
       https://github.com/BorkosMoreno/MorenoPerez/actions


3. DISPOSITIVO MONITORIZADO (SHELLY EM)

   •   Dispositivo: relé Shelly EM (gen1), pack con dos pinzas amperimétricas.
   •   Pinza de 50 A, entrada 1: mide el circuito de AEROTERMIA.
   •   Pinza de 120 A, entrada 2: mide el consumo TOTAL de la vivienda.
   •   Ambas instaladas en el cuadro eléctrico.
   •   IP fija en la red local: http://192.168.0.62/
       (en el navegador muestra el consumo instantáneo).
   •   Descarga de históricos por minutos:
       - Aerotermia:   http://192.168.0.62/emeter/0/em_data.csv
       - Casa (total): http://192.168.0.62/emeter/1/em_data.csv
   •   Device ID: 48E729685C49 (80157669350473)
   •   Servidor cloud de Shelly: https://shelly-235-eu.shelly.cloud
   •   Existe cuenta en shelly.cloud (credenciales fuera de este documento).


4. CUENTAS Y RESPONSABILIDADES

   •   GitHub: usuario BorkosMoreno.
   •   Cloudflare: usuario BorkosMoreno.
   •   Ionos (dominio y correo): BorkosMoreno.
   •   Shelly Cloud: BorkosMoreno.
   •   Todas las cuentas son personales y están administradas únicamente por
       BorkosMoreno. No hay cuentas compartidas.


5. HERRAMIENTAS INSTALADAS EN EL PC (WINDOWS 11)

   Herramienta | Versión | Uso
   Visual Studio Code (español) | — | Editor. Gestión de GitHub y Copilot (gratuito)
   Git | 2.55.0.windows.3 | Control de versiones
   Node.js | v24.18.0 LTS | Entorno de ejecución (build de la web)
   npm | 11.16.0 | Gestor de paquetes
   Wrangler (npx wrangler) | 4.114.0 | Despliegue/gestión en Cloudflare

   Nota: el despliegue automático (GitHub Actions) usa Node 20.


6. PROYECTO CLOUDFLARE (EXISTENTE)

   •   Nombre: CloudflareMonitorShelly. Repositorio y despliegue
       independientes de la web.
   •   Un Cloudflare Worker llamado worker-monitor-shelly-aerotermia llama a
       la API de Shelly Cloud cada minuto (Cron Trigger) y almacena los datos
       en una base de datos Cloudflare D1.
   •   Código del Worker: src\worker.js (en el repositorio del proyecto).
   •   Base de datos D1: bbdd-monitor-shelly-aerotermia, definición en
       sql\schema.sql, vinculada al Worker.
   •   Ejecución manual: https://worker-monitor-shelly-aerotermia.borkosmoreno.workers.dev/trigger
   •   Lleva tiempo funcionando: ya hay datos acumulados de varios días.
   •   Su estructura local está en:
       D:\__md\_Datos\CodigoFuenteYPlantillas\GitHub\CloudflareMonitorShelly


7. PÁGINA DEL MONITOR EN LA WEB

   •   Página: src\proyectos\monitores-electricos\shelly-bip30.njk
   •   "BIP30" es el nombre del domicilio monitorizado.
   •   Cuelga de la página principal https://morenoperez.es/ y hereda su
       diseño: el sitio separa estilo y datos para que las páginas que cuelgan
       los reutilicen.


8. STACK TECNOLÓGICO

   Herramienta | Justificación
   Eleventy (11ty) v3.x | Generador estático sencillo y rápido; mezcla Markdown y HTML
   Nunjucks | Motor de plantillas integrado en 11ty, ideal para layouts y partials
   CSS vanilla | Un único estilos.css con variables CSS. Sin frameworks
   JavaScript mínimo | Solo para interacciones (p. ej. Chart.js para gráficos)
   Git + GitHub | Control de versiones y despliegue
   GitHub Actions | Pipeline de build y deploy automático
   Visual Studio Code | Editor recomendado (con Copilot opcional)


9. ESTRUCTURA LOCAL DE CARPETAS

   D:\__md\_Datos\CodigoFuenteYPlantillas\GitHub\
      +-- MorenoPerez\              ? repositorio de la web
      +-- CloudflareMonitorShelly\  ? repositorio del backend Cloudflare
      +-- bat-y-script\             ? scripts de utilidad (no es repositorio)
      +-- (proyectos futuros)


10. FORMA DE TRABAJO (GIT)

   •   Los proyectos independientes tienen, por regla general, su propio
       repositorio Git. Puede haber carpetas bajo GitHub que no sean
       repositorios (p. ej. bat-y-script).
   •   Se trabaja con commits directamente en la rama main.
   •   Nombres de archivos, carpetas y commits: en español siempre que sea
       posible, en minúsculas separadas por guiones.
   •   Despliegue de la web con el script:
       D:\__md\_Datos\CodigoFuenteYPlantillas\GitHub\bat-y-script\DesplegarMorenoPerezEnGithub.bat
       El script hace: git status ? git add . ? git status ? git commit
       (añade fecha y hora al mensaje) ? git push origin main, con pausas para
       revisar cada paso. Acepta el mensaje como parámetro.
   •   Al hacer push, GitHub Actions compila y publica solo (1-2 minutos).
   •   Para probar la web en local: npm start y abrir http://localhost:8080


11. COPIAS DE SEGURIDAD Y LICENCIA

   •   Copia de seguridad: se realiza diariamente una copia de seguridad de
       todo el PC, que incluye los repositorios.
   •   Licencia: package.json declara "UNLICENSED" y LICENSE está vacío. El
       código se mantiene SIN licencia pública y con todos los derechos
       reservados.


12. REFERENCIAS

   •   Arquitectura de la web (documento completo):
       docs\arquitectura-morenoperez.md
   •   Entorno, estructura y forma de trabajo (documento completo):
       docs\entorno-estructura-y-forma-de-trabajo.md
   •   Web: https://morenoperez.es
   •   Repositorio: https://github.com/BorkosMoreno/MorenoPerez
   •   Despliegues: https://github.com/BorkosMoreno/MorenoPerez/actions
   •   Panel Cloudflare: https://dash.cloudflare.com