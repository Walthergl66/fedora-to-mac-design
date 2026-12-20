#!/usr/bin/env python3
"""User-level app settings for Fedora to Mac Design.

The private snapshot is kept under XDG_STATE_HOME, never in this repository.
"""
import json
import os
import pathlib
import shutil
import subprocess
import sys
import tempfile

HOME = pathlib.Path.home()
CONFIG = pathlib.Path(os.environ.get("XDG_CONFIG_HOME", HOME / ".config"))
STATE = pathlib.Path(os.environ.get("XDG_STATE_HOME", HOME / ".local/state")) / "fedora-to-mac-design/apps"
FLATPAK_OVERRIDES = pathlib.Path(os.environ.get("XDG_DATA_HOME", HOME / ".local/share")) / "flatpak/overrides"
SNAPSHOT = STATE / "initial-state.json"


def exists(path):
    return pathlib.Path(path).exists()


def read(path):
    path = pathlib.Path(path)
    return path.read_text(encoding="utf-8") if path.is_file() else None


def write(path, value):
    path = pathlib.Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    if value is None:
        path.unlink(missing_ok=True)
        return
    path.write_text(value, encoding="utf-8")


def atomic_json(path, data):
    path = pathlib.Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(prefix=".fedora-mac-", dir=path.parent)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            json.dump(data, f, ensure_ascii=False, separators=(",", ":"))
        os.chmod(tmp, 0o600)
        os.replace(tmp, path)
    except BaseException:
        pathlib.Path(tmp).unlink(missing_ok=True)
        raise


def snapshot():
    if SNAPSHOT.exists():
        return
    STATE.mkdir(parents=True, exist_ok=True)
    data = {
        "spotify_flags": read(HOME / ".var/app/com.spotify.Client/config/spotify-flags.conf"),
        "android_vmoptions": read(HOME / ".var/app/com.google.AndroidStudio/config/android-studio-native-titlebar.vmoptions"),
        "onlyoffice_config": read(HOME / ".var/app/org.onlyoffice.desktopeditors/config/onlyoffice/DesktopEditors.conf"),
        "strata_settings": read(CONFIG / "strata/settings.toml"),
        "flatpak_global_override": read(FLATPAK_OVERRIDES / "global"),
        "flatpak_spotify_override": read(FLATPAK_OVERRIDES / "com.spotify.Client"),
        "flatpak_android_override": read(FLATPAK_OVERRIDES / "com.google.AndroidStudio"),
        "brave_system_theme": None,
        "brave_custom_frame": None,
    }
    pref = CONFIG / "BraveSoftware/Brave-Browser/Default/Preferences"
    if pref.exists():
        try:
            d = json.loads(pref.read_text(encoding="utf-8"))
            data["brave_system_theme"] = d.get("extensions", {}).get("theme", {}).get("system_theme", "__missing__")
            data["brave_custom_frame"] = d.get("browser", {}).get("custom_chrome_frame", "__missing__")
        except (OSError, json.JSONDecodeError):
            print("Brave: preferencias no legibles; se omite esa receta.", file=sys.stderr)
    atomic_json(SNAPSHOT, data)


def patch_brave():
    pref = CONFIG / "BraveSoftware/Brave-Browser/Default/Preferences"
    if not pref.exists():
        print("Brave: no se detectó el perfil; omitido.")
        return
    try:
        d = json.loads(pref.read_text(encoding="utf-8"))
        d.setdefault("extensions", {}).setdefault("theme", {})["system_theme"] = 1
        d.setdefault("browser", {})["custom_chrome_frame"] = False
        atomic_json(pref, d)
        print("Brave: tema del sistema y marco GTK configurados.")
    except (OSError, json.JSONDecodeError) as e:
        print(f"Brave: no se pudo cambiar Preferences: {e}", file=sys.stderr)


