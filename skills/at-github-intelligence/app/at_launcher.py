#!/usr/bin/env python3
"""Numbered interactive launcher for installed AT skills."""
import os
import pathlib
import subprocess
import sys


def skills_root():
    return pathlib.Path(os.environ.get("AT_SKILLS_HOME", pathlib.Path.home() / ".at-github-intelligence" / "skills"))


def main():
    root = skills_root()
    choices = sorted((p for p in root.iterdir() if p.is_dir() and (p / "SKILL.md").is_file()), key=lambda p: p.name.casefold()) if root.exists() else []
    print("\n  AT  |  GITHUB INTELLIGENCE\n  PROGRAMMER : AMIR TAHERI\n")
    if not choices:
        print(f"No skills found in {root}")
        return 1
    for index, path in enumerate(choices, 1):
        print(f"  {index:>2}. {path.name}")
    print("   0. Exit")
    while True:
        try:
            value = input("\nChoose a skill number: ").strip()
        except (EOFError, KeyboardInterrupt):
            print()
            return 0
        if value == "0":
            return 0
        if value.isdigit() and 1 <= int(value) <= len(choices):
            selected = choices[int(value) - 1]
            print(f"\nSelected: {selected.name}\n{selected / 'SKILL.md'}")
            if os.environ.get("AT_OPEN_SKILL", "1") != "0":
                if sys.platform == "win32":
                    os.startfile(selected / "SKILL.md")
                elif sys.platform == "darwin":
                    subprocess.Popen(["open", str(selected / "SKILL.md")])
                else:
                    opener = "termux-open" if "com.termux" in os.environ.get("PREFIX", "") else "xdg-open"
                    try:
                        subprocess.Popen([opener, str(selected / "SKILL.md")], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                    except FileNotFoundError:
                        pass
            return 0
        print("Enter a listed number or 0.")


if __name__ == "__main__":
    raise SystemExit(main())
