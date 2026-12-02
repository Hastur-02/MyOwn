#!/usr/bin/env python3
"""Regenerate the seven web editions from the course manuscripts in source/."""

from pathlib import Path

from adapters import compiler, lectures, operating_systems, quantitative


def main():
    repo = Path(__file__).resolve().parent
    for adapter in (compiler, lectures, operating_systems, quantitative):
        adapter.convert_all(repo)


if __name__ == "__main__":
    main()
