# FedoraRice

Configuración de terminal con estética Gruvbox, portable entre **GNOME** y **KDE Plasma**.

Todo lo de la terminal vive en `~/.config` con el formato estándar XDG, así que
funciona igual en cualquiera de los dos escritorios. Solo dos cosas dependen del
escritorio (el fondo de pantalla y la distribución del teclado), y `execute.sh`
detecta cuál estás usando y aplica solo esa parte.

```
Alacritty   terminal con opacidad y desenfoque, tema Gruvbox
zsh + starship   prompt de dos líneas con iconos Nerd Font
tmux         sesiones automáticas, prefijo Ctrl+A, bordes minimalistas
fastfetch    panel de info del sistema con logo propio
nvim, ranger, btop, bat   configs mínimos con la misma paleta
```

## Requisitos

- **Fedora** (desarrollado y probado en Fedora 44)
- `git` y `stow`: `sudo dnf install -y git stow`
- Para KDE: la sesión Plasma debe estar corriendo cuando corras `execute.sh`
  (es lo que permite aplicar el fondo).

## Instalación

```bash
git clone https://github.com/Dicocha/FedoraRice.git ~/linux-dotfiles
cd ~/linux-dotfiles
./install.sh
```

`install.sh` hace tres cosas:

1. Verifica que estén `git` y `stow`.
2. Crea los symlinks de configuración con stow.
3. Ejecuta `execute.sh`, que instala los paquetes con dnf, Oh My Zsh y sus
   plugins, y aplica el fondo, el teclado y el avatar.

Después de eso, abre una terminal nueva y verás el prompt.

## Cómo funciona: GNU Stow y los symlinks

El archivo real de cada configuración vive **dentro de este repo**. En tu home
hay un symlink que apunta a él.

```
~/.config/alacritty  ──symlink──>  ~/linux-dotfiles/Terminal/alacritty/.config/alacritty
```

Consecuencias prácticas:

- **Editas en el repo** (`nvim ~/linux-dotfiles/Terminal/...`), no en
  `~/.config`. Los dos caminos son el mismo archivo.
- **`git` guarda tus cambios** porque los archivos están en el repo.
- **Cada carpeta es un "paquete"** que agrupa lo que va junto.

Para ver a dónde apunta algo:

```bash
readlink ~/.config/alacritty
ls -l ~/.config/          # la 'l' al principio significa symlink
```

### Comandos útiles

| Qué quieres | Comando |
|---|---|
| Ver qué hay enlazado | `stow --verbose --target="$HOME" --dir=Terminal alacritty` |
| Simular sin tocar nada | `stow -n --target="$HOME" --dir=Terminal alacritty` |
| Deshacer los symlinks | `stow -D --target="$HOME" --dir=Terminal alacritty` |

> **Nota sobre `--target`.** Sí, es necesario aquí. El manual de stow dice
> que `--dir=DIR` cambia el target por defecto al *padre* de `DIR`. Sin
> `--target="$HOME"`, stow crearía un `.config/` dentro del propio repo con
> symlinks que se apuntan entre sí.

## Agregar una app nueva

1. Crea la carpeta del paquete conservando la ruta donde la app busca su config:

   ```
   Terminal/miapp/.config/miapp/config.toml
   ```

2. Enlénzalo:

   ```bash
   stow --target="$HOME" --dir=Terminal miapp
   ```

3. Agrega `miapp` a la lista en `install.sh` para que se instole automáticamente.
4. Si la necesita como paquete del sistema, agrégala al `dnf install` de `execute.sh`.

## Estructura

```
.
├── install.sh              punto de entrada: stow + execute.sh
├── execute.sh              dnf, Oh My Zsh, fondo, teclado, avatar
├── Terminal/
│   ├── alacritty/          .config/alacritty/ (tema Gruvbox separado)
│   ├── bat/                .config/bat/
│   ├── btop/               .config/btop/
│   ├── fastfetch/          .config/fastfetch/ (config + logo)
│   ├── nvim/               .config/nvim/
│   ├── ranger/             .config/ranger/ (rc.conf + colorschemes)
│   ├── starship/           .config/starship.toml
│   ├── tmux/               .config/tmux/
│   └── zsh/                .zshrc
├── assets/                 fondo de pantalla + icono de avatar
├── fonts/                  JetBrainsMono Nerd Font + Lexend
└── kde/                    .config/kxkbrc (layouts US/Latam)
```

Cada carpeta dentro guarda archivos en la ruta donde la aplicación los busca.
Eso es lo que hace que stow pueda recrearlos en el lugar correcto.

## Detalles del diseño

### Qué es de GNOME y qué es de KDE

| Cosa | Cómo se resuelve |
|---|---|
| Todo lo de la terminal | Igual en ambos: XDG estándar en `~/.config` |
| Fondo de pantalla | `gsettings` en GNOME, `plasma-apply-wallpaperimage` en KDE |
| Teclado US/Latam | `gsettings` en GNOME, `~/.config/kxkbrc` (paquete `kde/`) en KDE |
| Avatar | `AccountsService`, que usa **los dos** escritorios |

`execute.sh` lee `XDG_CURRENT_DESKTOP` para elegir la rama. Si el escritorio no
lo reconoce, avisa en vez de adivinar.

### Las fuentes

Se guardan solo **4 cortes** de JetBrainsMono Nerd Font (Regular, Bold, Italic,
BoldItalic) más Lexend. El repositorio tenía las familias completas
(`Nerd Font Mono`, `Nerd Font NL`, variantes `Propo` y los pesos finos), que
ocupaban 223 MB y no se usaban: `alacritty.toml` solo declara normal, bold e
italic.

> Las **Nerd Font** son las que traen los iconos de la fuente privada que usan
> starship (la ramita de git, la carpeta de inicio), fastfetch (los
> pictogramas de CPU, RAM y disco) y tmux. Con la JetBrainsMono normal esos
> iconos salen como cuadros vacíos.

El fondo es WebP (268 KB en vez de 13 MB en PNG).

El historial también se purgó con `git filter-repo`: los 199 blobs de las
fuentes que se eliminaron seguían en los commits viejos y `.git` pesaba
144 MB. Ahora pesa 2.2 MB, sin perder ninguno de los commits.

### KDE todavía no está completo

Lo que funciona: el terminal completo, el fondo y el teclado. Lo que **no** está
hecho y quedó fuera del MVP: tema visual de Plasma (colorscheme, panel, KWin,
atajos globales). La terminal no depende de nada de eso.

## Solución de problemas

**Los iconos del prompt salen como cuadraditos.**
Falta la Nerd Font. Corre `fc-cache -fv` y confirma con `fc-list | grep -i nerd`.

**`blur = true` de Alacritty no hace nada.**
El desenfoque depende del compositor. En KDE sobre Wayland puede requerir
compositor activo. Si no funciona, quita `blur` y deja solo `opacity`.

**El fondo no se aplica en KDE.**
`plasma-apply-wallpaperimage` necesita una sesión Plasma corriendo. Si la
ejecutas por TTY o desde otro sitio, aplícalo a mano desde Ajustes.

**`install.sh` dice que hay conflictos.**
Significa que ya tienes una config tuya en esa ruta. El script no borra nada:
respalda lo tuyo con `mv ARCHIVO ARCHIVO.bak` y vuelve a correrlo.

**`stow: Slashes are not permitted in package names`**
No uses `stow Terminal/zsh`. Es `stow --target="$HOME" --dir=Terminal zsh`.