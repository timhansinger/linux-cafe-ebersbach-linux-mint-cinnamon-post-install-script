#!/usr/bin/env python3
"""
Take screenshots of the GUI settings changed by the features (English + German)
and highlight the changed option with a red frame.

Must run inside a Linux Mint Cinnamon (X11) session, ideally on a test machine
AFTER ./run.sh, so the screenshots show the new values.

Each feature that should get a screenshot defines these fields:

  FEATURE_SHOT_CMD        command that opens the dialog (e.g. "cinnamon-settings windows")
  FEATURE_SHOT_PRE        optional shell command run before and after (e.g. "nemo -q")
  FEATURE_SHOT_STEPS_EN   labels to click before the screenshot, separated by "|"
  FEATURE_SHOT_STEPS_DE   (tabs, pages, menu entries)
  FEATURE_SHOT_TARGET_EN  label of the option to highlight (several separated by "|")
  FEATURE_SHOT_TARGET_DE  (a label can also be one line of a multi-line label,
                          e.g. the artist line of a wallpaper tile)
  FEATURE_SHOT_SEARCH_EN  optional text typed into the dialog's search field
  FEATURE_SHOT_SEARCH_DE  before looking for the target (for long lists)

Each step waits until its element exists and is clickable (not grayed out),
e.g. while the Update Manager is still checking for updates (see --step-timeout).

Output: docs/screenshots/<lang>/<feature-id>.png
If highlighting fails, the plain window is saved as <feature-id>.unmarked.png
(if possible) and listed at the end to be marked by hand.

Requirements: python3-pyatspi, imagemagick
"""

import argparse
import os
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
FEATURE_DIR = SCRIPT_DIR / "features"
SHOT_DIR = SCRIPT_DIR / "docs" / "screenshots"
LANGS = ("en", "de")
FIELDS = (
    "FEATURE_ID", "FEATURE_SHOT_CMD", "FEATURE_SHOT_PRE",
    "FEATURE_SHOT_STEPS_EN", "FEATURE_SHOT_STEPS_DE",
    "FEATURE_SHOT_TARGET_EN", "FEATURE_SHOT_TARGET_DE",
    "FEATURE_SHOT_SEARCH_EN", "FEATURE_SHOT_SEARCH_DE",
)
A11Y_KEYS = (
    ("org.cinnamon.desktop.interface", "toolkit-accessibility"),
    ("org.gnome.desktop.interface", "toolkit-accessibility"),
)
HIGHLIGHT_COLOR = "#e01b24"

try:
    import pyatspi
except ImportError:
    print("Error: pyatspi is missing. Install it with:\n  sudo apt-get install -y python3-pyatspi imagemagick")
    sys.exit(1)


class ShotError(Exception):
    pass


# --------------------------------------------------------------------------
# Feature files
# --------------------------------------------------------------------------

def load_features():
    """Source every feature file in bash and read the screenshot fields."""
    script = 'for v in "${@:2}"; do declare "$v="; done; . "$1" >/dev/null 2>&1; ' \
             'for v in "${@:2}"; do printf "%s\\0" "${!v}"; done'
    features = []
    for path in sorted(FEATURE_DIR.glob("*.feature.sh")):
        out = subprocess.run(["bash", "-c", script, "_", str(path), *FIELDS],
                             capture_output=True, check=True).stdout
        values = out.decode().split("\0")[:len(FIELDS)]
        f = dict(zip(FIELDS, values))
        if f["FEATURE_SHOT_CMD"]:
            features.append(f)
    return features


# --------------------------------------------------------------------------
# AT-SPI helpers
# --------------------------------------------------------------------------

def norm(text):
    text = (text or "").replace("_", "").replace("…", "...").strip()
    return text.rstrip(":").strip().casefold()


def is_showing(acc):
    try:
        return acc.getState().contains(pyatspi.STATE_SHOWING)
    except Exception:
        return False


