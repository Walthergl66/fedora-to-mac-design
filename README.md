# Fedora to Mac Design

Scripts para aplicar en Fedora GNOME la configuración visual que hemos preparado: tema, controles de ventana a la izquierda, dock, tipografía y ajustes por aplicación. Se incluye una restauración basada en los valores guardados antes de la primera ejecución.

## App instaladora

Inicia el instalador gráfico:

```bash
./scripts/run-installer.sh
```

Para abrirlo también desde el menú de GNOME, ejecuta `./scripts/install-launcher.sh`. La app presenta imágenes de referencia, opciones seleccionables y un resumen de las acciones antes de aplicar. [Detalle de la interfaz](docs/installer.md).

También puedes usar los scripts directamente: `./scripts/apply-all.sh` y `./scripts/restore-all.sh`.

Los ajustes generales no usan sudo. Los parches de Docker Desktop, Discord y ChatGPT pueden pedir autenticación al reemplazar sus archivos instalados. Esos archivos `.asar` no se distribuyen en GitHub: el script toma los respaldos locales que ya existen en `~/.local/share/respaldo-botones-ventanas`. Puedes cambiar esa carpeta con `MAC_STYLE_LEGACY_ASSETS`.

La copia inicial se guarda localmente en `~/.local/state/fedora-to-mac-design/` y no se sube al repositorio. Para generar una copia inicial nueva, mueve o elimina esa carpeta antes de volver a ejecutar `apply-all.sh`.

## Qué incluye

- Ajustes de GNOME, GTK 3/4, disposición de controles, cuadrícula de aplicaciones, espacios de trabajo, fuente Inter incluida con su licencia, tema/iconos WhiteSur si están instalados, Dash to Dock y Just Perfection si están instalados.
- Recetas de usuario para Brave, Spotify, Android Studio y ONLYOFFICE.
- Parches de versión exacta para Docker Desktop, Discord y ChatGPT, con hash de protección y restauración.
- Strata queda sin cambios porque sus preferencias se devolvieron a su estado anterior.
- OpenCode y la prueba de Codex no tuvieron un estilo final aplicado; no se alteran.
- El instalador gráfico ofrece casillas separadas y vistas de referencia sin logos de Apple.

Las aplicaciones que dibujan controles propios pueden ignorar el tema del sistema. Consulta [apps.md](docs/apps.md).

## Requisitos

Fedora Workstation con GNOME, Bash, Python 3, `gsettings`, `dconf` y `sha256sum`. Para recetas opcionales: Flatpak, `rpm`, `rg`, `pkexec` y la app correspondiente. WhiteSur, Inter y las extensiones de GNOME se instalan por separado.

Los parches binarios están ligados a versiones concretas y se omiten si la versión o el hash no coincide. Las actualizaciones pueden hacer que dejen de aplicarse; no fuerces la instalación de un parche viejo. [Detalle de temas y fuentes](docs/themes.md).

## Licencia

Scripts y documentación bajo MIT. Los programas, temas, fuentes e iconos de terceros conservan sus licencias.
