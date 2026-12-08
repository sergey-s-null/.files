from pathlib import Path

import jinja2

template_path = Path(__file__).parent / "keymap.toml.j2"
regular_keymap_path = Path(__file__).parent.parent / "regular" / "keymap.toml"
file_picker_keymap_path = Path(__file__).parent.parent / "file-picker" / "keymap.toml"


with template_path.open("r") as f:
    raw_content = f.read()
    template = jinja2.Template(raw_content)


with regular_keymap_path.open("w") as f:
    rendered = template.render(file_picker=False)
    f.write(rendered)


with file_picker_keymap_path.open("w") as f:
    rendered = template.render(file_picker=False)
    f.write(rendered)
