#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any

import yaml
from jinja2 import Environment, FileSystemLoader


def load_yaml(path: Path) -> dict[str, Any]:
    if not path.exists():
        raise FileNotFoundError(f"YAML file not found: {path}")
    with path.open("r", encoding="utf-8") as f:
        data = yaml.safe_load(f) or {}
    if not isinstance(data, dict):
        raise ValueError(f"Expected YAML object in {path}")
    return data


def deep_merge(base: Any, override: Any) -> Any:
    """
    Minimal merge strategy:
    - dict + dict => recursive merge
    - list + list => concatenation with dedup preserving order
    - otherwise override wins
    """
    if isinstance(base, dict) and isinstance(override, dict):
        result = dict(base)
        for key, value in override.items():
            if key in result:
                result[key] = deep_merge(result[key], value)
            else:
                result[key] = value
        return result

    if isinstance(base, list) and isinstance(override, list):
        result = []
        seen = set()
        for item in base + override:
            marker = json.dumps(item, sort_keys=True, ensure_ascii=False) if isinstance(item, (dict, list)) else repr(item)
            if marker not in seen:
                seen.add(marker)
                result.append(item)
        return result

    return override


def resolve_component(repo_root: Path, folder: str, name: str, filename: str) -> dict[str, Any]:
    path = repo_root / folder / name / filename
    data = load_yaml(path)
    data["_meta"] = {
        "name": name,
        "path": str(path.relative_to(repo_root)),
        "type": folder.rstrip("s"),
    }
    return data


def normalize_composition(repo_root: Path, composition_path: Path) -> dict[str, Any]:
    composition = load_yaml(composition_path)

    required = ["profile", "context", "environment"]
    missing = [k for k in required if k not in composition]
    if missing:
        raise ValueError(f"Missing keys in composition: {missing}")

    merged: dict[str, Any] = {}

    if "stack" in composition:
        stack = resolve_component(repo_root, "stacks", composition["stack"], "stack.yaml")
        merged = deep_merge(merged, stack)

    if "policy" in composition:
        policy = resolve_component(repo_root, "policies", composition["policy"], "policy.yaml")
        merged = deep_merge(merged, policy)

    environment = resolve_component(repo_root, "environments", composition["environment"], "environment.yaml")
    merged = deep_merge(merged, environment)

    profile = resolve_component(repo_root, "profiles", composition["profile"], "profile.yaml")
    merged = deep_merge(merged, profile)

    context = resolve_component(repo_root, "contexts", composition["context"], "project-context.yaml")
    merged = deep_merge(merged, context)

    merged = deep_merge(merged, {"composition": composition})
    return merged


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


def build_template_context(model: dict[str, Any]) -> dict[str, Any]:
    vscode = model.get("vscode", {})
    agents = model.get("agents", {})
    project = model.get("project", {})
    context_stack = model.get("stack", {})

    copilot = agents.get("copilot", {})
    claude = agents.get("claude_code", {})
    codex = agents.get("codex_cli", {})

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
    }


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--repo-root", required=True)
    parser.add_argument("--composition", required=True)
    parser.add_argument("--output-dir", required=True)
    args = parser.parse_args()

    repo_root = Path(args.repo_root).resolve()
    composition_path = Path(args.composition).resolve()
    output_dir = Path(args.output_dir).resolve()

    model = normalize_composition(repo_root, composition_path)
    ctx = build_template_context(model)

    template_root = repo_root / "templates"
    env = Environment(
        loader=FileSystemLoader(str(template_root)),
        trim_blocks=True,
        lstrip_blocks=True,
    )

    render_template(
        env,
        "vscode/settings.json.j2",
        output_dir / ".vscode/settings.json",
        ctx,
    )
    render_template(
        env,
        "vscode/extensions.json.j2",
        output_dir / ".vscode/extensions.json",
        ctx,
    )
    render_template(
        env,
        "copilot/copilot-instructions.md.j2",
        output_dir / ".github/copilot-instructions.md",
        ctx,
    )
    render_template(
        env,
        "claude/CLAUDE.md.j2",
        output_dir / ".claude/CLAUDE.md",
        ctx,
    )
    render_template(
        env,
        "codex/config.toml.j2",
        output_dir / ".codex/config.toml",
        ctx,
    )

    print(f"Generated environment at: {output_dir}")


if __name__ == "__main__":
    main()