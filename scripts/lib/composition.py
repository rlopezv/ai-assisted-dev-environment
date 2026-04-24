#!/usr/bin/env python3
"""
composition.py

Lógica compartida de composición del repositorio AI Assisted Dev Environments.

Responsabilidades:
- cargar y volcar YAML
- aplicar merges profundos entre capas
- resolver componentes desde el árbol del repositorio
- construir el modelo expandido para generación
- construir el modelo reducido para setup (`resolved-environment.yaml`)

Modelos soportados:

1. normalize_composition(...)
   Devuelve el modelo completo orientado a generación de artefactos.
   Aplica la precedencia definida en ADR-0005:

       base environment
       -> environment
       -> policy
       -> stack
       -> profile
       -> context
       -> overrides

2. build_resolved_environment(...)
   Devuelve el modelo reducido orientado a setup.
   Produce el contenido de `resolved-environment.yaml` y mantiene solo
   la configuración necesaria para el entorno operativo, junto con
   metadata mínima de trazabilidad.
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

import yaml


def load_yaml(path: Path) -> dict[str, Any]:
    """
    Carga un fichero YAML y asegura que el contenido es un objeto.
    """
    if not path.exists():
        raise FileNotFoundError(f"YAML file not found: {path}")

    with path.open("r", encoding="utf-8") as f:
        data = yaml.safe_load(f) or {}

    if not isinstance(data, dict):
        raise ValueError(f"Expected YAML object in {path}")

    return data


def dump_yaml(path: Path, data: dict[str, Any]) -> None:
    """
    Vuelca un objeto YAML a disco, creando directorios padres si hace falta.
    """
    path.parent.mkdir(parents=True, exist_ok=True)

    with path.open("w", encoding="utf-8") as f:
        yaml.safe_dump(data, f, sort_keys=False, allow_unicode=True)


def deep_merge(base: Any, override: Any) -> Any:
    """
    Aplica merge profundo entre dos estructuras.

    Reglas:
    - dict + dict => merge recursivo
    - list + list => concatenación con deduplicación preservando orden
    - cualquier otro caso => override sustituye a base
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
            marker = (
                json.dumps(item, sort_keys=True, ensure_ascii=False)
                if isinstance(item, (dict, list))
                else repr(item)
            )
            if marker not in seen:
                seen.add(marker)
                result.append(item)

        return result

    return override


def resolve_component(
    repo_root: Path,
    folder: str,
    name: str,
    filename: str,
) -> dict[str, Any]:
    """
    Resuelve un componente del repositorio a partir de:
    - carpeta lógica (profiles, stacks, etc.)
    - nombre de subcarpeta
    - nombre de fichero

    Añade metadata mínima de origen en `_meta`.
    """
    path = repo_root / folder / name / filename
    data = load_yaml(path)
    data["_meta"] = {
        "name": name,
        "path": str(path.relative_to(repo_root)),
        "type": folder.rstrip("s"),
    }
    return data


def load_optional_component(
    repo_root: Path,
    folder: str,
    name: str | None,
    filename: str,
) -> dict[str, Any]:
    """
    Carga un componente opcional. Si no hay nombre, devuelve objeto vacío.
    """
    if not name:
        return {}
    return resolve_component(repo_root, folder, name, filename)