def patch_onlyoffice():
    path = HOME / ".var/app/org.onlyoffice.desktopeditors/config/onlyoffice/DesktopEditors.conf"
    if not path.exists():
        print("ONLYOFFICE: perfil Flatpak no encontrado; omitido.")
        return
    lines = path.read_text(encoding="utf-8").splitlines()
    found = False
    for i, line in enumerate(lines):
        if line.startswith("titlebar="):
            lines[i] = "titlebar=system"
            found = True
            break
    if not found:
        lines.append("titlebar=system")
    write(path, "\n".join(lines).rstrip() + "\n")
    print("ONLYOFFICE: decoración de ventana del sistema configurada.")


def patch_strata():
    path = CONFIG / "strata/settings.toml"
    if not path.exists():
        print("Strata: configuración no encontrada; omitido.")
        return
    # Strata was returned to its original layout at the user's request.
    print("Strata: conservado como estaba, según la última preferencia guardada.")


def apply():
    snapshot()
    # Permit Flatpak apps to read the user's installed GTK themes.
    if shutil.which("flatpak"):
        subprocess.run(["flatpak", "override", "--user", "--filesystem=xdg-data/themes:ro"], check=False)
        spotify = HOME / ".var/app/com.spotify.Client/config/spotify-flags.conf"
        if exists(HOME / ".var/app/com.spotify.Client"):
            write(spotify, "--ozone-platform=x11\n--disable-features=UseOzonePlatform\n")
            subprocess.run(["flatpak", "override", "--user", "--nosocket=wayland", "--socket=x11", "--env=WAYLAND_DISPLAY=", "--env=XDG_SESSION_TYPE=x11", "com.spotify.Client"], check=False)
            print("Spotify: se solicitó decoración GTK a través de XWayland.")
        android_dir = HOME / ".var/app/com.google.AndroidStudio/config/android-studio"
        if exists(HOME / ".var/app/com.google.AndroidStudio"):
            options = android_dir / "android-studio-native-titlebar.vmoptions"
            write(options, "-Dawt.toolkit.name=WLToolkit\n")
            subprocess.run(["flatpak", "override", "--user", f"--env=STUDIO_VM_OPTIONS={options}", "com.google.AndroidStudio"], check=False)
            print("Android Studio: conservado el toolkit Wayland con controles propios.")
    patch_brave()
    patch_onlyoffice()
    patch_strata()
    print(f"Ajustes por app aplicados. Respaldo local: {SNAPSHOT}")


def restore():
    if not SNAPSHOT.exists():
        raise SystemExit(f"No hay respaldo por app en {SNAPSHOT}")
    data = json.loads(SNAPSHOT.read_text(encoding="utf-8"))
    write(HOME / ".var/app/com.spotify.Client/config/spotify-flags.conf", data["spotify_flags"])
    write(HOME / ".var/app/com.google.AndroidStudio/config/android-studio-native-titlebar.vmoptions", data["android_vmoptions"])
    write(HOME / ".var/app/org.onlyoffice.desktopeditors/config/onlyoffice/DesktopEditors.conf", data["onlyoffice_config"])
    write(CONFIG / "strata/settings.toml", data["strata_settings"])
    write(FLATPAK_OVERRIDES / "global", data["flatpak_global_override"])
    write(FLATPAK_OVERRIDES / "com.spotify.Client", data["flatpak_spotify_override"])
    write(FLATPAK_OVERRIDES / "com.google.AndroidStudio", data["flatpak_android_override"])

    pref = CONFIG / "BraveSoftware/Brave-Browser/Default/Preferences"
    if pref.exists() and data.get("brave_system_theme") is not None:
        d = json.loads(pref.read_text(encoding="utf-8"))
        for chain, key in [(("extensions", "theme"), "system_theme"), (("browser",), "custom_chrome_frame")]:
            target = d
            for part in chain:
                target = target.setdefault(part, {})
            old = data.get("brave_" + ("system_theme" if key == "system_theme" else "custom_frame"), "__missing__")
            if old == "__missing__":
                target.pop(key, None)
            else:
                target[key] = old
        atomic_json(pref, d)
    print("Se restauraron los ajustes por app guardados. Reinicia las aplicaciones afectadas.")


if len(sys.argv) != 2 or sys.argv[1] not in {"apply", "restore"}:
    raise SystemExit("Uso: app-settings.py apply|restore")
apply() if sys.argv[1] == "apply" else restore()
