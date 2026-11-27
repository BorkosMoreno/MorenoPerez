# ==============================================================================
# Este script ha sido creado para vosotros.
# Su función es leer vuestro archivo de datos CSV de enlaces, clasificarlo
# por secciones y subsecciones, y generar un archivo HTML dinámico y moderno.
# ==============================================================================

# Definición de rutas absolutas basadas en vuestro entorno
$CsvPath  = "D:\__md\_Datos\CodigoFuenteYPlantillas\GitHub\MorenoPerez\src\documentos\prueba-direccionesutiles.csv"
$HtmlPath = "D:\__md\_Datos\CodigoFuenteYPlantillas\GitHub\MorenoPerez\src\documentos\prueba-direccionesutiles.html"

# Comprobación de existencia del archivo origen
if (-not (Test-Path $CsvPath)) {
    Write-Error "No se ha encontrado el archivo CSV en la ruta especificada: $CsvPath"
    Exit
}

# Importación del CSV forzando cabeceras personalizadas para evitar problemas con BOMs (?Sección)
# Saltamos la primera línea original para aplicar nuestras cabeceras limpias
$Data = Import-Csv -Path $CsvPath -Delimiter ';' -Header 'Seccion', 'Subseccion', 'Nombre', 'Direccion', 'Comentario' | Select-Object -Skip 1

# Estructura del HTML base (Diseño limpio, responsive y preparado para uso offline)
$HtmlHeader = @"
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Directorio de Direcciones Útiles</title>
    <style>
        :root {
            --bg-main: #f8fafc;
            --bg-card: #ffffff;
            --border-color: #e2e8f0;
            --text-primary: #0f172a;
            --text-muted: #64748b;
            --accent: #2563eb;
            --accent-hover: #1d4ed8;
            --bg-local: #fef3c7;
            --text-local: #92400e;
        }
        body {
            font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            background-color: var(--bg-main);
            color: var(--text-primary);
            margin: 0;
            padding: 24px;
        }
        .container {
            max-width: 1200px;
            margin: 0 auto;
        }
        header {
            text-align: center;
            margin-bottom: 32px;
        }
        h1 {
            font-size: 2.25rem;
            color: #1e293b;
            margin-bottom: 16px;
        }
        .search-container {
            position: relative;
            max-width: 600px;
            margin: 0 auto;
        }
        .search-input {
            width: 100%;
            padding: 14px 20px;
            font-size: 1rem;
            border: 2px solid var(--border-color);
            border-radius: 9999px;
            box-sizing: border-box;
            outline: none;
            transition: border-color 0.2s, box-shadow 0.2s;
        }
        .search-input:focus {
            border-color: var(--accent);
            box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.15);
        }
        .section {
            background: var(--bg-card);
            border: 1px solid var(--border-color);
            border-radius: 12px;
            margin-bottom: 24px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.02);
            overflow: hidden;
        }
        .section-title {
            background: #f1f5f9;
            padding: 16px 20px;
            font-size: 1.25rem;
            font-weight: 700;
            color: #334155;
            border-bottom: 1px solid var(--border-color);
            margin: 0;
        }
        .subsection {
            padding: 20px;
            border-bottom: 1px solid #f1f5f9;
        }
        .subsection:last-child {
            border-bottom: none;
        }
        .subsection-title {
            font-size: 0.9rem;
            font-weight: 700;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.05em;
            margin-top: 0;
            margin-bottom: 16px;
        }
        .grid-links {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 16px;
        }
        .card {
            background: #f8fafc;
            border: 1px solid var(--border-color);
            border-radius: 8px;
            padding: 16px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            transition: transform 0.15s, border-color 0.15s;
        }
        .card:hover {
            transform: translateY(-2px);
            border-color: #cbd5e1;
        }
        .card-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 8px;
            margin-bottom: 6px;
        }
        .card-title {
            font-weight: 600;
            font-size: 1rem;
            color: #1e293b;
            text-decoration: none;
        }
        .card-title:hover {
            color: var(--accent);
            text-decoration: underline;
        }
        .card-url {
            font-size: 0.8rem;
            color: var(--text-muted);
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            margin-bottom: 12px;
        }
        .card-comment {
            font-size: 0.8rem;
            color: #475569;
            background: #f1f5f9;
            padding: 8px 12px;
            border-radius: 6px;
            margin-top: auto;
            border-left: 3px solid #cbd5e1;
        }
        .badge {
            font-size: 0.7rem;
            padding: 2px 6px;
            border-radius: 4px;
            font-weight: bold;
        }
        .badge-web {
            background: #dbeafe;
            color: #1e40af;
        }
        .badge-local {
            background: var(--bg-local);
            color: var(--text-local);
        }
        .btn-copy {
            background: #ffffff;
            border: 1px solid var(--border-color);
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 0.75rem;
            cursor: pointer;
            transition: background 0.1s;
        }
        .btn-copy:hover {
            background: #f1f5f9;
        }
        .hidden {
            display: none !important;
        }
    </style>
