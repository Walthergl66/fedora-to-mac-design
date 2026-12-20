# Instalador gráfico

Inicia la aplicación con `./scripts/run-installer.sh`. Para verla en el menú de GNOME, ejecuta `./scripts/install-launcher.sh` una vez.

La ventana muestra imágenes de referencia y casillas para seleccionar controles, fuente, escritorios, dock, tema GTK, iconos, cursor y ajustes de apps. También permite pedir que actualice desde GitHub las fuentes de temas que ya descargó. Los parches de Docker, Discord y ChatGPT se activan como una opción separada. «Aplicar selección» enseña un resumen y pide confirmación antes de ejecutar las recetas. «Restaurar configuración guardada» devuelve los valores iniciales y archivos de tema respaldados.

La app no cambia nada al abrirse. Descarga temas oficiales en `~/.cache/fedora-to-mac-design/upstream` y los instala en directorios del usuario. No cambia la pantalla de inicio de sesión de GDM. Los parches de apps pueden abrir una solicitud del sistema para autorizar la escritura del paquete instalado.

Las imágenes SVG son ilustraciones de referencia, no capturas exactas del equipo. No usan logos de Apple.

## Dependencias

Fedora GNOME con GTK 4, libadwaita y PyGObject. Si faltan, instala los paquetes de Fedora `python3-gobject`, `gtk4` y `libadwaita`. Git se necesita para descargar los temas. No se instalan paquetes del sistema desde la app.
