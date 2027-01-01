#!/usr/bin/env bash

configure_module_basic_shell() {
  local _moduled=$DOTFILES_WORKSPACE/modules/basic_shell.d

  link_file "$_moduled/basic_shell_conf_bash_bashrc.sh" "$HOME/.bashrc"
  link_file "$_moduled/basic_shell_conf_bash_bashrc_prepend_path.sh" "$HOME/.bashrc.d/prepend_path.sh"
  link_file "$_moduled/basic_shell_conf_bash_bashrc_set_prompt.sh" "$HOME/.bashrc.d/set_prompt.sh"
  link_file "$_moduled/basic_shell_conf_bash_profile.sh" "$HOME/.bash_profile"
}
