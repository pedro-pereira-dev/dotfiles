#!/usr/bin/env bash

configure_module() {
  source "$DOTS_ROOT/modules/shared_module_$1.sh" &&
    "configure_module_$1" "${@:2}"
}

setup_module() {
  source "$DOTS_ROOT/modules/shared_module_$1.sh" &&
    "setup_module_$1" "${@:2}"
}
