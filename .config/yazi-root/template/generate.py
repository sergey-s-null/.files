from pathlib import Path

import jinja2

TEMPLATE_PATH = Path(__file__).parent / "keymap.toml.j2"
OUTPUT_PATH = Path(__file__).parent.parent / "regular" / "keymap.toml"

CONTEXT = {"picker_mode": False, "minimal_keys": False}

with TEMPLATE_PATH.open("r") as f:
    raw_content = f.read()
    template = jinja2.Template(raw_content)
    rendered = template.render(**CONTEXT)

with OUTPUT_PATH.open("w") as f:
    f.write(rendered)
