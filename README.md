![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/kubeconform-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/kubeconform-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/kubeconform-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/kubeconform-debian)

<h1>
   <p align="center">
     <a href="https://github.com/yannh/kubeconform"><img src="https://github.com/dariogriffo/kubeconform-debian/blob/main/kubeconform-logo.png" alt="kubeconform Logo" width="320" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/kubeconform-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>kubeconform for Debian
   </p>
</h1>
<p align="center">
 A fast Kubernetes manifests validator, with support for Custom Resources.
</p>

# kubeconform for Debian

This repository contains build scripts to produce the _unofficial_ Debian and Ubuntu
packages (.deb) for [kubeconform](https://github.com/yannh/kubeconform) hosted at
[deb.griffo.io](https://deb.griffo.io)

The package and the command are both called `kubeconform`.

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid (unstable)
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64)
- arm64 (aarch64)
- armhf (32-bit ARM, hard float)
- armel (32-bit ARM, soft float; needs an ARMv6 or newer CPU with VFP)

Upstream publishes Linux binaries for amd64, arm64 and ARMv6 only. The ARMv6
build serves both armhf and armel; it does not run on ARMv5 boards. There are
no i386, ppc64el, s390x or riscv64 packages.

The package contains the statically linked `kubeconform` binary (Go, no
runtime dependencies), so one `.deb` per architecture installs on every suite
above. kubeconform downloads Kubernetes JSON schemas over HTTPS when it runs,
unless you point `-schema-location` at local schemas.

This is an unofficial community project to provide a package that's easy to
install on Debian and Ubuntu. If you're looking for the kubeconform source code, see
[kubeconform](https://github.com/yannh/kubeconform).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-kubeconform-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-kubeconform-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/kubeconform-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y kubeconform
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/kubeconform-debian/releases) page.
2. Install the downloaded .deb package.

```sh
sudo dpkg -i <filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <kubeconform_version> <build_version> <architecture>
# Example: ./build.sh 0.8.0 1 arm64
```

### Build for all architectures
```sh
./build.sh <kubeconform_version> <build_version> all
# Example: ./build.sh 0.8.0 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, armhf, armel)

## Disclaimer

- This repo is not open for issues related to kubeconform. This repo is only for _unofficial_ Debian packaging.
