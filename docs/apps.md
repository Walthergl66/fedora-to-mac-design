# Recetas por aplicación

| Aplicación o capa | Script | Acción |
| --- | --- | --- |
| GNOME y GTK 3/4 | `scripts/apply.sh` | Tema, controles a la izquierda, fuentes opcionales, CSS, dock y extensiones. |
| Brave | `scripts/apply-apps.sh` | Usa el tema del sistema y la barra GTK mediante preferencias del perfil. |
| Spotify Flatpak | `scripts/apply-apps.sh` | Solicita XWayland/GTK para las decoraciones de ventana. |
| Android Studio Flatpak | `scripts/apply-apps.sh` | Conserva controles del toolkit Wayland de JetBrains a la izquierda. |
| ONLYOFFICE Flatpak | `scripts/apply-apps.sh` | Selecciona la decoración del sistema. |
| Docker Desktop | `scripts/versioned-app-patches.sh` | Usa el parche local de 4.103.0 si el paquete y archivo coinciden. |
| Discord Flatpak | `scripts/versioned-app-patches.sh` | Usa el parche local solo para el commit de Flathub registrado. |
| ChatGPT | `scripts/versioned-app-patches.sh` | Usa el parche local solo para la versión y hash registrados. |
| Strata | Sin cambios | Se restauró su configuración previa y así permanece. |
| OpenCode y Codex | Sin cambios | Solo hubo pruebas; no quedó un estilo definitivo aplicado. |

Los tres parches ASAR toman `.asar` locales y los archivos originales de la carpeta de respaldo existente. El repositorio no contiene esos paquetes. Al actualizar una aplicación, el script omite el parche si no coincide su huella. Los parches de Discord y ChatGPT se probaron con límites de versión; usa restauración si una app no inicia.

La restauración de preferencias de usuario se ejecuta con `restore-all.sh`. Los parches ASAR se restauran solo si el archivo instalado aún coincide con la huella del parche aplicado.