def is_visible(acc):
    """Showing, or an icon-view item that is laid out on screen.

    GtkIconView items added after the view's accessible was created keep
    a stale "not showing" state until the view scrolls (e.g. wallpaper
    tiles that load after switching the collection).
    """
    if is_showing(acc):
        return True
    try:
        if acc.getRole() != pyatspi.ROLE_ICON:
            return False
    except Exception:
        return False
    ext = extents(acc)
    return bool(ext and ext[2] > 0 and ext[3] > 0)


def extents(acc):
    try:
        e = acc.queryComponent().getExtents(pyatspi.DESKTOP_COORDS)
        return (e.x, e.y, e.width, e.height)
    except Exception:
        return None


def apps():
    desktop = pyatspi.Registry.getDesktop(0)
    return [a for a in desktop if a is not None]


def app_key(app):
    try:
        return (app.get_process_id(), app.name)
    except Exception:
        return (None, app.name)


def windows(app):
    """Top-level windows of an app, newest first, only visible ones."""
    wins = [w for w in app if w is not None and is_showing(w)]
    return list(reversed(wins))


# Items whose label is often only available as text content, not as name
# (e.g. the wallpaper tiles in a GtkIconView)
TEXT_ROLES = (pyatspi.ROLE_ICON, pyatspi.ROLE_TABLE_CELL, pyatspi.ROLE_LIST_ITEM)


def label_of(acc):
    """Accessible name, or for nameless items their text content."""
    name = acc.name or ""
    if name:
        return name
    try:
        if acc.getRole() in TEXT_ROLES:
            text = acc.queryText()
            return text.getText(0, text.characterCount) or ""
    except Exception:
        pass
    return ""


def find(root, label, max_nodes=20000):
    """Breadth-first search for a showing element whose label matches.

    Priority: whole label equal > one line of a multi-line label equal
    (e.g. wallpaper tiles "Name\\nArtist\\nSize") > label starts with it.
    """
    want = norm(label)
    exact, line, prefix = None, None, None
    queue, seen = [root], 0
    while queue and seen < max_nodes:
        acc = queue.pop(0)
        seen += 1
        try:
            raw = label_of(acc)
            name = norm(raw)
        except Exception:
            continue
        if name and is_visible(acc):
            if name == want:
                exact = acc
                break
            if line is None and "\n" in raw and want in (norm(l) for l in raw.splitlines()):
                line = acc
            if prefix is None and name.startswith(want):
                prefix = acc
        try:
            # Big views (file lists) are not where settings live
            if acc.childCount > 500:
                continue
            queue.extend(c for c in acc if c is not None)
        except Exception:
            pass
    return exact or line or prefix


def find_in_app(app, label):
    for win in windows(app):
        acc = find(win, label)
        if acc is not None:
            return acc
    # Popup menus are sometimes separate top-level children of the app
    return find(app, label)


VERBOSE = False

# Items in sidebars/lists: "activate" means double-click there, but apps
# (e.g. Nemo preferences) switch pages when the selection changes.
SELECT_ROLES = (
    pyatspi.ROLE_TABLE_CELL, pyatspi.ROLE_LIST_ITEM,
    pyatspi.ROLE_TREE_ITEM, pyatspi.ROLE_PAGE_TAB,
)


def log(msg):
    if VERBOSE:
        print(f"\n    {msg}", end="", flush=True)


def action_names(acc):
    try:
        action = acc.queryAction()
        return action, [action.getName(i) for i in range(action.nActions)]
    except Exception:
        return None, []


def select_item(acc):
    """Select acc via the Selection interface of the nearest list/table above it."""
    node = acc
    for _ in range(3):
        parent = node.parent
        if parent is None:
            return False
        try:
            sel = parent.querySelection()
        except Exception:
            node = parent
            continue
        try:
            if sel.selectChild(node.getIndexInParent()):
                return True
        except Exception:
            pass
        return False
    return False


def mouse_click(acc, scale):
    ext = extents(acc)
    if not ext or ext[2] <= 0:
        raise ShotError(f"cannot click '{acc.name}'")
    x, y, w, h = ext
    # AT-SPI gives logical pixels, XTest wants physical ones
    pyatspi.Registry.generateMouseEvent(int(round((x + w / 2) * scale)),
                                        int(round((y + h / 2) * scale)), "b1c")


