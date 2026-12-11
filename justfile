set shell := ["bash", "-euo", "pipefail", "-c"]

flake  := justfile_directory()
config := env("NIXOS_CONFIG", env("HOME") / "Proyectos/GitHub/nixos-config")

export NIXPKGS_ALLOW_UNFREE := "1"

# Lista las tareas disponibles
default:
    @just --list

# Compila todos los temas del flake
build:
    nix build .#default --impure

# Compila solo el tema definitivo
build-definitivo:
    nix build .#definitivo --impure

# Commitea los cambios con fecha y hora (solo si cambió algo)
commit:
    #!/usr/bin/env bash
    set -euo pipefail
    cd "{{flake}}"
    if [[ -z "$(git status --porcelain)" ]]; then
        echo "Sin cambios; no se commitea"
        exit 0
    fi
    git add -A
    git commit -m "$(date +'%a %d %b %Y %H:%M')"

# Re-fija el input iconos en nixos-config
update-flake:
    #!/usr/bin/env bash
    set -euo pipefail
    if [[ -n "$(git -C "{{flake}}" status --porcelain)" ]]; then
        echo "iconos tiene cambios sin commitear; commitea antes." >&2
        exit 1
    fi
    if [[ ! -d "{{config}}/.git" ]]; then
        echo "No existe nixos-config en {{config}} (define NIXOS_CONFIG)" >&2
        exit 1
    fi
    nix flake update iconos --flake "{{config}}"

# Commit + re-fijar el flake (luego tú: `rebuild`)
bump: commit update-flake
