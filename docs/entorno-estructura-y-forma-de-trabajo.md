# Entorno, estructura y forma de trabajo — ecosistema MorenoPerez

| Campo | Valor |
|---|---|
| Versión | 1.0 |
| Fecha | 2026-09-06 |
| Alcance | Entorno, herramientas, cuentas, estructura y forma de trabajo. NO la arquitectura interna de cada proyecto. |
| Documento hermano | `docs/arquitectura-morenoperez.md` (cómo está construida la web) |
| Resumen rápido | `README.doc` en la raíz (Word; GitHub no lo renderiza) |
| Audiencia | Cualquier persona (o asistente de IA) que vaya a trabajar en cualquier proyecto del ecosistema |

---

## 1. Qué documenta este documento (y qué no)

**SÍ documenta:** dónde viven los proyectos, con qué herramientas y versiones se
trabaja, qué cuentas y servicios se usan, cómo se pasa de editar a publicado,
las convenciones de nombres e idioma, y las copias de seguridad.

**NO documenta:** cómo está construido cada proyecto. Eso corresponde a:

- La web `morenoperez.es` → `docs/arquitectura-morenoperez.md`
- `CloudflareMonitorShelly` → documento propio pendiente de redactar

Si este documento contradice a un documento de proyecto, manda el documento de
proyecto y avísase para corregir este.

Los proyectos existentes se mencionan **solo para saber que existen** y con los
datos generales de su ficha; su detalle técnico está fuera de este documento.

---

## 2. El ecosistema en una imagen

```
PC Windows 11
D:\__md\_Datos\CodigoFuenteYPlantillas\GitHub\
│
├─ MorenoPerez\               WEB ESTÁTICA (Eleventy) — repositorio Git
│     git push a main
│        → GitHub Actions compila
│        → GitHub Pages publica
│        → https://morenoperez.es  (dominio y correo en Ionos)
│
├─ CloudflareMonitorShelly\   BACKEND SIN SERVIDOR — repositorio Git
│     Cloudflare Worker + base D1
│        ← Cron cada minuto ← Shelly EM (dispositivo físico en casa)
│
├─ bat-y-script\              UTILIDADES (NO es repositorio Git)
│     └─ DesplegarMorenoPerezEnGithub.bat
│
└─ <proyectos futuros>
```

**Regla de acoplamiento:** los proyectos se comunican únicamente por HTTPS
público. No comparten código, credenciales ni estructuras internas. Se pueden
desplegar, romper y documentar por separado.

---

## 3. Norma de ubicación de proyectos

