#!/usr/bin/env python3
"""Native GTK installer UI for Fedora to Mac Design."""
import os
from pathlib import Path
import subprocess
import threading

import gi
gi.require_version('Gtk', '4.0')
gi.require_version('Adw', '1')
from gi.repository import Adw, GLib, Gtk

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / 'scripts'
ASSETS = ROOT / 'assets'
LEGACY_ASSETS = Path(os.environ.get('MAC_STYLE_LEGACY_ASSETS', Path.home() / '.local/share/respaldo-botones-ventanas'))


COMPONENTS = [
    ('controls', 'Controles de ventana', 'Botones cerrar, minimizar y ampliar a la izquierda; círculos de color en ventanas GTK.', 'reference-pointer.svg', True),
    ('font', 'Tipografía Inter', 'Instala la fuente incluida con licencia y la aplica al sistema.', 'reference-typography.svg', True),
    ('layout', 'Cuadrícula y escritorios', 'Orden alfabético de aplicaciones y escritorios dinámicos de GNOME.', None, True),
    ('dock', 'Dock y panel', 'Dock inferior oculto automáticamente y panel compacto si las extensiones están instaladas.', 'reference-dock.svg', True),
    ('gtk', 'Tema de ventanas WhiteSur', 'Descarga e instala la variante oscura para GTK y libadwaita.', 'reference-desktop.svg', True),
    ('icons', 'Iconos WhiteSur', 'Descarga e instala el paquete de iconos, sin aplicar variantes alternativas.', 'reference-dock.svg', True),
    ('cursor', 'Puntero WhiteSur', 'Descarga e instala el tema de cursor y lo activa en GNOME.', 'reference-pointer.svg', True),
    ('apps', 'Ajustes de aplicaciones', 'Brave, Spotify, Android Studio y ONLYOFFICE; respalda los valores anteriores.', None, True),
]


