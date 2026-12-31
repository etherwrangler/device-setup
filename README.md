# Device Setup

This Ansible playbook installs software on a new device before I apply my
[dotfiles](https://github.com/etherwrangler/dotfiles) with chezmoi.  It is intended to be kept up
to date as I add required software on the supported operating systems.

This has been tested on macOS, Fedora (latest), Debian 13, and Ubuntu LTS 24.04 and 26.04.  It is
possible that the scripts will work on older and newer releases of Debian and Ubuntu.

## Prerequisites

### macOS

First, make sure that Apple's Command Line Tools are installed.  The fastest way to install it is to
open Terminal by pressing `Command + Space`, typing `Terminal`, then pressing `Return`.  Inside the
terminal run the command `xcode-select --install` and follow any given prompts.  If the tools were
already installed, you will be told so.

Second, install [Homebrew](https://brew.sh).  To install it, run the following in the same Terminal:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Make sure that you follow the steps for adding Homebrew to the path.  For more information see
the [Homebrew](https://brew.sh) website.

Finally in the same terminal window run the following to install just and ansible:

```bash
brew install just ansible
```

### Fedora

Open a terminal and simply run:

```bash
sudo dnf install git just ansible
```

### Debian

Open a terminal and simply run:

```bash
sudo apt update
sudo apt install git just ansible
```

### Ubuntu

On Ubuntu the Universe Repository is also required.

```bash
sudo apt update
sudo apt install -y software-properties-common
sudo add-apt-repository universe
sudo apt install git just ansible
```

## Usage

Clone the repository and run the setup commands below. Use a different checkout directory if you prefer.

```bash
mkdir -p ~/code
git clone https://github.com/etherwrangler/device-setup.git ~/code/device-setup
cd ~/code/device-setup
just req
just run
```

`just req` installs the Ansible Galaxy collections listed in `requirements.yml`.
`just update` fast-forwards the checkout from its upstream branch and then
upgrades the collections in the updated requirements file.

## Optional Linux features

With `just` installed, select optional roles by passing their tags.

```sh
just run
just run kde,libvirt
just run all
```

`just run` runs the base setup. A comma-separated list adds the selected
roles to the base setup. `just run all` adds all roles supported by the host.

- `desktop-apps` installs various desktop applications.
- `kde` installs KDE Plasma, the KRDC remote desktop client, and CUPS printing
  with KDE printer settings.
- `libvirt` installs libvirt and its desktop management tools.

You can also invoke Ansible directly with
`ansible-playbook site.yml -i inventory.yml -K --tags base,kde,libvirt`.

After provisioning, load Homebrew in your current shell so you can run chezmoi.
On Linux, use `eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"`.

## OS Specific Build Notes

### Fedora 25

[Fedora 25 setup instructions](fedora-25.md)

## Licensing

MIT License.

See [LICENSE](https://spdx.org/licenses/MIT.html) to see the full text.