</head>
<body>
    <div class="container">
        <header>
            <h1>Directorio de Enlaces</h1>
            <div class="search-container">
                <input type="text" id="search" class="search-input" placeholder="Buscar por palabra clave..." onkeyup="filtrarContenido()">
            </div>
        </header>
        <main>
"@

$HtmlBody = ""

# Agrupación y ordenación de datos por Sección, y luego por Subsección
$SeccionesAgrupadas = $Data | Group-Object Seccion | Sort-Object Name

foreach ($SecGroup in $SeccionesAgrupadas) {
    if ([string]::IsNullOrWhiteSpace($SecGroup.Name)) { continue }
    
    $HtmlBody += "            <div class='section'>`n"
    $HtmlBody += "                <h2 class='section-title'>$($SecGroup.Name)</h2>`n"
    
    $SubseccionesAgrupadas = $SecGroup.Group | Group-Object Subseccion | Sort-Object Name
    foreach ($SubGroup in $SubseccionesAgrupadas) {
        if ([string]::IsNullOrWhiteSpace($SubGroup.Name)) { continue }
        
        $HtmlBody += "                <div class='subsection'>`n"
        $HtmlBody += "                    <h3 class='subsection-title'>$($SubGroup.Name)</h3>`n"
        $HtmlBody += "                    <div class='grid-links'>`n"
        
        foreach ($Fila in $SubGroup.Group) {
            $OriginalUrl = $Fila.Direccion.Trim()
            if ([string]::IsNullOrWhiteSpace($OriginalUrl)) { continue }

            # Determinar si es enlace web o local/red
            $EsLocal = $OriginalUrl -match '^[a-zA-Z]:\\' -or $OriginalUrl.StartsWith("file:") -or $OriginalUrl.StartsWith("\\")
            
            # Formatear la URL final para el navegador
            $FormattedUrl = $OriginalUrl
            if ($OriginalUrl -match '^[a-zA-Z]:\\') {
                $FormattedUrl = "file:///" + $OriginalUrl.Replace('\', '/')
            }

            # Resolver nombres vacíos o "Sin nombre"
            $NombreMostrar = $Fila.Nombre.Trim()
            if ([string]::IsNullOrWhiteSpace($NombreMostrar) -or $NombreMostrar -eq "Sin nombre") {
                if ($OriginalUrl -match '^(https?://[^/]+)') {
                    $NombreMostrar = $Matches[1].Replace("https://", "").Replace("http://", "").Replace("www.", "")
                } else {
                    $NombreMostrar = Split-Path $OriginalUrl -Leaf
                }
            }

            # Sanitización simple de comillas para evitar rupturas de HTML
            $NombreMostrar = [System.Web.HttpUtility]::HtmlEncode($NombreMostrar)
            $Comentario = [System.Web.HttpUtility]::HtmlEncode($Fila.Comentario.Trim())

            # Renderizado de la tarjeta individual
            $HtmlBody += "                        <div class='card'>`n"
            $HtmlBody += "                            <div class='card-header'>`n"
            
            if ($EsLocal) {
                $HtmlBody += "                                <span class='card-title'>$NombreMostrar</span>`n"
                $HtmlBody += "                                <span class='badge badge-local'>Local</span>`n"
            } else {
                $HtmlBody += "                                <a href='$FormattedUrl' target='_blank' class='card-title'>$NombreMostrar</a>`n"
                $HtmlBody += "                                <span class='badge badge-web'>Web</span>`n"
            }
            
            $HtmlBody += "                            </div>`n"
            $HtmlBody += "                            <div class='card-url'>$OriginalUrl</div>`n"
            
            if (-not [string]::IsNullOrWhiteSpace($Comentario)) {
                # Controlamos si hay comillas internas
                $ComentarioLimpio = $Comentario.Trim('"')
                $HtmlBody += "                            <div class='card-comment'>$ComentarioLimpio</div>`n"
            }
            
            if ($EsLocal) {
                # Se escapa el texto para pasarlo seguro al portapapeles por JS
                $EscapedLocalPath = $OriginalUrl.Replace("\", "\\").Replace("'", "\'")
                $HtmlBody += "                            <div style='margin-top: 10px; text-align: right;'>`n"
                $HtmlBody += "                                <button class='btn-copy' onclick='copiarRuta(\"$EscapedLocalPath\", this)'>Copiar Ruta</button>`n"
                $HtmlBody += "                            </div>`n"
            }
            
            $HtmlBody += "                        </div>`n"
        }
        
        $HtmlBody += "                    </div>`n"
        $HtmlBody += "                </div>`n"
    }
    $HtmlBody += "            </div>`n"
}

# Código de control de filtrado JavaScript (Ejecución puramente local)
$HtmlFooter = @"
        </main>
    </div>

    <script>
        function filtrarContenido() {
            const query = document.getElementById('search').value.toLowerCase().trim();
            const sections = document.querySelectorAll('.section');

            sections.forEach(section => {
                let sectionVisible = false;
                const subsections = section.querySelectorAll('.subsection');

                subsections.forEach(sub => {
                    let subVisible = false;
                    const cards = sub.querySelectorAll('.card');

                    cards.forEach(card => {
                        const title = card.querySelector('.card-title').textContent.toLowerCase();
                        const url = card.querySelector('.card-url').textContent.toLowerCase();
                        const commentEl = card.querySelector('.card-comment');
                        const comment = commentEl ? commentEl.textContent.toLowerCase() : '';

                        if (title.includes(query) || url.includes(query) || comment.includes(query)) {
                            card.classList.remove('hidden');
                            subVisible = true;
                        } else {
                            card.classList.add('hidden');
                        }
                    });

                    if (subVisible) {
                        sub.classList.remove('hidden');
                        sectionVisible = true;
                    } else {
                        sub.classList.add('hidden');
                    }
                });

                if (sectionVisible) {
                    section.classList.remove('hidden');
                } else {
                    section.classList.add('hidden');
                }
            });
        }

        function copiarRuta(ruta, boton) {
            navigator.clipboard.writeText(ruta).then(() => {
                const originalText = boton.textContent;
                boton.textContent = '¡Copiado!';
                boton.style.background = '#dcfce7';
                boton.style.color = '#166534';
                setTimeout(() => {
                    boton.textContent = originalText;
                    boton.style.background = '#ffffff';
                    boton.style.color = 'inherit';
                }, 1500);
            });
        }
    </script>
</body>
</html>
"@

# Ensamblado del archivo HTML final con codificación UTF-8
$HtmlHeader + $HtmlBody + $HtmlFooter | Out-File -FilePath $HtmlPath -Encoding utf8
Write-Host "Proceso finalizado. Archivo generado en: $HtmlPath" -ForegroundColor Green