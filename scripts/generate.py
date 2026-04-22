#!/usr/bin/env python3
from __future__ import annotations

import argparse
from collections.abc import Iterable
from pathlib import Path
from typing import Any

from jinja2 import Environment, FileSystemLoader
from lib.composition import load_yaml, normalize_composition

OUTPUT_TEMPLATE_MAP: dict[str, str] = {
    ".vscode/settings.json": "vscode/settings.json.j2",
    ".vscode/extensions.json": "vscode/extensions.json.j2",
    ".github/copilot-instructions.md": "copilot/copilot-instructions.md.j2",
    ".claude/CLAUDE.md": "claude/CLAUDE.md.j2",
    ".codex/config.toml": "codex/config.toml.j2",
}


def ensure_parent(path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)


def render_template(
    env: Environment,
    template_name: str,
    output_path: Path,
    context: dict[str, Any],
) -> None:
    template = env.get_template(template_name)
    rendered = template.render(**context)
    ensure_parent(output_path)
    output_path.write_text(rendered.strip() + "\n", encoding="utf-8")


def load_generation_model(repo_root: Path, input_path: Path) -> dict[str, Any]:
    """
    Accept either:
    - a high-level composition.yaml
    - a resolved-environment.yaml produced by resolve_composition.py
    """
    raw = load_yaml(input_path)

    if "_composition" in raw:
        return raw

    if all(key in raw for key in ("profile", "context", "environment")):
        return normalize_composition(repo_root, input_path)

    raise ValueError(
        f"Input file {input_path} is neither a composition.yaml nor a resolved-environment.yaml"
    )


def get_composition_metadata(model: dict[str, Any]) -> dict[str, Any]:
    composition = model.get("composition")
    if isinstance(composition, dict):
        return composition

    resolved_composition = model.get("_composition")
    if isinstance(resolved_composition, dict):
        return resolved_composition

    return {}


def get_requested_outputs(model: dict[str, Any]) -> list[str]:
    composition = get_composition_metadata(model)
    outputs = composition.get("outputs", [])

    if not outputs:
        return list(OUTPUT_TEMPLATE_MAP.keys())

    if not isinstance(outputs, Iterable) or isinstance(outputs, (str, bytes)):
        raise ValueError("'composition.outputs' must be a list of output paths")

    normalized: list[str] = []
    for item in outputs:
        if not isinstance(item, str):
            raise ValueError("'composition.outputs' must contain only strings")
        if item not in OUTPUT_TEMPLATE_MAP:
            valid = ", ".join(sorted(OUTPUT_TEMPLATE_MAP.keys()))
            raise ValueError(f"Unsupported output '{item}'. Supported outputs: {valid}")
        normalized.append(item)
    return normalized


def build_template_context(model: dict[str, Any]) -> dict[str, Any]:
    vscode = model.get("vscode", {})
    agents = model.get("agents", {})
    project = model.get("project", {})
    context_stack = model.get("stack", {})

    copilot = agents.get("copilot", {})
    claude = agents.get("claude_code", {})
    codex = agents.get("codex_cli", {})
    composition = get_composition_metadata(model)

    return {
        "model": model,
        "profile": {
            "id": model.get("id"),
            "display_name": model.get("display_name"),
            "description": model.get("description"),
        },
        "project": project,
        "vscode": vscode,
        "agents": agents,
        "copilot": copilot,
        "claude": claude,
        "codex": codex,
        "stack": context_stack,
        "tools": model.get("tools", {}),
        "policies": model.get("policies", {}),
        "tasks": model.get("tasks", {}),
        "composition": composition,
    }


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--repo-root", required=True)
    parser.add_argument(
        "--composition",
        required=True,
        help="Path to composition.yaml or resolved-environment.yaml",
    )
    parser.add_argument("--output-dir", required=True)
    args = parser.parse_args()

    repo_root = Path(args.repo_root).resolve()
    input_path = Path(args.composition).resolve()
    output_dir = Path(args.output_dir).resolve()

    model = load_generation_model(repo_root, input_path)
    requested_outputs = get_requested_outputs(model)
    ctx = build_template_context(model)

    template_root = repo_root / "templates"
    env = Environment(
        loader=FileSystemLoader(str(template_root)),
        trim_blocks=True,
        lstrip_blocks=True,
    )

    for output_path_str in requested_outputs:
        template_name = OUTPUT_TEMPLATE_MAP[output_path_str]
        render_template(
            env,
            template_name,
            output_dir / output_path_str,
            ctx,
        )

    print(f"Generated environment at: {output_dir}")


if __name__ == "__main__":
    main()
