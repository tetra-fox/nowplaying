default:
    @just --list

test:
    cargo test

lint:
    cargo fmt --all --check
    cargo clippy --all-targets -- -D warnings

# the package and the NixOS module as a nix user gets them
flake-check:
    nix flake check -L
    nix build --no-link -L .#default

# the gate for every push; ci.yml runs it
ci: lint test flake-check
