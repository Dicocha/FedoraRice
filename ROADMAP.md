# Roadmap

Ideas para ampliar `FedoraRice` más allá del MVP.

**Estado actual:** el MVP solo cubre terminal, fondo de pantalla y teclado
(`alacritty`, paleta Gruvbox, JetBrainsMono Nerd Font, Lexend, `kxkbrc`).
Todo lo de esta página está **pendiente**.

**Objetivo:** Fedora KDE Plasma 44. Los comandos y rutas de aquí se verificaron
contra los repos de Fedora 44 (ver [Notas de verificación](#notas-de-verificación)).

## Índice

1. [Colores, fuentes e iconos](#1-colores-fuentes-e-iconos)
2. [Atajos y teclado](#2-atajos-y-teclado)
3. [Efectos y tiling](#3-efectos-y-tiling)
4. [Splash, bloqueo y arranque](#4-splash-bloqueo-y-arranque)
5. [Descartado (y por qué)](#5-descartado-y-por-qué)
6. [Notas de verificación](#notas-de-verificación)

---

## 1. Colores, fuentes e iconos

Riesgo: **bajo**

### El problema con gruvbox en KDE

Conviene separar dos cosas que se confunden:

- **La paleta gruvbox** (morhetz, 2012) son 16 colores en hex. Una paleta no
  caduca nunca.
- **El tema que implementa esa paleta** sí caduca, porque Plasma 5 → 6 cambió
  mucho por dentro.

Otro dato: la paleta de este repo es gruvbox **original** retocado a mano
(`gruvbox_dark.toml`, comentario *"Paleta Personalizada 60-30-10"*), **no**
gruvbox-material. Los 12 hex coinciden con los de gruvbox original.

Para Plasma 6 no existe un tema gruvbox mantenido:

| Fuente | Estado |
| --- | --- |
| `store.kde.org/p/1327719` (printesoi) | Plasma 5 |
| `SylEleuth/gruvbox-plus-kde` | Dice literalmente *"not tested on version 6.0+"* |
| `TheSerphh/Gruvbox-Kvantum` (2022) | Lo mejor parado: Kvantum es SVG puro y su formato es estable, pero 4 años sin mantenimiento |

Y `dnf search gruvbox` en Fedora 44 no devuelve nada: hay que traerlo de GitHub.

### Decisión: escribir el `.colors` a mano

Un archivo `.colors` es INI y mapea los 16 colores a los ~50 roles de la
interfaz de KDE. Ventajas: coincide exactamente con la terminal que ya está
lista, cero dependencias externas, y pesa unos 2 KB.

Ruta: `~/.local/share/color-schemes/NombreDelTema.colors`

**Ojo:** el formato no usa hex, usa `R,G,B` en decimal.

| hex | RGB | | hex | RGB |
| --- | --- | --- | --- | --- |
| `#282828` | `40,40,40` | | `#fb4934` | `251,73,52` |
| `#3c3836` | `60,56,54` | | `#b8bb26` | `184,187,38` |
| `#504945` | `80,73,69` | | `#fabd2f` | `250,189,47` |
| `#665c54` | `102,92,84` | | `#83a598` | `131,165,152` |
| `#7c6f64` | `124,111,100` | | `#d3869b` | `211,134,155` |
| `#fbf1c7` | `251,241,199` | | `#8ec07c` | `142,192,124` |
| `#ebdbb2` | `235,219,178` | | `#928374` | `146,131,116` |
| `#d5c4a1` | `213,196,161` | | `#fe8019` | `254,128,25` |
| `#bdae93` | `189,174,147` | | | |
| `#a89984` | `168,153,132` | | | |

Estos 18 hex están verificados contra el `colors/gruvbox.vim` del repo canónico
de gruvbox. La terminal solo usa 10 de ellos, pero un `.colors` de KDE necesita
la gama completa: KDE tiene muchos más roles que una terminal (bordes de foco,
textos deshabilitados, fondos alternos), y con 8 colores se acaba improvisando.

Secciones del formato:

| Sección | Qué controla |
| --- | --- |
| `[Colors:Window]` | Títulos de ventana, barras |
| `[Colors:View]` | Fondos de listas, campos de texto |
| `[Colors:Button]` | Botones |
| `[Colors:Selection]` | Texto seleccionado, foco |
| `[Colors:Tooltip]` | Tooltips |
| `[ColorEffects:Inactive]` | Variante de ventanas sin foco |
| `[ColorEffects:Disabled]` | Controles deshabilitados |
| `[General]` | `Name=` y `ColorScheme=` |
| `[KDE]` | `contrast=` |
| `[WM]` | Colores de la barra de título (activa/inactiva) |

Cada sección `[Colors:*]` lleva estas claves: `BackgroundNormal`,
`BackgroundAlternate`, `ForegroundNormal`, `ForegroundActive`,
`ForegroundInactive`, `ForegroundLink`, `ForegroundVisited`,
`ForegroundPositive`, `ForegroundNegative`, `ForegroundNeutral`,
`DecorationFocus` y `DecorationHover`.

> **Trampa**: en `[General]`, el valor de `Name=` debe coincidir **exactamente**
> con el nombre del archivo (sin la extensión `.colors`). Si no coinciden,
> Plasma no encuentra el esquema.

### Cómo se aplica

Fedora 44 incluye estos binarios en `plasma-workspace`:

```
plasma-apply-colorscheme      plasma-apply-cursortheme
plasma-apply-desktoptheme     plasma-apply-lookandfeel
plasma-apply-wallpaperimage
```

Son la vía correcta, y hay una razón importante para no editar `kdeglobals` a
mano: **KDE reescribe `kdeglobals` constantemente**, así que cualquier cambio
manual se pierde. Estos comandos escriben por la API de Plasma y sobreviven.

```sh
plasma-apply-colorscheme FedoraRice
```

Un **tema global** (`.lookandfeel`) es un paquete que agrupa esquema de color
+ estilo de widgets + fondo + iconos + cursor en un solo archivo. Se aplica con
`plasma-apply-lookandfeel` y vive en
`~/.local/share/plasma/look-and-feel/`.

### Fuentes

Preferir `~/.config/fontconfig/fonts.conf` antes que `~/.config/kcmfonts`.

Motivo: KDE es dueño de `kcmfonts` y lo sobrescribe cuando se cambia cualquier
ajuste desde Configuración del Sistema. fontconfig, en cambio, aplica igual a
aplicaciones Qt y GTK, y no lo pisa nadie.

```xml
<match target="monospace">
  <edit name="family" mode="prepend" binding="strong">
    <string>JetBrainsMono Nerd Font</string>
  </edit>
</match>
```

### Iconos

Instalar el tema en `~/.local/share/icons/NombreDelIconTheme/` y fijarlo en
`kdeglobals`:

```ini
[Icons]
Theme=NombreDelIconTheme
```

Para que se note de verdad hay que elegir una variante con el mismo nombre de
carpeta para `light`, `dark` y `crimson`.

### Apps que no son de KDE (GTK)

Para que las apps ajenas no rompan el look:

```
~/.config/gtk-3.0/settings.ini
~/.config/gtk-4.0/settings.ini
```

Enfocan `font_name` y `gtk-theme-name` a la fuente y al tema de iconos
elegidos arriba.

---

## 2. Atajos y teclado

Riesgo: **bajo**

| Archivo | Qué controla |
| --- | --- |
| `~/.config/kglobalshortcutsrc` | Atajos globales del escritorio |
| `~/.config/khotkeysrc` | Atajos personalizados |
| `~/.config/kxkbrc` | Distribución de teclado — **ya versionado** en `kde/` |

**Un archivo parcial es seguro.** KDE carga sus atajos por defecto desde su
framework y el archivo del usuario solo los sobrepone: los atajos que no
menciones conservan su valor original. No hace falta copiar los ~200 atajos.

Preajuste "terminal first":

| Atajo | Acción |
| --- | --- |
| `Super+Enter` | Alacritty |
| `Super+Q` | Cerrar ventana |
| `Super+E` | Gestor de archivos |
| `Super+Shift+Enter` | Terminal flotante (si hay tiling) |

Flujo recomendado, en vez de escribir el archivo a ciegas:

1. Configurar en *Configuración del Sistema → Atajos*
2. Copiar `~/.config/kglobalshortcutsrc` fuera de la VM
3. Podar lo que sea específico de esa máquina (resoluciones, monitores)

---

## 3. Efectos y tiling

Riesgo: **medio** — en una VM con renderizado por software los efectos
agresivos dan tirones y consumen CPU

| Archivo | Qué controla |
| --- | --- |
| `~/.config/kwinrc` | Compositor, animaciones, efectos |
| `~/.config/kwinrulesrc` | Reglas por ventana (ej. "esta app siempre encima") |

Secciones útiles de `kwinrc`:

| Sección | Qué hace |
| --- | --- |
| `[Plugins]` | Lista `kwin_effectsEnabled=...` — aquí se activan los efectos |
| `[Effect-Config]` | Configuración de cada efecto individual |
| `[Animation]` | Duración y curvas de las animaciones |
| `[Compositing]` | `Backend=` |

Scripts propios de KWin:

```
~/.local/share/kwin/scripts/<nombre>/
├── metadata.desktop
└── contents/code/main.js
```

Y hay que registrarlos en `kwinrc`, sección `[Plugins]`.

### Tiling: Krohnkite

Gestor de ventanas en mosaico para Plasma 6. Encaja muy bien con quien vive
en la terminal: es básicamente un `i3wm` dentro de Plasma, sin tirar GNOME ni
KDE.

**No está en los repos de Fedora** (`dnf list krohnkite` no devuelve nada), se
instala desde KDE Store. Se configura con `kwinrc` + `kglobalshortcutsrc`.

Empezar por pocas teclas, no por el preajuste completo:

| Atajo | Acción |
| --- | --- |
| `Super+Return` | Poner la ventana en mosaico |
| `Super+Shift+F` | Maximizar |
| `Super+Esc` | Cambiar de layout |

---

## 4. Splash, bloqueo y arranque

Riesgo: **bajo**

### Splash de arranque — sí es portable

Este es el "splash" de KDE: el logo que aparece mientras carga el escritorio.
**No es el login, no es Plymouth.** Es un solo archivo, no toca el bootloader,
así que es seguro de versionar.

```
~/.config/ksplashrc

[KSplash]
Theme=NombreDelTema
```

### Bloqueo de pantalla

```
~/.config/kscreenlockerrc
```

Apariencia y tiempo del bloqueo. Es distinto del login, y a diferencia de este
sí es personalizable en Plasma 6.

### Autostart

```
~/.config/autostart/mi-script.desktop
```

```ini
[Desktop Entry]
Type=Application
Name=Mi script
Exec=%h/.local/bin/mi-script.sh
X-GNOME-Autostart-enabled=true
```

Usar `%h` en vez de `/home/tu-usuario`: hace el archivo portable entre
máquinas y usuários.

Candidatos útiles: scripts de sincronización, aplicar el tema al iniciar, o
un atajo de terminal que no exista en el login.

---

## 5. Descartado (y por qué)

Se investigó y se decidió **no** hacer esto. Está anotado para no perder tiempo
después.

### Temas del login (SDDM) — ya no existe en Fedora 44

Fedora 44 sustituyó SDDM por **Plasma Login Manager (PLM)** — cambio aprobado
por FESCo, paquete `plasma-login-manager-6.7.5-1.fc44`.

PLM **no soporta temas QML personalizados**: está fijo al tema Breeze. Por eso
todos los tutoriales de "SDDM theme rice" que hay por ahí están desactualizados.

Forzar SDDM otra vez es pelear contra la distribución:

```sh
sudo dnf install plasma-login-manager kcm-plasmalogin
sudo systemctl enable --force plasmalogin.service
```

No vale la pena. Si algún día hace falta un login con QML custom, ahí sí se
revierte con `sudo dnf remove sddm sddm-kcm`.

### Plymouth (splash de arranque del sistema) — no se ve en VM

Fedora trae 5 temas: `bgrt`, `details`, `spinner` (el de fábrica), `text` y
`tribar`.

```sh
sudo plymouth-set-default-theme -l
sudo plymouth-set-default-theme -R spinner
```

El problema no es el comando, es el resultado: Plymouth vive dentro del
initramfs, así que **hay que reconstruirlo** en cada cambio de kernel. Y en una
VM sin KMS el splash cae a modo texto o directamente no aparece. Casi nunca
llegas a ver el resultado, y si algo sale mal, deja el sistema sin arrancar.

### GRUB — riesgo de dejar la VM sin boot

Tocar `/etc/default/grub` y luego `grub2-mkconfig` es el cambio con más
capacidad de romper un sistema de toda esta lista. Además, una VM arrancada
por UEFI apenas pasa por GRUB, así que el efecto del cambio es casi invisible.

### Panel y widgets — el archivo más peligroso de KDE

Queda fuera de alcance a propósito.

`~/.config/plasma-org.kde.plasma.desktop-appletsrc` guarda la posición de
**cada** widget con rutas absolutas a tu resolución y los IDs de los plugins
instalados. Copiarlo entre máquinas **rompe el panel**, y recuperarlo exige
borrar el archivo a mano desde una sesión de emergencia.

Si algún día se decide abordarlo, la vía segura es configurar el panel en la
VM y usar `konsave` (guarda y restaura perfiles de las ~20 config files de
KDE) en vez de copiar el `.desktop-appletsrc` directamente.

---

## Notas de verificación

Comprobado contra los repos de Fedora 44 en esta máquina:

| Comprobación | Resultado |
| --- | --- |
| `plasma-workspace` | `6.7.5-1.fc44` — incluye los 5 binarios `plasma-apply-*` |
| `plasma-login-manager` | `6.7.5-1.fc44` — es el login manager de F44 KDE |
| `sddm` | `0.21.0-13.fc44` — sigue disponible pero ya no es el de fábrica |
| `kwin` | `6.7.5-1.fc44` |
| `dnf search gruvbox` | 0 resultados — no está en los repos |
| `dnf list krohnkite` | 0 resultados — hay que usar KDE Store |

**Sin verificar** (comprobar en la VM al implementar):

- El contenido exacto de un `.colors` de KDE 6. El formato de la tabla de
  arriba está confirmado contra un archivo de referencia, pero ese archivo es
  de la era KF5. Conviene generarlo una vez desde *Configuración del Sistema →
  Colores → Exportar* y usar ese como plantilla.
- La configuración concreta de Krohnkite.
- Si el estilo de widgets Breeze acepta bien los colores de un `.colors`
  propio, o si hace falta un tema Kvantum.