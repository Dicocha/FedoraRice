# Colorscheme Gruvbox para ranger.
# ranger 1.9+ ya no acepta lineas "color ..." en rc.conf; el colorscheme
# es una clase de Python. Se carga desde ~/.config/ranger/colorschemes/.
#
# Mismos hex que Terminal/alacritty/themes/gruvbox_dark.toml

from ranger.gui.colorscheme import ColorScheme
from ranger.gui.color import (
    black, blue, cyan, green, magenta, red, white, yellow, default,
    normal, bold, reverse, dim,
)

BG0 = "#282828"
BG1 = "#3c3836"
BG2 = "#504945"
FG0 = "#fbf1c7"
FG1 = "#ebdbb2"
RED = "#fb4934"
GREEN = "#b8bb26"
YELLOW = "#fabd2f"
BLUE = "#83a598"
MAGENTA = "#fe8019"
AQUA = "#8ec07c"
NEUTRAL = "#a89984"


class Scheme(ColorScheme):
    progress_bar_color = blue

    def use(self, context):
        fg, bg, attr = default_colors

        if context.reset:
            return default_colors

        elif context.in_browser:
            if context.selected:
                attr = reverse
            else:
                attr = normal

            if context.empty or context.error:
                bg = RED
            if context.border:
                fg = BG2
            if context.media:
                if context.image:
                    fg = YELLOW
                else:
                    fg = MAGENTA
            if context.container:
                fg = RED
            if context.directory:
                attr |= bold
                fg = BLUE
            elif context.executable and not \
                    any((context.media, context.container, context.socket,
                         context.device, context.fifo)):
                attr |= bold
                fg = GREEN
            elif context.socket:
                attr |= bold
                fg = MAGENTA
            elif context.device or context.fifo:
                attr |= bold
                fg = YELLOW
            elif context.link:
                fg = AQUA
            if context.link and context.text:
                fg = FG1

            if context.bad:
                attr |= normal
                fg = RED
            if context.good:
                attr |= normal
                fg = GREEN
            if context.executable and not context.selected and not \
                    context.container and not context.media:
                fg = GREEN

            if context.has_preview and not context.selected:
                attr |= bold
                fg = BG2

        elif context.in_titlebar:
            if context.hostname:
                fg = RED if context.bad else GREEN
            elif context.tab:
                if context.tab.last_active:
                    attr |= bold
                    fg = YELLOW
                elif not context.tab.active:
                    fg = BG2
                else:
                    fg = FG1
            elif context.stack:
                fg = BG2
                attr |= bold

        else:
            if context.in_taskview:
                if context.task:
                    if context.task.selected:
                        attr |= reverse
                    elif context.task.loaded:
                        fg = FG1
                elif context.title:
                    fg = MAGENTA

            elif context.in_statusbar or context.title:
                if context.permissions and context.good:
                    if context.marked:
                        attr |= reverse
                    fg = BLUE
                    if context.bad:
                        fg = RED
                elif context.marked:
                    attr |= bold | reverse
                    fg = YELLOW

            if context.text and context.highlight:
                attr |= reverse

            if context.title and not context.hostname:
                fg = MAGENTA

        return fg, bg, attr

    # Ajustes puntuales donde no sirve cambiar solo fg/bg
    def draw_titlebar(self, screen, trash_title, kwarg):
        pass

    def draw_statusbar(self, screen, mode, widget, kwarg):
        pass

    def clear(self, screen):
        pass