def normalize_composition(repo_root: Path, composition_path: Path) -> dict[str, Any]:
    """
    Resuelve una composition completa para generación de artefactos.

    Aplica la precedencia definida por ADR-0005:

        base environment
        -> environment
        -> policy
        -> stack
        -> profile
        -> context
        -> overrides

    Este modelo expandido está orientado a generación (`generate.py`),
    no a setup.
    """
    composition = load_yaml(composition_path)

    required = ["profile", "context", "environment"]
    missing = [k for k in required if k not in composition]
    if missing:
        raise ValueError(f"Missing keys in composition: {missing}")

    merged: dict[str, Any] = {}

    # Base environment
    base_env_path = repo_root / "environments" / "base" / "environment.yaml"
    if base_env_path.exists():
        merged = deep_merge(merged, load_yaml(base_env_path))

    # Environment
    environment = resolve_component(
        repo_root,
        "environments",
        composition["environment"],
        "environment.yaml",
    )
    merged = deep_merge(merged, environment)

    # Policy
    if "policy" in composition:
        policy = resolve_component(
            repo_root,
            "policies",
            composition["policy"],
            "policy.yaml",
        )
        merged = deep_merge(merged, policy)

    # Stack
    if "stack" in composition:
        stack = resolve_component(
            repo_root,
            "stacks",
            composition["stack"],
            "stack.yaml",
        )
        merged = deep_merge(merged, stack)

    # Profile
    profile = resolve_component(
        repo_root,
        "profiles",
        composition["profile"],
        "profile.yaml",
    )
    merged = deep_merge(merged, profile)

    # Context
    context = resolve_component(
        repo_root,
        "contexts",
        composition["context"],
        "project-context.yaml",
    )
    merged = deep_merge(merged, context)

    # Overrides
    overrides = composition.get("overrides", {})
    if overrides:
        if not isinstance(overrides, dict):
            raise ValueError("'overrides' must be a YAML object")
        merged = deep_merge(merged, overrides)

    merged = deep_merge(merged, {"composition": composition})
    return merged


def build_resolved_environment(
    repo_root: Path,
    composition_path: Path,
) -> dict[str, Any]:
    """
    Construye el modelo reducido para setup a partir de una composition.

    Produce el contenido de `resolved-environment.yaml`, orientado al
    runtime del entorno y consumido por `setup.sh`.

    Incluye:
    - environment
    - policy
    - stack
    - overrides
    - metadata mínima (_profile, _context, _composition)

    No incluye el modelo completo de profile/context necesario para
    generación de artefactos.
    """
    composition = load_yaml(composition_path)

    if "environment" not in composition:
        raise ValueError("Composition must define 'environment'")

    resolved: dict[str, Any] = {}

    # Base environment
    base_env_path = repo_root / "environments" / "base" / "environment.yaml"
    if base_env_path.exists():
        resolved = deep_merge(resolved, load_yaml(base_env_path))

    # Environment
    environment = resolve_component(
        repo_root,
        "environments",
        composition["environment"],
        "environment.yaml",
    )
    resolved = deep_merge(resolved, environment)

    # Preservar identidad principal del entorno para el artefacto resolved.
    resolved_identity = {
        "id": environment.get("id"),
        "display_name": environment.get("display_name"),
        "description": environment.get("description"),
        "inherits": environment.get("inherits"),
        "_meta": environment.get("_meta"),
    }

    # Policy
    policy = load_optional_component(
        repo_root,
        "policies",
        composition.get("policy"),
        "policy.yaml",
    )
    resolved = deep_merge(resolved, policy)

    # Stack
    stack = load_optional_component(
        repo_root,
        "stacks",
        composition.get("stack"),
        "stack.yaml",
    )
    resolved = deep_merge(resolved, stack)

    # Overrides
    overrides = composition.get("overrides", {})
    if overrides:
        if not isinstance(overrides, dict):
            raise ValueError("'overrides' must be a YAML object")
        resolved = deep_merge(resolved, overrides)

    # Restaurar identidad principal del entorno tras aplicar policy/stack/overrides.
    for key, value in resolved_identity.items():
        if value is not None:
            resolved[key] = value

    # Metadata mínima para trazabilidad
    profile_name = composition.get("profile")
    context_name = composition.get("context")

    if profile_name:
        resolved["_profile"] = {"name": profile_name}

    if context_name:
        resolved["_context"] = {"name": context_name}

    resolved["_composition"] = {
        "path": str(composition_path),
        "id": composition.get("id", composition_path.stem),
        "display_name": composition.get("display_name"),
        "profile": profile_name,
        "context": context_name,
        "environment": composition.get("environment"),
        "stack": composition.get("stack"),
        "policy": composition.get("policy"),
        "outputs": composition.get("outputs", []),
    }

    return resolved
