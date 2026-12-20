# Compatibilidad por tipo de aplicación

GNOME puede aplicar decoraciones GTK a muchas aplicaciones, pero no puede forzar una apariencia uniforme en todos los programas.

| Tipo | Resultado habitual |
| --- | --- |
| GTK y libadwaita | Siguen el tema GTK y la posición de controles del escritorio. |
| Electron/Chromium | Depende de cada app y de si usa marco del sistema o barra propia. |
| Qt | Depende del tema Qt instalado y de si la ventana usa decoraciones del gestor. |
| Java/JetBrains | Puede dibujar sus propios controles; el ajuste varía según toolkit y versión. |
| Aplicaciones con barra propia | Sus controles y ubicación se configuran dentro de la aplicación, si ofrece esa opción. |

Para una app que no cambie, revisa primero sus ajustes de apariencia. Evita reemplazar archivos internos del paquete: las actualizaciones pueden revertirlos y una modificación incompatible puede impedir el inicio. Si se añade una receta específica, debe ser opcional, reversible y ligada a una versión comprobada.
