#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/upstream.env

if [[ "$(uname -s)/$(uname -m)" != Linux/x86_64 ]]; then
    printf '%s\n' 'This course uses x86-64 Linux. Open the repository in Codespaces.' >&2
    exit 2
fi

mkdir -p .lab-work
exec 9>.lab-work/setup.lock
flock 9
source scripts/toolchain.sh

if [[ ! -f "$RATTLE_UPSTREAM/AGENTS.md" ]]; then
    staging=$(mktemp -d "$PWD/.lab-work/setup.XXXXXX")
    trap 'rm -rf -- "$staging"' EXIT
    archive="$staging/rattle.tar.gz"
    curl --fail --silent --show-error --location --retry 3 \
        "https://codeload.github.com/anthropics/rattle/tar.gz/$RATTLE_REVISION" -o "$archive"
    printf '%s  %s\n' "$RATTLE_TARBALL_SHA256" "$archive" | sha256sum --check --status
    tar -xzf "$archive" -C "$staging"
    mv "$staging/rattle-$RATTLE_REVISION" "$RATTLE_UPSTREAM"
fi

if [[ ! -x "$CARGO_HOME/bin/rustup" ]]; then
    installer_dir=$(mktemp -d "$PWD/.lab-work/installer.XXXXXX")
    rustup_init="$installer_dir/rustup-init"
    if ! curl --fail --silent --show-error --location --retry 3 \
        "https://static.rust-lang.org/rustup/archive/$RATTLE_RUSTUP_VERSION/x86_64-unknown-linux-gnu/rustup-init" \
        -o "$rustup_init"; then
        rm -rf -- "$installer_dir"
        exit 1
    fi
    if ! printf '%s  %s\n' "$RATTLE_RUSTUP_SHA256" "$rustup_init" | sha256sum --check --status; then
        rm -rf -- "$installer_dir"
        printf '%s\n' 'Rustup installer checksum mismatch.' >&2
        exit 1
    fi
    chmod 700 "$rustup_init"
    "$rustup_init" -y --no-modify-path --default-toolchain none
    rm -rf -- "$installer_dir"
fi

if [[ ! -x "$ANTT" ]]; then
    (
        cd "$RATTLE_UPSTREAM/antt"
        rustup toolchain install "$RATTLE_NIGHTLY" --profile minimal
        cargo +"$RATTLE_NIGHTLY" build --locked --release --package antt \
            --jobs 3 --config profile.release.lto=false --config profile.release.codegen-units=16
    )
fi
printf 'Upstream source ready at revision %s\n' "$RATTLE_REVISION"
rustc +"$RATTLE_NIGHTLY" --version
