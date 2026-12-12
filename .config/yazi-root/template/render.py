from dataclasses import dataclass
from pathlib import Path

import jinja2


@dataclass(frozen=True)
class RenderConfig:
    destination: Path
    render_options: dict[str, object]


@dataclass(frozen=True)
class TemplateConfig:
    template: Path
    render_configs: list[RenderConfig]


template_dir = Path(__file__).parent

configs = [
    TemplateConfig(
        template=template_dir / "keymap.toml.j2",
        render_configs=[
            RenderConfig(
                template_dir.parent / "regular" / "keymap.toml",
                {"file_picker": False},
            ),
            RenderConfig(
                template_dir.parent / "file-picker" / "keymap.toml",
                {"file_picker": True},
            ),
        ],
    ),
    TemplateConfig(
        template=template_dir / "yazi.toml.j2",
        render_configs=[
            RenderConfig(
                template_dir.parent / "regular" / "yazi.toml",
                {"file_picker": False},
            ),
            RenderConfig(
                template_dir.parent / "file-picker" / "yazi.toml",
                {"file_picker": True},
            ),
        ],
    ),
]


for template_config in configs:
    with template_config.template.open("r") as f:
        template = jinja2.Template(f.read())

    for render_config in template_config.render_configs:
        with render_config.destination.open("w") as f:
            rendered = template.render(**render_config.render_options)
            f.write(rendered)