def is_sensitive(acc):
    try:
        states = acc.getState()
        return states.contains(pyatspi.STATE_SENSITIVE) and states.contains(pyatspi.STATE_ENABLED)
    except Exception:
        return False


def wait_for(app, label, timeout):
    """Wait until label exists and is not grayed out; return it (or the last match)."""
    end = time.time() + timeout
    acc = None
    while True:
        acc = find_in_app(app, label)
        if acc is not None and is_sensitive(acc):
            return acc
        if time.time() >= end:
            return acc
        time.sleep(1)


def dump(app, max_nodes=3000):
    """Verbose only: print the visible elements of the app (to find the right label)."""
    if not VERBOSE:
        return
    print("\n    --- visible elements (role | label) ---", end="")
    stack, seen = [(app, 0)], 0   # depth-first, so the output reads like a tree
    while stack and seen < max_nodes:
        acc, depth = stack.pop()
        seen += 1
        try:
            if acc is not app and not is_visible(acc):
                continue
            text = label_of(acc).replace("\n", " \\n ")
            if text:
                print(f"\n    {'  ' * min(depth, 10)}{acc.getRoleName()} | {text}", end="")
            if acc.childCount > 500:
                continue
            stack.extend(reversed([(c, depth + 1) for c in acc if c is not None]))
        except Exception:
            pass
    print("\n    ---", end="", flush=True)


def find_entry(root, max_nodes=20000):
    """First showing, editable text field (search box)."""
    queue, seen = [root], 0
    while queue and seen < max_nodes:
        acc = queue.pop(0)
        seen += 1
        try:
            if acc.getRole() in (pyatspi.ROLE_ENTRY, pyatspi.ROLE_TEXT) and is_showing(acc) \
                    and acc.getState().contains(pyatspi.STATE_EDITABLE):
                acc.queryEditableText()
                return acc
            if acc.childCount > 500:
                continue
            queue.extend(c for c in acc if c is not None)
        except Exception:
            pass
    return None


def search(app, text):
    for win in windows(app):
        entry = find_entry(win)
        if entry is not None:
            log(f"search field found, typing '{text}'")
            entry.queryEditableText().setTextContents(text)
            return
    raise ShotError("no search field found")


def click(acc, scale):
    action, names = action_names(acc)
    try:
        role = acc.getRoleName()
    except Exception:
        role = "?"
    log(f"'{acc.name}' role={role} actions={names}")

    if acc.getRole() in SELECT_ROLES:
        # A real click: selecting via AT-SPI only moves the highlight in some
        # apps (e.g. the Backgrounds sidebar), without loading the content.
        ext = extents(acc)
        if ext and ext[2] > 0 and ext[3] > 0 and is_showing(acc):
            log("-> mouse click")
            mouse_click(acc, scale)
            return
        if select_item(acc):
            log("-> selected via parent")
            return
        log("-> mouse click")
        mouse_click(acc, scale)
        return

    for wanted in ("click", "press", "activate", "toggle", "select"):
        if wanted in names:
            try:
                action.doAction(names.index(wanted))
                log(f"-> action '{wanted}'")
                return
            except Exception:
                break
    log("-> mouse click")
    mouse_click(acc, scale)


def toplevel(acc):
    while True:
        parent = acc.parent
        if parent is None or parent.getRole() == pyatspi.ROLE_APPLICATION:
            return acc
        acc = parent


MENU_ROLES = (
    pyatspi.ROLE_MENU, pyatspi.ROLE_MENU_BAR, pyatspi.ROLE_POPUP_MENU,
    pyatspi.ROLE_MENU_ITEM, pyatspi.ROLE_CHECK_MENU_ITEM, pyatspi.ROLE_RADIO_MENU_ITEM,
)


def row_extents(acc, window_ext):
    """Grow the target to its settings row (label + switch/combo next to it)."""
    best = extents(acc)
    if not best:
        raise ShotError("target has no position on screen")
    # A menu entry is already the whole row; GTK reports unreliable
    # positions for the menus around it, so never grow past it.
    if acc.getRole() in MENU_ROLES:
        return best
    max_h = max(best[3] * 3, best[3] + 60)
    node = acc.parent
    while node is not None and node.getRole() != pyatspi.ROLE_APPLICATION:
        if node.getRole() in MENU_ROLES:
            break
        ext = extents(node)
        if not ext or ext[3] > max_h or ext[2] > window_ext[2]:
            break
        best = ext
        node = node.parent
    return best


