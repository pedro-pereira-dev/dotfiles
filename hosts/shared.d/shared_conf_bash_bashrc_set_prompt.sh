#!/usr/bin/env bash

_set_prompt() {
  # Fast robbyrussell-style Bash prompt
  local exit_code=$?
  local started=${__robbyrussell_started:-$SECONDS}
  local elapsed=$((SECONDS - started))

  # Colors (wrapped in \[ \] so Bash calculates line wrapping accurately)
  local green='\[\e[1;32m\]'
  local red='\[\e[1;31m\]'
  local cyan='\[\e[1;36m\]'
  local blue='\[\e[1;34m\]'
  local yellow='\[\e[0;33m\]'
  local reset='\[\e[0m\]'

  # Arrow changes color based on last command exit status
  local arrow="${green}➜${reset}"
  if [[ $exit_code -ne 0 ]]; then
    arrow="${red}➜${reset}"
  fi

  local duration=''
  if [[ $elapsed -gt 2 ]]; then
    duration=" ${yellow}(${elapsed}s)${reset}"
  fi

  # Git branch & dirty status (only runs if inside a git work tree)
  local git_info=''
  local branch
  if branch=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null); then
    local dirty=''
    # --porcelain is fast; add --ignore-submodules=dirty if working in huge repos
    if [[ -n $(git status --porcelain --ignore-submodules=dirty 2>/dev/null) ]]; then
      dirty=" ${yellow}✗${reset}"
    fi
    git_info=" ${blue}git:(${red}${branch}${blue})${reset}${dirty}"
  fi

  __robbyrussell_started=$SECONDS
  PS1="${arrow}  ${cyan}\w${reset}${git_info}${duration} "
}
