"""Render a GDS to PNG under KLayout batch mode.

Invoke as:

    GDS=in.gds PNG=out.png klayout -b -zz -r physical/render_gds.py

``pya`` is KLayout's Python module and is only importable from that
process. This script does not invent a picture when the layout cannot
be read.
"""

from __future__ import annotations

import os
import sys


def main() -> None:
    try:
        import pya
    except ImportError:
        sys.stderr.write("pya is not importable; run this file with klayout -b -r\n")
        sys.exit(2)
    gds = os.environ.get("GDS", "")
    png = os.environ.get("PNG", "")
    if not gds or not png:
        sys.stderr.write("set GDS and PNG\n")
        sys.exit(2)
    layout = pya.Layout()
    layout.read(gds)
    view = pya.LayoutView()
    view.show_layout(layout, True)
    view.max_hier()
    view.set_config("background-color", "#101014")
    width = int(os.environ.get("PNG_W", "1600"))
    height = int(os.environ.get("PNG_H", "1200"))
    view.save_image(png, width, height)
    print(f"wrote {png}")


if __name__ == "__main__":
    main()
