# General

- leave git operations (stage, commit, push) to the user
- make the smallest change that achieves the request
- keep the project building and running after every change
- prefer upstream defaults and tool conventions over custom values
- keep environment specific values as variables instead of hardcoding them

# Style

- write flat, alphabetized configurations with lowercase kebab-case names
- prefer simple explicit code over loops or generated logic
- avoid comments; when needed, explain why rather than what

# Naming

- use snake_case for files and directories
- use full tool names and the file's real format extension
- follow the naming patterns of existing scripts, system files and hosts

# Containers

- run containers with least privilege, one pod per service
- store data in host directories instead of named volumes
- generate secrets on the host, never committing them
- publish ports only on the proxy
- log to stdout

# Security

- treat anything internet facing as hostile: drop privileges, set limits and restrict traffic
- fail closed: deny unless access is explicitly allowed
- expose services only through the proxy, behind authentication unless they are meant to be public

# Validation

- validate changes on the target, checking services, logs and endpoints
- test the denied cases too, not only the allowed ones
- inspect existing data before any destructive action and report what was removed
- clean up temporary resources created while testing
