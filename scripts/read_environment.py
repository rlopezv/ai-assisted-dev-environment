#!/usr/bin/env python3
"""
read_environment.py

Lee un environment o resolved-environment.yaml y expone valores concretos
o variables de entorno exportables para scripts de shell.

Responsabilidades:
- cargar YAML de entorno
- leer claves anidadas mediante dot notation
- exportar variables normalizadas para setup.sh y scripts auxiliares

Uso:
    python3 scripts/read_environment.py --file .generated/resolved-environment.yaml --export

    python3 scripts/read_environment.py \
        --file .generated/resolved-environment.yaml \
        --get runtime.local_ai.model

Opciones:
    --file
        Ruta al environment.yaml o resolved-environment.yaml.

    --get
        Clave anidada a recuperar (puede repetirse).

    --export
        Imprime un bloque de `export KEY='value'` para ser consumido desde shell.
"""

from __future__ import annotations

import argparse
from pathlib import Path
from typing import Any

import yaml


def load_yaml(path: Path) -> dict[str, Any]:
    """
    Carga un fichero YAML y asegura que el contenido es un objeto.
    """
    with path.open("r", encoding="utf-8") as f:
        data = yaml.safe_load(f) or {}

    if not isinstance(data, dict):
        raise ValueError("environment.yaml must contain a YAML object")

    return data


def get_nested(data: dict[str, Any], dotted: str, default: Any = "") -> Any:
    """
    Recupera una clave anidada usando notación con puntos.

    Ejemplo:
        get_nested(data, "runtime.local_ai.model")
    """
    current: Any = data
    for part in dotted.split("."):
        if not isinstance(current, dict) or part not in current:
            return default
        current = current[part]
    return current


def shell_escape(value: Any) -> str:
    """
    Escapa un valor para exportarlo de forma segura en shell.

    Los booleanos se convierten a 'true' / 'false' para facilitar consumo
    desde bash.
    """
    if isinstance(value, bool):
        text = "true" if value else "false"
    else:
        text = str(value)

    return "'" + text.replace("'", "'\"'\"'") + "'"


def main() -> None:
    """
    Punto de entrada principal del lector de entornos.
    """
    parser = argparse.ArgumentParser(
        description="Read values from an environment/resolved-environment YAML."
    )
    parser.add_argument(
        "--file",
        required=True,
        help="Path to the environment.yaml or resolved-environment.yaml file.",
    )
    parser.add_argument(
        "--get",
        action="append",
        default=[],
        help="Nested key to read using dot notation. Can be repeated.",
    )
    parser.add_argument(
        "--export",
        action="store_true",
        help="Print shell exports for setup.sh consumption.",
    )
    args = parser.parse_args()

    data = load_yaml(Path(args.file))

    if args.export:
        mappings = {
            "ENV_ID": get_nested(data, "id"),
            "ENV_DISPLAY_NAME": get_nested(data, "display_name"),
            "ENV_DESCRIPTION": get_nested(data, "description", ""),
            "PYTHON_VERSION": get_nested(
                data, "runtime.development.python.version", "3.10+"
            ),
            "VENV_DIR": get_nested(data, "runtime.development.python.venv", ".venv"),
            "OLLAMA_PROVIDER": get_nested(data, "runtime.local_ai.provider", "ollama"),
            "OLLAMA_EXECUTION": get_nested(
                data, "runtime.local_ai.execution", "docker"
            ),
            "OLLAMA_ENDPOINT": get_nested(
                data, "runtime.local_ai.endpoint", "http://localhost:11434"
            ),
            "OLLAMA_MODEL": get_nested(data, "runtime.local_ai.model", "qwen2.5:7b"),
            "OLLAMA_VOLUME": get_nested(
                data, "runtime.local_ai.persistent_volume", "ollama-data"
            ),
            "OLLAMA_CONTAINER": get_nested(
                data, "docker.containers.ollama.name", "ollama"
            ),
            "OLLAMA_IMAGE": get_nested(
                data, "docker.containers.ollama.image", "ollama/ollama:latest"
            ),
            "OLLAMA_PORT": get_nested(data, "docker.containers.ollama.port", 11434),
            "DOCKER_REQUIRED": get_nested(data, "docker.required", True),
            "DOCKER_WSL_INTEGRATION": get_nested(
                data, "docker.integration.with_wsl", False
            ),
            "WORKSPACE_LOCATION": get_nested(data, "workspace.location", "~/workspace"),
            "EDITOR_PRIMARY": get_nested(data, "editor.primary", "vscode"),
            "EDITOR_MODE": get_nested(data, "editor.mode", "remote-wsl"),
            "SHELL_DEFAULT": get_nested(data, "shell.default", "bash"),
            "POLICY_ENFORCE_WSL": get_nested(data, "policies.enforce_wsl_usage", True),
            "POLICY_PREFER_LINUX_FILESYSTEM_WORKSPACE": get_nested(
                data, "policies.prefer_linux_filesystem_workspace", True
            ),
            "POLICY_KEEP_LLM_RUNTIME_ISOLATED": get_nested(
                data, "policies.keep_llm_runtime_isolated", True
            ),
            "POLICY_FORBID_NATIVE_WINDOWS_EXECUTION_FOR_CLI_AGENTS": get_nested(
                data, "policies.forbid_native_windows_execution_for_cli_agents", True
            ),
            # Stack setup contract (from resolved-environment.yaml)
            "STACK_SETUP_BACKEND": get_nested(data, "setup.backend", ""),
            "STACK_INSTALL_SCRIPT": get_nested(data, "setup.install_script", ""),
            "STACK_CREATE_PROJECT_ENV": get_nested(
                data, "setup.create_project_env", False
            ),
        }

        deps = get_nested(data, "system_dependencies.required", [])
        if isinstance(deps, list):
            mappings["APT_PACKAGES"] = " ".join(str(x) for x in deps)
        else:
            mappings["APT_PACKAGES"] = ""

        optional_deps = get_nested(data, "system_dependencies.optional", [])
        if isinstance(optional_deps, list):
            mappings["APT_OPTIONAL_PACKAGES"] = " ".join(str(x) for x in optional_deps)
        else:
            mappings["APT_OPTIONAL_PACKAGES"] = ""

        editor_extensions = get_nested(data, "editor.extensions", [])
        if isinstance(editor_extensions, list):
            mappings["EDITOR_EXTENSIONS"] = " ".join(str(x) for x in editor_extensions)
        else:
            mappings["EDITOR_EXTENSIONS"] = ""

        cli_tools_required = get_nested(data, "cli_tools.required", [])
        if isinstance(cli_tools_required, list):
            mappings["CLI_TOOLS_REQUIRED"] = " ".join(
                str(x) for x in cli_tools_required
            )
        else:
            mappings["CLI_TOOLS_REQUIRED"] = ""

        validation_checks = get_nested(data, "validation.checks", [])
        if isinstance(validation_checks, list):
            mappings["VALIDATION_CHECKS"] = " ".join(str(x) for x in validation_checks)
        else:
            mappings["VALIDATION_CHECKS"] = ""

        for key, value in mappings.items():
            print(f"export {key}={shell_escape(value)}")
        return

    for key in args.get:
        print(get_nested(data, key, ""))


if __name__ == "__main__":
    main()
