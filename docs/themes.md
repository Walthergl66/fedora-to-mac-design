# Temas descargados

El instalador usa los repositorios oficiales de WhiteSur:

- [WhiteSur GTK theme](https://github.com/vinceliuice/WhiteSur-gtk-theme): variante oscura para GTK y libadwaita.
- [WhiteSur icon theme](https://github.com/vinceliuice/WhiteSur-icon-theme): iconos predeterminados, sin la variante alternativa.
- [WhiteSur cursors](https://github.com/vinceliuice/WhiteSur-cursors): puntero de mouse.

El upstream documenta la instalación del tema GTK con `install.sh`, la selección de variante oscura con `--color dark`, libadwaita con `--libadwaita`, y una instalación local de cursores. El tema de iconos acepta directorio destino y variantes de color. La app guarda las fuentes clonadas en `~/.cache/fedora-to-mac-design/upstream`, instala solo en la cuenta del usuario y activa lo que se seleccionó.

Al marcar `--refresh` en la receta CLI, los repositorios descargados se actualizan con avance rápido. La app no habilita esa opción de forma automática. La instalación de tema no cambia GDM ni instala fondos de pantalla.

Restaurar devuelve las preferencias y archivos que existían antes de la primera instalación. Conserva los repositorios clonados en caché para no volver a descargarlos.
