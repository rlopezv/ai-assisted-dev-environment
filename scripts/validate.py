#!/usr/bin/env python3
"""
validate.py

Validador estructural y operativo básico del repositorio AI Assisted Dev Environments.

Responsabilidades:
- Validar ficheros YAML contra sus JSON Schemas
- Validar referencias cruzadas mínimas en compositions
- Validar coherencia operativa básica (scripts, outputs, etc.)

Alcance:
- stacks/*/stack.yaml
- environments/*/environment.yaml
- profiles/*/profile.yaml
- compositions/**/*.yaml

No valida:
- lógica de composición completa
- precedencia real de capas
- semántica profunda del sistema

Uso:
    python3 scripts/validate.py --repo-root .

Opciones:
    --type [all|stacks|environments|profiles|compositions]
    --fail-fast
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any, Callable

import jsonschema
import yaml

# ---------------------------------------------------------------------
# Carga de ficheros
# ---------------------------------------------------------------------


def load_yaml(path: Path) -> dict[str, Any]:
    """Carga un fichero YAML asegurando que el contenido es un objeto."""
    if not path.exists():
        raise FileNotFoundError(f"YAML file not found: {path}")

    with path.open("r", encoding="utf-8") as f:
        data = yaml.safe_load(f) or {}

    if not isinstance(data, dict):
        raise ValueError(f"Expected YAML object in {path}")

    return data


def load_json(path: Path) -> dict[str, Any]:
    """Carga un fichero JSON (usado para schemas)."""
    if not path.exists():
        raise FileNotFoundError(f"JSON file not found: {path}")

    with path.open("r", encoding="utf-8") as f:
        data = json.load(f)

    if not isinstance(data, dict):
        raise ValueError(f"Expected JSON object in {path}")

    return data


# ---------------------------------------------------------------------
# Validación contra schema
# ---------------------------------------------------------------------


def validate_schema(
    instance: dict[str, Any], schema: dict[str, Any], source: Path
) -> list[str]:
    """
    Valida un objeto contra un JSON Schema.

    Devuelve lista de errores formateados.
    """
    validator = jsonschema.Draft7Validator(schema)
    errors = sorted(validator.iter_errors(instance), key=lambda e: list(e.path))

    messages: list[str] = []

    for err in errors:
        path = ".".join(str(p) for p in err.path)
        prefix = f"{source}"
        if path:
            prefix += f" [{path}]"
        messages.append(f"{prefix}: {err.message}")

    return messages


# ---------------------------------------------------------------------
# Utilidades
# ---------------------------------------------------------------------


def find_yaml_files(base: Path, pattern: str) -> list[Path]:
    """Devuelve lista ordenada de YAMLs bajo un patrón."""
    return sorted(base.glob(pattern))


# ---------------------------------------------------------------------
# Validaciones específicas por tipo
# ---------------------------------------------------------------------


def validate_stack_operational(
    repo_root: Path,
    stack_data: dict[str, Any],
    stack_path: Path,
) -> list[str]:
    """
    Validaciones operativas para stacks:

    - existencia de install_script
    - coherencia de create_project_env
    """
    errors: list[str] = []

    setup = stack_data.get("setup", {})
    if isinstance(setup, dict):
        install_script = setup.get("install_script")

        if isinstance(install_script, str):
            install_path = repo_root / "scripts" / "install" / install_script
            if not install_path.exists():
                errors.append(
                    f"{stack_path}: referenced install script does not exist: {install_path}"
                )

        create_env = setup.get("create_project_env")
        if create_env is True:
            runtime = stack_data.get("developer_runtime", {})
            if not isinstance(runtime, dict) or not runtime.get("local_env_dir"):
                errors.append(
                    f"{stack_path}: setup.create_project_env=true but developer_runtime.local_env_dir is missing"
                )

    return errors


def validate_composition_references(
    repo_root: Path,
    composition_data: dict[str, Any],
    composition_path: Path,
) -> list[str]:
    """
    Valida que las referencias en composition.yaml existan en el repo.
    """
    errors: list[str] = []

    refs = {
        "profile": ("profiles", "profile.yaml"),
        "context": ("contexts", "project-context.yaml"),
        "environment": ("environments", "environment.yaml"),
        "stack": ("stacks", "stack.yaml"),
        "policy": ("policies", "policy.yaml"),
    }

    for key, (folder, filename) in refs.items():
        value = composition_data.get(key)

        if not value:
            continue

        if not isinstance(value, str):
            errors.append(f"{composition_path}: '{key}' must be a string")
            continue

        target = repo_root / folder / value / filename

        if not target.exists():
            errors.append(f"{composition_path}: missing referenced {key}: {target}")

    return errors


def validate_outputs_supported(
    composition_data: dict[str, Any],
    composition_path: Path,
) -> list[str]:
    """
    Valida que los outputs declarados en composition sean soportados por generate.py.
    """
    errors: list[str] = []

    supported_outputs = {
        ".vscode/settings.json",
        ".vscode/extensions.json",
        ".github/copilot-instructions.md",
        ".claude/CLAUDE.md",
        ".codex/config.toml",
    }

    outputs = composition_data.get("outputs", [])

    if outputs and isinstance(outputs, list):
        for item in outputs:
            if not isinstance(item, str):
                errors.append(f"{composition_path}: outputs must contain only strings")
                continue

            if item not in supported_outputs:
                errors.append(
                    f"{composition_path}: unsupported output '{item}'. "
                    f"Supported: {sorted(supported_outputs)}"
                )

    return errors


# ---------------------------------------------------------------------
# Validación por grupos
# ---------------------------------------------------------------------


def validate_group(
    repo_root: Path,
    file_paths: list[Path],
    schema_path: Path,
    extra_validator: Callable | None,
) -> tuple[list[Path], list[str]]:
    """
    Valida un grupo homogéneo de ficheros (stacks, environments, etc.).
    """
    ok: list[Path] = []
    errors: list[str] = []

    schema = load_json(schema_path)

    for path in file_paths:
        try:
            data = load_yaml(path)

            schema_errors = validate_schema(data, schema, path)
            extra_errors = (
                extra_validator(repo_root, data, path) if extra_validator else []
            )

            all_errors = schema_errors + extra_errors

            if all_errors:
                errors.extend(all_errors)
            else:
                ok.append(path)

        except Exception as exc:
            errors.append(f"{path}: {exc}")

    return ok, errors


def validate_compositions_group(
    repo_root: Path,
    file_paths: list[Path],
    schema_path: Path,
) -> tuple[list[Path], list[str]]:
    """
    Validación específica de compositions (schema + referencias + outputs).
    """
    ok: list[Path] = []
    errors: list[str] = []

    schema = load_json(schema_path)

    for path in file_paths:
        try:
            data = load_yaml(path)

            schema_errors = validate_schema(data, schema, path)
            ref_errors = validate_composition_references(repo_root, data, path)
            output_errors = validate_outputs_supported(data, path)

            all_errors = schema_errors + ref_errors + output_errors

            if all_errors:
                errors.extend(all_errors)
            else:
                ok.append(path)

        except Exception as exc:
            errors.append(f"{path}: {exc}")

    return ok, errors


# ---------------------------------------------------------------------
# CLI principal
# ---------------------------------------------------------------------


def main() -> None:
    """Punto de entrada principal del script."""
    parser = argparse.ArgumentParser()
    parser.add_argument("--repo-root", required=True)
    parser.add_argument(
        "--type",
        choices=["all", "stacks", "environments", "profiles", "compositions"],
        default="all",
    )
    parser.add_argument("--fail-fast", action="store_true")

    args = parser.parse_args()

    repo_root = Path(args.repo_root).resolve()
    schema_root = repo_root / "schema"

    groups: list[tuple[str, list[Path], Path, Any]] = []

    if args.type in ("all", "stacks"):
        groups.append(
            (
                "stacks",
                find_yaml_files(repo_root / "stacks", "*/stack.yaml"),
                schema_root / "stack.schema.json",
                validate_stack_operational,
            )
        )

    if args.type in ("all", "environments"):
        groups.append(
            (
                "environments",
                find_yaml_files(repo_root / "environments", "*/environment.yaml"),
                schema_root / "environment.schema.json",
                None,
            )
        )

    if args.type in ("all", "profiles"):
        groups.append(
            (
                "profiles",
                find_yaml_files(repo_root / "profiles", "*/profile.yaml"),
                schema_root / "profile.schema.json",
                None,
            )
        )

    if args.type in ("all", "compositions"):
        groups.append(
            (
                "compositions",
                find_yaml_files(repo_root / "compositions", "**/*.yaml"),
                schema_root / "composition.schema.json",
                "COMPOSITION_SPECIAL",
            )
        )

    total_errors: list[str] = []

    for name, files, schema_path, extra_validator in groups:
        if not files:
            print(f"⚠ No files found for {name}")
            continue

        if extra_validator == "COMPOSITION_SPECIAL":
            ok, errors = validate_compositions_group(repo_root, files, schema_path)
        else:
            ok, errors = validate_group(repo_root, files, schema_path, extra_validator)

        for path in ok:
            print(f"✓ {path.relative_to(repo_root)}")

        if errors:
            for err in errors:
                print(f"✗ {err}")
            total_errors.extend(errors)

            if args.fail_fast:
                raise SystemExit(1)

    if total_errors:
        print(f"\nValidation failed with {len(total_errors)} error(s)")
        raise SystemExit(1)

    print("\nValidation completed successfully")


if __name__ == "__main__":
    main()
