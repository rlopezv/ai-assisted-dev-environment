#!/usr/bin/env python3
from __future__ import annotations

import argparse
from pathlib import Path
from typing import Any

import yaml


def load_yaml(path: Path) -> dict[str, Any]:
    with path.open("r", encoding="utf-8") as f:
        data = yaml.safe_load(f) or {}
    if not isinstance(data, dict):
        raise ValueError("environment.yaml must contain a YAML object")
    return data


def get_nested(data: dict[str, Any], dotted: str, default: Any = "") -> Any:
    current: Any = data
    for part in dotted.split("."):
        if not isinstance(current, dict) or part not in current:
            return default
        current = current[part]
    return current


def shell_escape(value: Any) -> str:
    text = str(value)
    return "'" + text.replace("'", "'\"'\"'") + "'"


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--file", required=True)
    parser.add_argument("--get", action="append", default=[])
    parser.add_argument("--export", action="store_true")
    args = parser.parse_args()

    data = load_yaml(Path(args.file))

    if args.export:
        mappings = {
            "ENV_ID": get_nested(data, "id"),
            "ENV_DISPLAY_NAME": get_nested(data, "display_name"),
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
            "WORKSPACE_LOCATION": get_nested(data, "workspace.location", "~/workspace"),
            "EDITOR_PRIMARY": get_nested(data, "editor.primary", "vscode"),
            "EDITOR_MODE": get_nested(data, "editor.mode", "remote-wsl"),
            "POLICY_ENFORCE_WSL": get_nested(data, "policies.enforce_wsl_usage", True),
            "POLICY_KEEP_LLM_RUNTIME_ISOLATED": get_nested(
                data, "policies.keep_llm_runtime_isolated", True
            ),
        }

        deps = get_nested(data, "system_dependencies.required", [])
        if isinstance(deps, list):
            mappings["APT_PACKAGES"] = " ".join(str(x) for x in deps)
        else:
            mappings["APT_PACKAGES"] = ""

        editor_extensions = get_nested(data, "editor.extensions", [])
        if isinstance(editor_extensions, list):
            mappings["EDITOR_EXTENSIONS"] = " ".join(str(x) for x in editor_extensions)
        else:
            mappings["EDITOR_EXTENSIONS"] = ""

        for key, value in mappings.items():
            print(f"export {key}={shell_escape(value)}")
        return

    for key in args.get:
        print(get_nested(data, key, ""))


if __name__ == "__main__":
    main()