def clip(box, area):
    """Intersection of box with area (both x, y, w, h); None if they don't overlap."""
    x0, y0 = max(box[0], area[0]), max(box[1], area[1])
    x1 = min(box[0] + box[2], area[0] + area[2])
    y1 = min(box[1] + box[3], area[1] + area[3])
    if x1 <= x0 or y1 <= y0:
        return None
    return (x0, y0, x1 - x0, y1 - y0)


def wait_for_new_app(before, timeout):
    end = time.time() + timeout
    while time.time() < end:
        for app in apps():
            if app_key(app) not in before and windows(app):
                return app
        time.sleep(0.5)
    raise ShotError("no new window appeared")


# --------------------------------------------------------------------------
# Screenshots
# --------------------------------------------------------------------------

def im(*names):
    for n in names:
        if shutil.which(n):
            return n
    return None


def merge_marks(marks, gap):
    """Merge frames that would overlap or touch (closer than gap) into one."""
    marks = list(marks)
    merged = True
    while merged:
        merged = False
        for i in range(len(marks)):
            for j in range(i + 1, len(marks)):
                a, b = marks[i], marks[j]
                if (a[0] - gap < b[0] + b[2] and b[0] - gap < a[0] + a[2] and
                        a[1] - gap < b[1] + b[3] and b[1] - gap < a[1] + a[3]):
                    x0, y0 = min(a[0], b[0]), min(a[1], b[1])
                    x1 = max(a[0] + a[2], b[0] + b[2])
                    y1 = max(a[1] + a[3], b[1] + b[3])
                    marks[i] = (x0, y0, x1 - x0, y1 - y0)
                    del marks[j]
                    merged = True
                    break
            if merged:
                break
    return marks


FRAME_PAD = 6      # space between option and frame (logical px)
FRAME_STROKE = 4   # frame line width (logical px)


def take_shot(window_ext, marks, out_path, scale, popup_ext=None):
    """Screenshot the screen, crop to window (+ popup menu) and draw a frame per mark.

    Only the window and the popup are kept; with a popup, the rest of the
    bounding box (desktop, other windows) is made transparent.
    """
    boxes = [window_ext] + ([popup_ext] if popup_ext else [])
    x0 = max(0, min(b[0] for b in boxes))
    y0 = max(0, min(b[1] for b in boxes))
    x1 = max(b[0] + b[2] for b in boxes)
    y1 = max(b[1] + b[3] for b in boxes)
    s = lambda v: int(round(v * scale))
    width, height = s(x1 - x0), s(y1 - y0)

    def rect(b):
        bx, by, bw, bh = b
        return "rectangle {},{} {},{}".format(s(bx - x0), s(by - y0),
                                              s(bx - x0 + bw) - 1, s(by - y0 + bh) - 1)

    with tempfile.TemporaryDirectory() as tmp:
        raw = Path(tmp) / "screen.png"
        subprocess.run([im("import"), "-window", "root", str(raw)], check=True)
        cmd = [im("magick", "convert"), str(raw),
               "-crop", f"{width}x{height}+{s(x0)}+{s(y0)}", "+repage"]
        pad, stroke = FRAME_PAD, s(FRAME_STROKE)
        half = stroke // 2 + 1
        if marks:
            cmd += ["-fill", "none", "-stroke", HIGHLIGHT_COLOR, "-strokewidth", str(stroke)]
        for mx, my, mw, mh in marks:
            # keep the frame inside the picture when the row touches the edge
            left = max(half, s(mx - x0 - pad))
            top = max(half, s(my - y0 - pad))
            right = min(width - half, s(mx - x0 + mw + pad))
            bottom = min(height - half, s(my - y0 + mh + pad))
            cmd += ["-draw", f"roundrectangle {left},{top} {right},{bottom} 10,10"]
        if popup_ext:
            # alpha mask: white over window and popup, transparent elsewhere
            cmd += ["(", "+clone", "-alpha", "off", "-fill", "black", "-colorize", "100",
                    "-fill", "white", "-stroke", "none",
                    "-draw", rect(window_ext), "-draw", rect(popup_ext), ")",
                    "-alpha", "off", "-compose", "CopyOpacity", "-composite"]
        cmd += ["-strip", str(out_path)]
        subprocess.run(cmd, check=True)
    if shutil.which("optipng"):
        subprocess.run(["optipng", "-quiet", "-o2", str(out_path)])


