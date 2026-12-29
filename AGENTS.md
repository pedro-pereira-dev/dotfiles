# General

- leave git operations (stage, commit, push) to the user
- make the smallest change that achieves the request
- keep the project building and running after every change
- prefer upstream defaults and tool conventions over custom values, and let tools allocate values instead of hardcoding them
- keep environment specific values (ips, domains, id ranges) as host variables instead of hardcoding them
- use powers of two for tunable numeric values (timeouts, limits, sizes)

# Style

- write flat configurations: dotted keys instead of nested blocks, lowercase kebab-case names, alphabetized keys
- prefer simple explicit code, one command per line, over loops, arrays or generated logic
- avoid comments; when needed, explain why rather than what, using bare section names (e.g. `# sshd`) and third person verbs (e.g. `# installs git`)

# Naming

- use snake_case for files and directories, keeping hostnames verbatim
- use full tool names (e.g. `neovim`) and the file's real format extension (e.g. `.rb`, `.ini`), unless a tool requires a specific name
- name repository scripts `dots_<cmd|lib>_<name>.sh`, except the `dots` entrypoint
- name system files `<scope>_<conf|script>_<tool>[_<detail>].<ext>`, where scope is `shared` (under `hosts/shared.d/`) or the hostname (under `hosts/<hostname>.d/`)
- define hosts as `hosts/<hostname>.sh`

# Files

- link files with `link_file --root`, but copy with `install` when the consumer cannot read the user home

# Containers

- run rootful podman quadlets with `UserNS=auto`, one pod per service, units and containers named `<pod>-<app>`
- store data in host directories under `/data/podman/<pod>/` mounted with `:U`, not named volumes
- group quadlet fields by purpose instead of alphabetizing: identity, volumes, environment, auto update, privileges, execution and limits

# Security

- treat anything internet facing as hostile: drop capabilities, use read-only and `noexec` mounts, set resource and per source limits, and restrict inbound and outbound traffic
