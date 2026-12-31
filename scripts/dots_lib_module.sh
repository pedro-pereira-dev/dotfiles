#!/usr/bin/env bash

sync_module() {
  source "$DOTS_ROOT/modules/shared_module_$1.sh"
  "sync_module_$1" "${@:2}"
}