| Tipo | Qué es | Dónde se crea | Ejemplo existente |
|---|---|---|---|
| **A — Web** | Páginas estáticas que se ven dentro de morenoperez.es | `MorenoPerez\src\proyectos\<nombre>\` | `src\proyectos\monitores-electricos\` |
| **B — No web** | Backend, procesos, base de datos o vida propia fuera del sitio | Repositorio propio en `GitHub\<NombreProyecto>\` | `CloudflareMonitorShelly\` |
| **Utilidad** | Scripts sueltos que no son un proyecto | Carpeta bajo `GitHub\` **sin** repositorio propio | `bat-y-script\` |

**Criterio de decisión:** si el resultado es una página que un visitante ve como
parte de morenoperez.es y no necesita servidor → Tipo A. Si necesita backend,
cron, base de datos o despliegue propio → Tipo B. Un proyecto de Tipo B puede
enlazarse desde la web registrándolo en `src/_data/proyectos.json`.

**Para crear un proyecto web nuevo**, seguir los runbooks de
`docs/arquitectura-morenoperez.md` (§8 añadir página; §9 proyecto con subruta).
Resumen mínimo: carpeta bajo `src/proyectos/`, fichero con front matter
(`layout: layouts/proyecto.njk`, `title`, `description`, `categoria`),
registrarlo en `src/_data/proyectos.json` y `src/_data/navegacion.json`,
probar con `npm start`, publicar con push a `main`.

---

## 4. Equipo de trabajo (PC)

Estado a 2026-09-06. Actualizar al cambiar versiones.

| Componente | Versión | Notas |
|---|---|---|
| Sistema operativo | Windows 11 | |
| Editor | Visual Studio Code (interfaz en español) | Con GitHub Copilot (plan gratuito) |
| Git | 2.55.0.windows.3 | |
| Node.js (local) | v24.18.0 LTS | **Difiere del CI (Node 20)**. Defecto 18 de `arquitectura-morenoperez.md` |
| npm | 11.16.0 | |
| Wrangler (Cloudflare) | 4.114.0, vía `npx` | Para proyectos Cloudflare |

**`.editorconfig`** normaliza el formato en todos los ficheros: indentación con
2 espacios, fin de línea LF, codificación UTF-8, sin espacios finales (salvo en
json/njk/html/md/css/js/xml/txt) y línea final obligatoria. VS Code lo respeta
si tiene la extensión EditorConfig (muchas instalaciones la traen de serie).

---

## 5. Cuentas y servicios externos

**Todas las cuentas son personales y administradas únicamente por
BorkosMoreno.** No hay cuentas compartidas ni colaboradores.

Las contraseñas, tokens y claves API **no se documentan en ningún fichero del
repositorio**. Se guardan en: **[COMPLETAR: gestor de contraseñas o ubicación]**.

| Servicio | Usuario | Para qué | Panel |
|---|---|---|---|
| GitHub | `BorkosMoreno` | Repositorios, GitHub Pages, GitHub Actions, Copilot | https://github.com |
| Cloudflare | `BorkosMoreno` | Workers, D1, Cron Triggers | https://dash.cloudflare.com |
| Ionos | `BorkosMoreno` | Registro del dominio `morenoperez.es`, DNS y **correo del dominio** | https://www.ionos.es |
| Shelly Cloud | `BorkosMoreno` | Nube del dispositivo Shelly EM | app Shelly / navegador |

---

## 6. Estructura local de disco

```
D:\__md\_Datos\CodigoFuenteYPlantillas\GitHub\
├─ MorenoPerez\              (repositorio web)
├─ CloudflareMonitorShelly\  (repositorio backend)
├─ bat-y-script\             (scripts, NO repositorio)
└─ <proyectos futuros>
```

📌 **Nota de unificación:** conviven las escrituras `CodigoFuenteYPlantillas` y
`CodigoFuenteyPlantillas` (incluso dentro del `.bat` de despliegue). Windows no
distingue mayúsculas y ambas funcionan, pero **nuevos documentos y scripts
deben usar una sola forma**. Pendiente de decidir cuál.

---

## 7. Repositorio MorenoPerez en un minuto

Repositorio de la web `morenoperez.es`. Detalle completo en
`docs/arquitectura-morenoperez.md`. Aquí solo el mapa:

```
MorenoPerez/
├─ .github/workflows/deploy.yml   Despliegue automático a GitHub Pages
├─ docs/                          Documentación del proyecto
├─ src/                           FUENTE. Lo único que se edita a mano
│  ├─ _data/        Datos globales JSON (variables de plantilla)
│  ├─ _includes/    Layouts (base, home, proyecto) y partials (header, footer)
│  ├─ assets/       css / js / favicons / imagenes
│  ├─ fotografias/  Álbumes (copiados tal cual al build)
│  ├─ descargas/
│  ├─ proyectos/    UNA CARPETA POR PROYECTO WEB
│  ├─ CNAME         Dominio de GitHub Pages (morenoperez.es)
│  └─ index.njk     Portada
├─ _site/                         GENERADO por Eleventy. No editar, no versionar
├─ eleventy.config.js             Configuración de Eleventy
├─ .editorconfig                  Formato común (UTF-8, 2 espacios, LF)
├─ package.json                   Scripts: npm start / npm run build
└─ README.doc                     Resumen rápido en Word
```

**No se versiona** (`.gitignore`): `node_modules/`, `_site/`, `.env`, `kk/`,
logs y **`Documentacion/`** (notas locales no públicas; ver Apéndice A).

**Licencia:** `package.json` declara `"license": "UNLICENSED"` y el fichero
`LICENSE` está vacío a la fecha de este documento. Voluntad del propietario:
código **sin licencia pública, todos los derechos reservados** (ver §14).

**Comandos:**

| Comando | Qué hace |
|---|---|
| `npm install` | Instalar dependencias (primera vez o al cambiar package.json) |
| `npm start` | Servidor local con recarga en http://localhost:8080 |
| `npm run build` | Compilar a `_site/` (lo hace también el CI) |

Pendiente: crear `README.md` (defecto 11 de `arquitectura-morenoperez.md`),
aunque solo sea con una línea que apunte a los dos documentos de `docs/`.

---

## 8. CloudflareMonitorShelly (existencia y datos generales)

Proyecto independiente con repositorio y despliegue propios. **Este documento
no entra en su arquitectura.** Datos generales:

- Recoge lecturas de un dispositivo Shelly EM y las almacena en una base
  Cloudflare D1 para su explotación posterior (gráficos, informes).
- Cloudflare Worker: `worker-monitor-shelly-aerotermia`, código en
  `src\worker.js` de su repositorio.
- Base D1: `bbdd-monitor-shelly-aerotermia`, definición en `sql\schema.sql`,
  vinculada al Worker.
- Se ejecuta automáticamente cada minuto (Cron Trigger) y acumula ya datos de
  varios días.
- Ejecución manual: `https://worker-monitor-shelly-aerotermia.borkosmoreno.workers.dev/trigger`
- La web lo consume vía HTTPS para pintar gráficos (contrato de API descrito en
  `arquitectura-morenoperez.md` §5.7).
