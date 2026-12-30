# Installer window layout, read by dmgbuild. The arrow in background.swift sits between the icons.
app = defines["app"]
format = "UDZO"
compression_level = 9
filesystem = "HFS+"
files = [app]
symlinks = {"Applications": "/Applications"}
icon = defines["icon"]
background = defines["background"]
# The height includes the title bar.
window_rect = ((240, 160), (640, 388))
default_view = "icon-view"
show_toolbar = show_status_bar = show_tab_view = show_pathbar = show_sidebar = False
icon_size = 112
text_size = 13
icon_locations = {"Mac Scout.app": (170, 205), "Applications": (470, 205)}
