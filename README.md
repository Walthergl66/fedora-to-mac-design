# Fedora to Mac Design

Personalización visual de Fedora GNOME inspirada en macOS: controles de ventana a la izquierda, tipografía limpia y un dock discreto. El proyecto conserva GNOME y no instala logos ni recursos gráficos de Apple.

## Alcance

Probado en Fedora Workstation 45 con GNOME. Los cambios principales usan ajustes de GNOME y CSS de usuario para GTK. Algunas aplicaciones dibujan su propia barra y pueden ignorar estos ajustes; se documenta en [apps.md](docs/apps.md).

## Uso

1. Instala y selecciona el tema GTK e iconos que prefieras. WhiteSur es opcional; este repositorio no distribuye temas ni fuentes de terceros.
2. Clona este repositorio y ejecuta:

```bash
./scripts/apply.sh
```

3. Cierra y vuelve a abrir las aplicaciones para que lean los cambios. Puede ser necesario cerrar sesión para recargar extensiones de GNOME.
4. Para volver a los ajustes guardados antes de la primera ejecución:

```bash
./scripts/restore.sh
```

Los scripts no usan sudo. La primera ejecución conserva una copia en `~/.local/state/fedora-to-mac-design/`; las siguientes no la reemplazan. Si quieres tomar otra copia inicial, mueve esa carpeta antes de ejecutar `apply.sh`.

## Qué cambia

- Controles de ventana a la izquierda: cerrar, minimizar y maximizar.
- Fuentes de interfaz a Inter si ya está instalada; de lo contrario, conserva las fuentes actuales.
- Tema e iconos WhiteSur solo si están instalados.
- Dock inferior compacto y oculto automáticamente si está instalada la extensión Dash to Dock. Si no está instalada, no se cambia el dock.
- Cuadrícula de aplicaciones alfabética y espacios de trabajo dinámicos.
- CSS opcional para que los controles inactivos sigan viéndose como círculos.

No se modifican archivos de sistema ni paquetes de aplicaciones. Los cambios de GTK pueden no afectar apps Electron, Qt, Java/JetBrains o programas con controles propios.

## Requisitos

- Fedora Workstation con GNOME.
- `bash`, `gsettings`, `dconf` y Python 3.
- Opcionales: temas WhiteSur, fuente Inter y extensión Dash to Dock.

## Licencias

Los scripts y documentación de este repositorio usan MIT. Los temas, iconos y fuentes de terceros conservan sus propias licencias y se instalan por separado.