- Documentación propia propia del proyecto: **pendiente de redactar**.

Método de despliegue del Worker: **[COMPLETAR: ¿dashboard de Cloudflare,
`npx wrangler deploy`, o ambos?]**

---

## 9. Dispositivo monitorizado (visión general)

- Shelly EM (gen1) con dos pinzas amperimétricas:
  - **Pinza 50 A** en la entrada 1 → mide el circuito de **aerotermia**
    (datos en `/emeter/0/em_data.csv`).
  - **Pinza 120 A** en la entrada 2 → mide el **consumo total de la vivienda**
    (datos en `/emeter/1/em_data.csv`).
- Ambas conectadas en el cuadro eléctrico. Serie de datos por minutos.
- El consumo instantáneo se consulta en el navegador accediendo a su IP local
  (ver Apéndice A).
- Vinculado a cuenta Shelly Cloud (el Worker usa la API de la nube).
- IP local, Device ID y credenciales: **solo en el Apéndice A** / carpeta
  `Documentacion/`, nunca en ficheros versionados.

---

## 10. Convenciones

### 10.1 Idioma
Castellano de España para todo: nombres de ficheros y carpetas, commits,
comentarios, documentación y contenido. Excepciones impuestas por herramientas:
`README.md`, `LICENSE`, `CNAME`, `_data`, `_includes`, `.github`.

### 10.2 Nombres de ficheros y carpetas
Minúsculas, palabras separadas por guion medio (`entorno-de-trabajo.md`).
Motivo técnico: Windows no distingue mayúsculas y Linux (GitHub Pages) sí; una
discrepancia funciona en local y da 404 en producción. Ya ocurrió.

### 10.3 Commits y ramas
- **Commits directos en `main`** (forma habitual de trabajo confirmada). No se
  usan pull requests.
- Mensajes en español, descriptivos. El `.bat` de despliegue añade
  automáticamente fecha y hora al mensaje.
- Para experimentos: rama corta (`git checkout -b prueba-lo-que-sea`) y
  fusionar o borrar. Nunca guardar versiones antiguas como copias de ficheros
  en el árbol: para eso está Git (lección de agosto de 2026: llegaron a
  convivir 14 variantes de una misma página).

### 10.4 Codificación
UTF-8 siempre (verificar en la barra de estado de VS Code; lo fija
`.editorconfig`). Ya hubo un carácter corrompido por guardar en otra
codificación (defecto 10 de `arquitectura-morenoperez.md`).

### 10.5 Borradores
Dentro de un proyecto web: carpeta `_borradores/` con guion bajo (Eleventy no
la compila). Mejor aún: rama de Git.

### 10.6 Documentación
- Versionada y pública → `docs/` del repositorio.
- Notas locales con datos sensibles → `Documentacion/` (no se publica).
- Cada repositorio con su propio `README` y documento de arquitectura cuando
  el proyecto lo merezca.

---

## 11. Flujo de trabajo y despliegue

### 11.1 Web (MorenoPerez)

| # | Paso |
|---|---|
| 1 | Abrir la carpeta del repo en VS Code |
| 2 | `npm start` y verificar en http://localhost:8080 |
| 3 | Editar. Comprobar consola del navegador (F12) sin errores nuevos |
| 4 | Revisar `git status`: solo cambios intencionados |
| 5 | Publicar con el `.bat` de despliegue (o git manual) |
| 6 | Verificar tic verde en https://github.com/BorkosMoreno/MorenoPerez/actions (1–2 min) |
| 7 | Comprobar la web pública; Ctrl+F5 si no cambia |

### 11.2 Script de despliegue

**Ruta:** `D:\__md\_Datos\CodigoFuenteYPlantillas\GitHub\bat-y-script\DesplegarMorenoPerezEnGithub.bat`
(está **fuera** del repositorio, en carpeta de utilidades).

**Uso:** doble clic (pide el comentario) o desde consola con parámetro:
`DesplegarMorenoPerezEnGithub.bat "Mensaje del commit"`

**Qué hace (5 pasos con pausa entre cada uno, para poder leer la salida):**

1. `git status` — ver el estado antes de tocar nada
2. `git add .` — añade **todo** lo no ignorado
3. `git status` — verificar lo que se va a confirmar
4. `git commit -m "Mensaje (fecha a las hora)"` — fecha/hora automáticas
5. `git push origin main` — publica y dispara GitHub Actions

**Precaución:** el paso 2 añade todo lo no ignorado. Por eso las pausas: leer
el `git status` del paso 3 antes de confirmar el commit.

