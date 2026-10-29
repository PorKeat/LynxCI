# Installation

lynx-ci-cli is available as a pre-built binary, as a DEB or RPM package and as a container image. The [supported platforms](../30-administration/05-installation/05-supported-platforms.md) page lists the operating systems and architectures it is built for. Once it is installed, the [configuration](./20-configuration.md) page explains how to connect it to your server.

## Pre-built binaries

Each [release](https://github.com/PorKeat/LynxCI/releases/latest) contains an archive per platform, named `lynx-ci-cli_<os>_<arch>.tar.gz`. The Windows build is packed as `lynx-ci-cli_windows_amd64.zip` instead. The `checksums.txt` file of the release lists the SHA-256 checksum of every archive.

Download the archive for your platform, verify it and install the binary. This example uses Linux on amd64:

```shell
curl -fLO https://github.com/PorKeat/LynxCI/releases/latest/download/lynx-ci-cli_linux_amd64.tar.gz
curl -fLO https://github.com/PorKeat/LynxCI/releases/latest/download/checksums.txt
sha256sum --ignore-missing -c checksums.txt
tar -xzf lynx-ci-cli_linux_amd64.tar.gz
sudo install -m 755 lynx-ci-cli /usr/local/bin/
```

On macOS, verify the archive with `shasum -a 256 --ignore-missing -c checksums.txt` instead.

To update a binary installed this way, run `lynx-ci-cli update`. It replaces the binary with the one from the latest release, so it needs write access to the file. This does not work on Windows, where you download the new archive yourself.

## Distribution packages

The [distribution packages](../30-administration/05-installation/30-packages.md) include a `lynx-ci-cli` package for `linux/amd64`, which installs the binary to `/usr/local/bin/lynx-ci-cli`. Homebrew and several Linux distributions also package the CLI. They are listed under [community packages](../30-administration/05-installation/30-packages.md#community-packages).

## Container image

The CLI is published as the `lynxci/lynx-ci-cli` [container image](../30-administration/00-general.md#container-images). A container has no keyring to store a token in, so pass the server and token as environment variables. This command takes both from your shell:

```shell
docker run --rm -e LYNXCI_SERVER -e LYNXCI_TOKEN lynxci/lynx-ci-cli:v3 info
```

Pipeline steps using `commands` require a shell, so use an `-alpine` image:

```yaml
steps:
  - name: lint
    image: lynxci/lynx-ci-cli:v3-alpine
    commands:
      - lynx-ci-cli lint .lynx-ci/
```

## Build from source

Run `make build-cli` in a clone of the repository. It writes the binary to `dist/lynx-ci-cli`. The [development docs](../92-development/01-getting-started.md) list the tools you need.
