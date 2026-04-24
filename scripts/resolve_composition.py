#!/usr/bin/env python3
"""
resolve_composition.py

Resuelve una composition declarativa y genera un `resolved-environment.yaml`
persistente para ser consumido por `setup.sh`.

Responsabilidad:
- cargar una composition
- delegar la resolución en `lib.composition`
- volcar el resultado a disco

No implementa lógica de composición directamente.

Uso:
    python3 scripts/resolve_composition.py \
        --repo-root . \
        --composition compositions/examples/document-intelligence-local.yaml \
        --output .generated/resolved-environment.yaml

Opciones:
    --repo-root
        Ruta raíz del repositorio. Se usa para resolver profiles, contexts,
        environments, stacks y policies.

    --composition
        Ruta al fichero `composition.yaml` de entrada.

    --output
        Ruta del fichero `resolved-environment.yaml` de salida.
"""

from __future__ import annotations

import argparse
from pathlib import Path

from lib.composition import build_resolved_environment, dump_yaml


def main() -> None:
    """Punto de entrada principal del resolvedor de composiciones."""
    parser = argparse.ArgumentParser()
    parser.add_argument("--repo-root", required=True)
    parser.add_argument("--composition", required=True)
    parser.add_argument("--output", required=True)
    args = parser.parse_args()

    repo_root = Path(args.repo_root).resolve()
    composition_path = Path(args.composition).resolve()
    output_path = Path(args.output).resolve()

    resolved = build_resolved_environment(repo_root, composition_path)
    dump_yaml(output_path, resolved)

    print(output_path)


if __name__ == "__main__":
    main()