class InstallerWindow(Adw.ApplicationWindow):
    def __init__(self, app):
        super().__init__(application=app, title='Fedora to Mac Design')
        self.set_default_size(1040, 900)
        self.set_size_request(740, 650)
        self.checks = {}
        self.busy = False

        toolbar = Adw.ToolbarView()
        header = Adw.HeaderBar()
        title = Gtk.Label(label='Fedora to Mac Design')
        title.add_css_class('title')
        header.set_title_widget(title)
        toolbar.add_top_bar(header)

        scroll = Gtk.ScrolledWindow(vexpand=True, hexpand=True)
        scroll.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)
        clamp = Adw.Clamp(maximum_size=860, tightening_threshold=700)
        body = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=22)
        body.set_margin_top(24); body.set_margin_bottom(28)
        body.set_margin_start(22); body.set_margin_end(22)
        clamp.set_child(body)
        scroll.set_child(clamp)
        toolbar.set_content(scroll)

        heading = Gtk.Label(label='Personaliza tu escritorio')
        heading.add_css_class('installer-heading')
        heading.set_xalign(0)
        body.append(heading)
        intro = Gtk.Label(label='Selecciona lo que quieres instalar y activar. Verás el resumen antes de hacer cambios.')
        intro.set_xalign(0); intro.set_wrap(True); intro.add_css_class('dim-label')
        body.append(intro)

        preview = Gtk.Picture.new_for_filename(str(ASSETS / 'reference-desktop.svg'))
        preview.set_content_fit(Gtk.ContentFit.COVER)
        preview.set_can_shrink(True)
        preview.set_size_request(700, 360)
        preview.add_css_class('hero-preview')
        body.append(preview)
        note = Gtk.Label(label='Vista de referencia: controles de color, tipografía limpia, ventana oscura y dock inferior. No contiene logos de Apple.')
        note.set_xalign(0); note.set_wrap(True); note.add_css_class('dim-label')
        body.append(note)

        self.add_section(body, 'Escritorio')
        for key, name, desc, image, default in COMPONENTS[:4]:
            self.add_component(body, key, name, desc, image, default)
        self.add_section(body, 'Temas descargables')
        for key, name, desc, image, default in COMPONENTS[4:7]:
            self.add_component(body, key, name, desc, image, default)
        self.add_component(body, 'refresh', 'Actualizar fuentes descargadas', 'Usa los últimos cambios de los repositorios oficiales antes de instalar. Solo afecta los temas que estén marcados.', None, False)
        self.add_section(body, 'Aplicaciones')
        key='apps'; name='Ajustes de aplicaciones'; desc='Brave, Spotify, Android Studio y ONLYOFFICE; respalda los valores anteriores.'
        self.add_component(body, key, name, desc, None, True)
        self.patch_available = self.legacy_patches_available()
        patch_text = ('Parches guardados para Docker Desktop, Discord y ChatGPT. Se verifican versión y hash antes de aplicar; puede aparecer una solicitud de administrador.'
                      if self.patch_available else 'No se encontraron los parches locales para Docker, Discord y ChatGPT. Esta opción no estará disponible en este equipo.')
        self.add_component(body, 'patches', 'Apps con parche de versión', patch_text, None, self.patch_available, enabled=self.patch_available)

        self.status = Gtk.Label(label='Listo. No se cambia nada hasta pulsar «Aplicar selección».')
        self.status.set_xalign(0); self.status.set_wrap(True); self.status.add_css_class('status-line')
        body.append(self.status)

        self.log_expander = Gtk.Expander(label='Registro de instalación')
        self.log = Gtk.TextView(editable=False, cursor_visible=False, monospace=True, wrap_mode=Gtk.WrapMode.WORD_CHAR)
        self.log.set_size_request(-1, 130)
        log_scroll = Gtk.ScrolledWindow(min_content_height=130, max_content_height=220)
        log_scroll.set_child(self.log)
        self.log_expander.set_child(log_scroll)
        body.append(self.log_expander)

        actions = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=12, halign=Gtk.Align.END)
        self.restore_button = Gtk.Button(label='Restaurar configuración guardada')
        self.restore_button.add_css_class('destructive-action')
        self.restore_button.connect('clicked', self.on_restore)
        actions.append(self.restore_button)
        self.apply_button = Gtk.Button(label='Aplicar selección')
        self.apply_button.add_css_class('suggested-action')
        self.apply_button.connect('clicked', self.on_apply)
        actions.append(self.apply_button)
        body.append(actions)
        self.set_content(toolbar)

        css = Gtk.CssProvider()
        css.load_from_path(str(Path(__file__).with_name('installer.css')))
        Gtk.StyleContext.add_provider_for_display(self.get_display(), css, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)

    @staticmethod
    def add_section(parent, text):
        label = Gtk.Label(label=text)
        label.set_xalign(0); label.add_css_class('section-heading')
        parent.append(label)

    def add_component(self, parent, key, title, description, image, active, enabled=True):
        card = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=14)
        card.add_css_class('component-card')
        check = Gtk.CheckButton()
        check.set_active(active)
        check.set_sensitive(enabled)
        check.set_valign(Gtk.Align.CENTER)
        content = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=5, hexpand=True)
        heading = Gtk.Label(label=title)
        heading.set_xalign(0); heading.add_css_class('component-title')
        detail = Gtk.Label(label=description)
        detail.set_xalign(0); detail.set_wrap(True); detail.add_css_class('dim-label')
        content.append(heading); content.append(detail)
        check.set_child(content)
        card.append(check)
        if image:
            picture = Gtk.Picture.new_for_filename(str(ASSETS / image))
            picture.set_content_fit(Gtk.ContentFit.CONTAIN)
            picture.set_can_shrink(True)
            picture.set_size_request(150, 82)
            picture.add_css_class('reference-thumb')
            card.append(picture)
        parent.append(card)
        self.checks[key] = check

    def legacy_patches_available(self):
        expected = [
            LEGACY_ASSETS / 'docker-4.103.0/app-modificado.asar',
            LEGACY_ASSETS / 'docker-4.103.0/app-original.asar',
            LEGACY_ASSETS / 'discord-original/core-test-packed.asar',
            LEGACY_ASSETS / 'discord-original/core-original.asar',
            LEGACY_ASSETS / 'chatgpt-original/app-modificado.asar',
            LEGACY_ASSETS / 'chatgpt-original/app-original.asar',
        ]
        return all(p.is_file() for p in expected)

    def selection_summary(self):
        labels = {
            'controls':'Controles y CSS GTK', 'font':'Fuente Inter', 'layout':'Cuadrícula y escritorios',
            'dock':'Dock y panel', 'gtk':'Descargar/activar tema WhiteSur GTK',
            'icons':'Descargar/activar iconos WhiteSur', 'cursor':'Descargar/activar cursor WhiteSur',
            'refresh':'Actualizar fuentes oficiales de temas',
            'apps':'Ajustes de Brave, Spotify, Android Studio y ONLYOFFICE',
            'patches':'Parches versionados de Docker, Discord y ChatGPT'
        }
        return [labels[key] for key, check in self.checks.items() if check.get_active()]

    def commands_for_selection(self):
        selected = {key for key, check in self.checks.items() if check.get_active()}
        commands = []
        assets = [key for key in ('gtk','icons','cursor') if key in selected]
        if assets:
            theme_command = [str(SCRIPTS / 'install-whitesur.sh'), *[f'--{key}' for key in assets]]
            if 'refresh' in selected:
                theme_command.append('--refresh')
            commands.append(theme_command)
        system = [f'--{key}' for key in ('controls','font','layout','dock') if key in selected]
        if system:
            commands.append([str(SCRIPTS / 'apply.sh'), *system])
        if 'apps' in selected:
            commands.append([str(SCRIPTS / 'apply-apps.sh')])
        if 'patches' in selected:
            commands.append([str(SCRIPTS / 'versioned-app-patches.sh'), 'apply'])
        return commands

    def show_confirm(self, title, message, response_callback):
        dialog = Adw.MessageDialog.new(self, title, message)
        dialog.add_response('cancel', 'Volver')
        dialog.add_response('confirm', 'Continuar')
        dialog.set_default_response('confirm')
        dialog.set_close_response('cancel')
        dialog.connect('response', lambda d, response: response_callback() if response == 'confirm' else None)
        dialog.present()

    def on_apply(self, _button):
        commands = self.commands_for_selection()
        if not commands:
            self.status.set_text('Selecciona al menos un componente para continuar.')
            return
        summary = '\n'.join(f'• {item}' for item in self.selection_summary())
        self.show_confirm('Aplicar la selección', summary, lambda: self.start_commands(commands, 'Aplicando los componentes seleccionados…'))

    def on_restore(self, _button):
        self.show_confirm('Restaurar la configuración guardada',
                          'Volverán los ajustes capturados en la primera instalación. También se restaurarán los archivos de tema respaldados; los repositorios descargados en caché se conservan.',
                          lambda: self.start_commands([[str(SCRIPTS / 'restore-all.sh')]], 'Restaurando la configuración…'))

    def append_log(self, text):
        buffer = self.log.get_buffer()
        buffer.insert(buffer.get_end_iter(), text)
        mark = buffer.create_mark(None, buffer.get_end_iter(), False)
        self.log.scroll_mark_onscreen(mark)

    def start_commands(self, commands, message):
        if self.busy:
            return
        self.busy = True
        self.apply_button.set_sensitive(False); self.restore_button.set_sensitive(False)
        self.status.set_text(message); self.log_expander.set_expanded(True)
        self.append_log('\n$ ' + ' && '.join(' '.join(cmd) for cmd in commands) + '\n')

        def worker():
            result = 0
            for command in commands:
                try:
                    process = subprocess.Popen(command, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, bufsize=1)
                    assert process.stdout is not None
                    for line in process.stdout:
                        GLib.idle_add(self.append_log, line)
                    code = process.wait()
                    if code:
                        result = code
                        break
                except Exception as error:
                    GLib.idle_add(self.append_log, f'Error: {error}\n')
                    result = 1
                    break
            GLib.idle_add(self.finish_commands, result)
        threading.Thread(target=worker, daemon=True).start()

    def finish_commands(self, result):
        self.busy = False
        self.apply_button.set_sensitive(True); self.restore_button.set_sensitive(True)
        if result == 0:
            self.status.set_text('Proceso terminado. Cierra y vuelve a abrir las apps; puede requerirse cerrar sesión para recargar GNOME.')
        else:
            self.status.set_text(f'El proceso terminó con código {result}. Revisa el registro; los pasos anteriores pueden haberse aplicado.')


class InstallerApp(Adw.Application):
    def __init__(self):
        super().__init__(application_id='com.fedoratomacdesign.Installer', flags=0)

    def do_activate(self):
        if not getattr(self, 'window', None):
            self.window = InstallerWindow(self)
        self.window.present()


def main():
    Adw.init()
    app = InstallerApp()
    return app.run(None)


if __name__ == '__main__':
    raise SystemExit(main())
