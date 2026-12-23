"""Row encoding and selection for the Wi-Fi, Bluetooth and tray menus."""

import os
import re
import subprocess
from collections import Counter
from pathlib import Path

from gi.repository import GLib

ROFI_DMENU = str(Path(__file__).resolve().parents[1] / "bin/rofi-dmenu")


def plain(text):
    # Newline starts another row. NUL and unit separator introduce rofi options.
    return re.sub(r"[\x00-\x1f\x7f-\x9f\u2028\u2029]", " ", text)


def markup(text):
    return GLib.markup_escape_text(plain(text))


def row(text, icon):
    return f"{plain(text)}\0icon\x1f{plain(icon)}\n"


def distinct_labels(entries):
    """Append identifiers only when names would look the same in rofi."""
    labels = [(plain(name).strip(), identifier) for name, identifier in entries]
    counts = Counter(name for name, _ in labels)
    return [f"{name}  ·  {identifier}" if counts[name] > 1 else name
            for name, identifier in labels]


def selection(status, output, count):
    """Only a successful, single, in-range selection may dispatch an action."""
    if status != 0 or not re.fullmatch(r"[0-9]{1,10}\n?", output):
        return None
    index = int(output)
    return index if index < count else None


def rofi(prompt, rows):
    result = subprocess.run([ROFI_DMENU, "-p", prompt, "-i", "-no-custom",
                             "-show-icons", "-format", "i"],
                            input="".join(rows), capture_output=True, text=True)
    return selection(result.returncode, result.stdout, len(rows))


def live_selection(proc, loop, choices):
    """Let GLib append scan results while rofi is open, then use the final count."""
    def exited(_pid, status):
        # GLib has already reaped the process, so Popen.wait() loses its status.
        proc.returncode = os.waitstatus_to_exitcode(status)
        loop.quit()

    GLib.child_watch_add(GLib.PRIORITY_DEFAULT, proc.pid, exited)
    loop.run()
    # A final scan update may still be buffered when rofi exits. communicate
    # closes stdin while tolerating a broken pipe, then drains stdout.
    output, _ = proc.communicate()
    return selection(proc.returncode, output, len(choices))
