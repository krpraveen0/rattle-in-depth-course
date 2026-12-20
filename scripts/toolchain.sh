#!/usr/bin/env bash
course_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
source "$course_root/scripts/upstream.env"
export RATTLE_REVISION RATTLE_NIGHTLY
export RATTLE_UPSTREAM="$course_root/.lab-work/upstream"
export CARGO_HOME="$course_root/.lab-work/cargo"
export RUSTUP_HOME="$course_root/.lab-work/rustup"
export CARGO_TARGET_DIR="$course_root/.lab-work/target"
export ANTT="$CARGO_TARGET_DIR/release/antt"
export LC_ALL=C.UTF-8
export NO_COLOR=1
export PATH="$CARGO_HOME/bin:$CARGO_TARGET_DIR/release:$PATH"
