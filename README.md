# Device Setup

This Ansible playbook installs software on a new device before I apply my
[dotfiles](https://github.com/etherwrangler/dotfiles) with chezmoi.

## Provisioning a device

### Simple Install

This method is supported on Debian, Ubuntu, Fedora, and macOS.  It can be run on a fresh install (minimal) and will install Git, Ansible, and on macOS, Homebrew.  It also enables the Ubuntu Universe Repository.

From your home directory download and run the script with either `curl` or `wget`.

```sh
curl -fsSL https://raw.githubusercontent.com/etherwrangler/device-setup/main/bootstrap.sh -o bootstrap.sh &&
    bash bootstrap.sh &&
    cd ~/code/device-setup
```

```sh
wget -O bootstrap.sh https://raw.githubusercontent.com/etherwrangler/device-setup/main/bootstrap.sh &&
    bash bootstrap.sh &&
    cd ~/code/device-setup
```

On a fresh Mac, finish the Command Line Tools installation if a dialog opens,
then rerun the same downloaded script. If your current shell needs Homebrew on
its PATH, run the `shellenv` command printed by the script.

The script clones the repo into `~/code/device-setup` or reuses the checkout
there. It removes the downloaded copy when setup succeeds. You can also run
`bash bootstrap.sh` from an existing clone. The copy tracked by Git stays in
the checkout.

The final `cd` moves your terminal into the checkout. To provision the device, run the playbook from there.

```sh
ansible-playbook site.yml -K
```

### Optional Linux features

Copy `vars/role_default.yml` to `vars/role_local.yml` and set the variables
for the features you want to `true`. The playbook loads the local file when
present and falls back to the defaults file otherwise. Git ignores the local
file. Any omitted feature defaults to `false`.

```sh
cp vars/role_default.yml vars/role_local.yml
```

- `device_setup_desktop_apps` installs various desktop applications.
- `device_setup_kde` installs KDE Plasma, the KRDC remote desktop client, and
  CUPS printing with KDE printer settings.
- `device_setup_libvirt` installs libvirt and its desktop management tools.

After provisioning, load Homebrew in your current shell so you can run chezmoi.
On Linux, use `eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"`.

## OS Specific Build Notes

### Fedora 25

[Fedora 25 setup instructions](fedora-25.md)

## Licensing

MIT License.

See [LICENSE](https://spdx.org/licenses/MIT.html) to see the full text.
