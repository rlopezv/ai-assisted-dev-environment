#!/usr/bin/env python3
from __future__ import annotations

import argparse
from pathlib import Path

from lib.composition import build_resolved_environment, dump_yaml


def main() -> None:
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