# --------------------------------------------------------------------------
# Main
# --------------------------------------------------------------------------

def run_shell(cmd):
    if cmd:
        subprocess.run(cmd, shell=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def capture(feature, lang, args):
    fid = feature["FEATURE_ID"]
    steps = [s.strip() for s in feature[f"FEATURE_SHOT_STEPS_{lang.upper()}"].split("|") if s.strip()]
    targets = [t.strip() for t in feature[f"FEATURE_SHOT_TARGET_{lang.upper()}"].split("|") if t.strip()]
    out_dir = SHOT_DIR / lang
    out_dir.mkdir(parents=True, exist_ok=True)
    out_ok = out_dir / f"{fid}.png"
    out_unmarked = out_dir / f"{fid}.unmarked.png"

    env = dict(os.environ, LANGUAGE=f"{lang}:en" if lang != "en" else "en")
    run_shell(feature["FEATURE_SHOT_PRE"])
    time.sleep(1)
    before = {app_key(a) for a in apps()}
    proc = subprocess.Popen(feature["FEATURE_SHOT_CMD"], shell=True, env=env,
                            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                            start_new_session=True)
    app, window_ext = None, None
    try:
        app = wait_for_new_app(before, args.timeout)
        time.sleep(args.delay * 2)
        window_ext = extents(windows(app)[0])

        for step in steps:
            acc = wait_for(app, step, args.step_timeout)
            if acc is None:
                raise ShotError(f"step '{step}' not found")
            if not is_sensitive(acc):
                # some elements never report "sensitive"; try anyway
                log(f"'{step}' still looks grayed out after {args.step_timeout:g}s, clicking anyway")
            click(acc, args.scale)
            time.sleep(args.delay)

        search_text = feature[f"FEATURE_SHOT_SEARCH_{lang.upper()}"]
        if search_text:
            search(app, search_text)
            time.sleep(args.delay * 2)

        if not targets:
            raise ShotError("no FEATURE_SHOT_TARGET set")
        found = []
        for target in targets:
            # wait: some lists fill in late (e.g. wallpaper thumbnails)
            acc = wait_for(app, target, args.timeout)
            if acc is None:
                dump(app)
                raise ShotError(f"target '{target}' not found")
            found.append((target, acc))
        # The window (and popup, if any) is taken from the first target
        window = toplevel(found[0][1])
        window_ext = extents(window) or window_ext
        popup_ext = None
        # A menu entry lives in a popup: keep the main window in the picture
        if window.getRole() not in (pyatspi.ROLE_FRAME, pyatspi.ROLE_DIALOG):
            popup_ext = extents(window)
            window_ext = extents(windows(app)[-1]) or window_ext
        marks = []
        for target, acc in found:
            mark = row_extents(acc, window_ext)
            log(f"target '{acc.name}' role={acc.getRoleName()} extents={extents(acc)} frame={mark}")
            # Rows inside a scrolled area can be wider than what is visible:
            # keep the frame inside the window (or the popup it belongs to)
            container = popup_ext if popup_ext and clip(mark, popup_ext) else window_ext
            mark = clip(mark, container)
            if mark is None:
                raise ShotError(f"target '{target}' is outside the visible window area")
            marks.append(mark)
        # neighbouring rows get one common frame instead of overlapping ones
        marks = merge_marks(marks, 2 * FRAME_PAD + FRAME_STROKE)
        time.sleep(args.delay)
        take_shot(window_ext, marks, out_ok, args.scale, popup_ext)
        out_unmarked.unlink(missing_ok=True)
        return None
    except ShotError as err:
        if window_ext:
            try:
                take_shot(window_ext, [], out_unmarked, args.scale)
            except Exception:
                pass
        return str(err)
    finally:
        try:
            os.killpg(proc.pid, 15)
        except ProcessLookupError:
            pass
        run_shell(feature["FEATURE_SHOT_PRE"])
        time.sleep(1)


def gsettings(*args):
    r = subprocess.run(["gsettings", *args], capture_output=True, text=True)
    return r.stdout.strip() if r.returncode == 0 else None


def detect_scale():
    """HiDPI factor: AT-SPI reports logical pixels, the screenshot has physical ones."""
    try:
        import gi
        gi.require_version("Gdk", "3.0")
        from gi.repository import Gdk
        display = Gdk.Display.get_default()
        if display is not None:
            monitor = display.get_primary_monitor() or display.get_monitor(0)
            if monitor is not None:
                return float(monitor.get_scale_factor())
    except Exception:
        pass
    for schema in ("org.cinnamon.desktop.interface", "org.gnome.desktop.interface"):
        value = gsettings("get", schema, "scaling-factor")
        try:
            factor = int((value or "").split()[-1])
        except (ValueError, IndexError):
            continue
        if factor > 0:
            return float(factor)
    return 1.0


def main():
    parser = argparse.ArgumentParser(description=(__doc__ or "").strip(),
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", action="append", metavar="FEATURE_ID",
                        help="only this feature (can be given several times)")
    parser.add_argument("--lang", choices=LANGS, action="append", help="only this language")
    parser.add_argument("--delay", type=float, default=0.8, help="seconds to wait after each click")
    parser.add_argument("--timeout", type=float, default=15, help="seconds to wait for a window")
    parser.add_argument("--step-timeout", type=float, default=90,
                        help="seconds to wait until a step is available (not grayed out)")
    parser.add_argument("--scale", type=float, default=None,
                        help="screen scaling factor (HiDPI, e.g. 2); detected automatically if omitted")
    parser.add_argument("--verbose", action="store_true",
                        help="print which element each step found and how it was clicked")
    args = parser.parse_args()
    global VERBOSE
    VERBOSE = args.verbose

    if os.environ.get("XDG_SESSION_TYPE") == "wayland":
        print("Error: please run this in an X11 session.")
        return 1
    if not im("import") or not im("magick", "convert"):
        print("Error: ImageMagick is missing. Install it with:\n  sudo apt-get install -y imagemagick")
        return 1

    if args.scale is None:
        args.scale = detect_scale()
    print(f"Screen scaling factor: {args.scale:g} (override with --scale)")

    features = load_features()
    if args.only:
        features = [f for f in features if f["FEATURE_ID"] in args.only]
    if not features:
        print("No features with FEATURE_SHOT_CMD found.")
        return 1
    langs = args.lang or list(LANGS)

    old_a11y = {key: gsettings("get", *key) for key in A11Y_KEYS}
    for key, value in old_a11y.items():
        if value is not None:
            gsettings("set", *key, "true")

    failed = []
    try:
        for f in features:
            for lang in langs:
                print(f"[{lang}] {f['FEATURE_ID']} ... ", end="", flush=True)
                err = capture(f, lang, args)
                if err:
                    print(f"FAILED ({err})")
                    failed.append((lang, f["FEATURE_ID"], err))
                else:
                    print("ok")
    finally:
        for key, value in old_a11y.items():
            if value is not None:
                gsettings("set", *key, value)

    if failed:
        print("\nThese screenshots need to be done by hand:")
        for lang, fid, err in failed:
            unmarked = SHOT_DIR / lang / f"{fid}.unmarked.png"
            hint = f" (unmarked: {unmarked.relative_to(SCRIPT_DIR)})" if unmarked.exists() else ""
            print(f"  - docs/screenshots/{lang}/{fid}.png: {err}{hint}")
        print("Mark the option with a red frame (e.g. with Flameshot) and save it under the name above.")
    print("\nThen run ./generate-docs.sh to embed the screenshots.")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
