# Host Variables & Machine Profiles (`host_vars/`)

Launchpad supports multi-Macbook configuration management using profile files placed in `host_vars/`.

## Resolution Order

When you run `./bootstrap.sh` or `ansible-playbook -i inventory main.yml`, Launchpad looks for profile variables in the following order (stopping at the first file found):

1. `host_vars/{{ profile }}.yml` (if specified via `-e profile=<name>` or `LAUNCHPAD_PROFILE=<name>`)
2. `host_vars/{{ ansible_facts['hostname'] }}.yml` (matches system hostname automatically)
3. `host_vars/default.yml` (fallback for all machines)

## Creating a Profile

Create a profile file in `host_vars/`:

```bash
# Work machine profile
touch host_vars/work.yml

# Or hostname-based auto-detected profile
touch host_vars/$(hostname -s).yml
```

## Feature Toggles

All modules are disabled by default. Opt into only the tools needed for a machine:

You can selectively disable or enable modules in your profile:

```yaml
enable_k8s: false
enable_aws: true
enable_containers: true
```

## Overriding Tool Configurations

Override any list or dictionary defined in `vars/*.yml`:

```yaml
gui_casks:
  - sublime-text
  - font-jetbrains-mono-nerd-font
  - slack
  - zoom

fish_environment_vars:
  EDITOR: "code"
  VISUAL: "code"
```

## SSH Keys & Config

Enable the SSH module to create `~/.ssh` (mode `0700`), generate keys, and template `~/.ssh/config` (the previous file is backed up). Existing keys are never overwritten.

```yaml
enable_ssh: true

ssh_keys:
  - name: id_ed25519_github
    type: ed25519
    comment: "me@example.com"
    # passphrase: "{{ lookup('env', 'SSH_KEY_PASSPHRASE') }}"
  - name: id_rsa_work
    type: rsa
    size: 4096

# Keep includes added by other tools, e.g. OrbStack
ssh_config_includes:
  - ~/.orbstack/ssh/config

ssh_config_hosts:
  - host: github.com
    options:
      HostName: github.com
      User: git
      IdentityFile: ~/.ssh/id_ed25519_github
      IdentitiesOnly: true

# Override the "Host *" defaults, or set ssh_manage_config: false to leave ~/.ssh/config alone
ssh_config_global:
  AddKeysToAgent: true
  UseKeychain: true
```

## Git Directory Profiles (`includeIf`)

Enable the Git module to manage `~/.gitconfig` (preserving unmanaged sections such as `gh` credential helpers) and automatically switch `user.name`, `user.email`, and `core.sshCommand` per workspace directory:

```yaml
enable_git: true

git_user_name: "mitul01"
git_user_email: "mitultandon@gmail.com"

git_profiles:
  - name: personal
    gitdir: "~/code/personal/"
    user_name: "mitul01"
    user_email: "mitultandon@gmail.com"
    ssh_key: "~/.ssh/id_ed25519_personal"
  - name: work
    gitdir: "~/code/work/"
    user_name: "First Last"
    user_email: "you@company.com"
    ssh_key: "~/.ssh/id_ed25519_work"
```
