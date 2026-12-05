const Applet = imports.ui.applet;
const GLib = imports.gi.GLib;
const Util = imports.misc.util;

class RofiMenu extends Applet.IconApplet {
    constructor(orientation, panelHeight, instanceId) {
        super(orientation, panelHeight, instanceId);
        this.set_applet_icon_path('/usr/share/icons/hicolor/scalable/emblems/emblem-debian-white.svg');
        this.set_applet_tooltip('Applications');
    }

    on_applet_clicked() {
        Util.spawn([GLib.build_filenamev([GLib.get_home_dir(), '.local', 'bin', 'rofi-launcher']),
            '-show', 'drun']);
    }
}

function main(metadata, orientation, panelHeight, instanceId) {
    return new RofiMenu(orientation, panelHeight, instanceId);
}