### 11.3 Regla transversal
Ningún cambio se da por terminado hasta verificarse en producción, no solo en
local.

---

## 12. Dominio, DNS y publicación

| Concepto | Valor |
|---|---|
| Dominio | `morenoperez.es` (registrado en **Ionos**) |
| Alojamiento | GitHub Pages (modo GitHub Actions) |
| Dominio canónico | `morenoperez.es` (fichero `src/CNAME`) |
| `www.morenoperez.es` | También resuelve; GitHub Pages lo redirige al canónico (comportamiento estándar de Pages) |
| Certificado TLS | Let's Encrypt gestionado por GitHub. **Enforce HTTPS: activado** (verificado en Settings → Pages) |

**Registros DNS en Ionos (verificados con `Resolve-DnsName` el 2026-09-06):**

| Tipo | Nombre | Valor | Para qué |
|---|---|---|---|
| A | `morenoperez.es` | 185.199.108.153 · 185.199.109.153 · 185.199.110.153 · 185.199.111.153 | Las 4 IP de GitHub Pages |
| A | `www` | Las mismas 4 IP | Subdominio www |
| MX | `morenoperez.es` | mx00.ionos.es · mx01.ionos.es | **Correo del dominio (Ionos). NO TOCAR** |

TTL observado ≈ 1 hora. Si algún día se cambia de alojamiento, los registros A
son lo único que habría que modificar; los MX deben conservarse siempre.

---

## 13. Copias de seguridad

- **Confirmado:** copia de seguridad **diaria de todo el PC**, que incluye los
  repositorios locales.
- El código tiene además una segunda copia natural: el propio GitHub.
- **Hueco conocido:** el backup del PC **no cubre lo que solo existe en la
  nube**: la base de datos **D1** y la configuración de Cloudflare. El Worker
  acumula datos de monitorización que no están en ningún PC. Recomendación:
  exportar periódicamente la D1 (`npx wrangler d1 export`) y guardar el volcado
  en una carpeta cubierta por el backup del PC. **[PENDIENTE DE DECIDIR]**

---

## 14. Licencia y derechos

- **Voluntad del propietario (decisión tomada):** el código se mantiene **sin
  licencia pública, con todos los derechos reservados**. No se autoriza su
  reutilización.
- Estado actual coherente: `package.json` declara `"license": "UNLICENSED"`.
- El fichero `LICENSE` está vacío (0 bytes). Propuesta opcional para
  formalizarlo (no aplicada):

```
Copyright (c) 2026 BorkosMoreno. Todos los derechos reservados.
Este código no se ofrece bajo ninguna licencia de uso, distribución
o modificación. Queda prohibida su reutilización sin autorización
expresa y por escrito del titular.
```

---

## 15. Seguridad: qué no se publica

El repositorio `MorenoPerez` es público (confirmar en Settings → General si
hubiera dudas; tu documentación de arquitectura lo declara así). Reglas:

1. Nunca subir contraseñas, tokens, API keys ni claves de nube. Para claves en
   local: `.env` (ya ignorado por `.gitignore`).
2. No subir datos de la red doméstica (IPs locales, IDs de dispositivo). Van al
   Apéndice A / `Documentacion/`.
3. Cuidado con datos personales: el repo ya contiene datos de la familia
   (defecto 24 de `arquitectura-morenoperez.md`). Que sea decisión consciente.
4. Si se publica un secreto por error: **rotarlo inmediatamente**. Borrar el
   commit no basta; queda en el historial de Git.
5. El código sugerido por Copilot se revisa antes de aceptarse, como cualquier
   código de tercero.
6. El `README.doc` incluye, por decisión del propietario, datos del dispositivo
   (IP local, Device ID, URL de disparo manual del Worker). Riesgo valorado
   como bajo, pero conviene revisar esa lista si la visibilidad del repositorio
   cambia o se comparte el documento.

---

## 16. Mantenimiento de este documento

Actualizar cuando: cambie una versión de herramienta, cambie una cuenta o plan,
se añada un repositorio o utilidad, cambie el DNS, o se cierre cualquier punto
`[COMPLETAR]`.

**Puntos pendientes de completar:**
1. Dónde se guardan las credenciales (§5).
2. Método de despliegue del Worker (§8).
3. Exportación periódica de D1: sí/no y frecuencia (§13).
4. Unificar la escritura de la ruta raíz (§6).
5. Extensiones de VS Code relevantes, si se quiere listar (§4).

| Versión | Fecha | Cambios |
|---|---|---|
| 1.0 | 2026-09-06 | Versión inicial a partir del inventario de ficheros y de la arquitectura v1.0 |

---

## Apéndice A —

Copias de seguridad: diaria de todo el PC (incluye los repositorios).
```