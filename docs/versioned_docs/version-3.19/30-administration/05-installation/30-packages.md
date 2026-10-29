# Distribution packages

:::tip
For a full list of operating systems and architectures that LynxCI is built for, including which components are available on each, see [Supported platforms](./05-supported-platforms.md).
:::

## Official packages

- DEB
- RPM

DEB and RPM packages are built for `linux/amd64` and `linux/arm64`. For other architectures, use the binary tarballs or container images linked from the [Supported platforms](./05-supported-platforms.md) page.

The pre-built packages are available on the [GitHub releases](https://github.com/PorKeat/LynxCI/releases/latest) page. The packages can be installed using the package manager of your distribution.

```Shell
RELEASE_VERSION=$(curl -s https://api.github.com/repos/PorKeat/LynxCI/releases/latest | grep -Po '"tag_name":\s"v\K[^"]+')

# Debian/Ubuntu (x86_64)
curl -fLOOO "https://github.com/PorKeat/LynxCI/releases/download/v${RELEASE_VERSION}/lynx-ci-{server,agent,cli}_${RELEASE_VERSION}_amd64.deb"
sudo apt --fix-broken install ./lynx-ci-{server,agent,cli}_${RELEASE_VERSION}_amd64.deb

# CentOS/RHEL (x86_64)
sudo dnf install https://github.com/PorKeat/LynxCI/releases/download/v${RELEASE_VERSION}/lynx-ci-{server,agent,cli}-${RELEASE_VERSION}-1.x86_64.rpm
```

The package installation will create a systemd service file for the LynxCI server and agent along with an example environment file. To configure the server, copy the example environment file `/etc/lynx-ci/lynx-ci-server.env.example` to `/etc/lynx-ci/lynx-ci-server.env` and adjust the values.

```ini title="/usr/local/lib/systemd/system/lynx-ci-server.service"
[Unit]
Description=LynxCI server
Documentation=https://lynx-ci.org/docs/administration/configuration/server
Requires=network.target
After=network.target
ConditionFileNotEmpty=/etc/lynx-ci/lynx-ci-server.env
ConditionPathExists=/etc/lynx-ci/lynx-ci-server.env

[Service]
Type=simple
EnvironmentFile=/etc/lynx-ci/lynx-ci-server.env
User=lynx-ci
Group=lynx-ci
ExecStart=/usr/local/bin/lynx-ci-server
WorkingDirectory=/var/lib/lynx-ci/
StateDirectory=lynx-ci

[Install]
WantedBy=multi-user.target
```

```shell title="/etc/lynx-ci/lynx-ci-server.env"
LYNXCI_OPEN=true
LYNXCI_HOST=${LYNXCI_HOST}
LYNXCI_GITHUB=true
LYNXCI_GITHUB_CLIENT=${LYNXCI_GITHUB_CLIENT}
LYNXCI_GITHUB_SECRET=${LYNXCI_GITHUB_SECRET}
LYNXCI_AGENT_SECRET=${LYNXCI_AGENT_SECRET}
```

After installing the agent, copy the example environment file `/etc/lynx-ci/lynx-ci-agent.env.example` to `/etc/lynx-ci/lynx-ci-agent.env` and adjust the values as well. The agent will automatically register itself with the server.

```ini title="/usr/local/lib/systemd/system/lynx-ci-agent.service"
[Unit]
Description=LynxCI agent
Documentation=https://lynx-ci.org/docs/administration/configuration/agent
Requires=network.target
After=network.target
ConditionFileNotEmpty=/etc/lynx-ci/lynx-ci-agent.env
ConditionPathExists=/etc/lynx-ci/lynx-ci-agent.env

[Service]
Type=simple
EnvironmentFile=/etc/lynx-ci/lynx-ci-agent.env
User=lynx-ci
Group=lynx-ci
ExecStart=/usr/local/bin/lynx-ci-agent
WorkingDirectory=/var/lib/lynx-ci/
StateDirectory=lynx-ci

[Install]
WantedBy=multi-user.target
```

```shell title="/etc/lynx-ci/lynx-ci-agent.env"
LYNXCI_SERVER=localhost:9000
LYNXCI_AGENT_SECRET=${LYNXCI_AGENT_SECRET}
```

## Manual installation from Linux binaries

1. Download the LynxCI server and agent tarballs for your Linux architecture from the [GitHub releases](https://github.com/PorKeat/LynxCI/releases/latest) page.

2. Extract both tarballs and install the `lynx-ci-server` and `lynx-ci-agent` binaries in `/usr/local/bin/`. This example uses Linux ARM64; choose tarballs matching your architecture. Run these commands from the directory containing the downloaded tarballs.

   ```shell
   tar -xzf lynx-ci-server_linux_arm64.tar.gz
   tar -xzf lynx-ci-agent_linux_arm64.tar.gz
   sudo install -m 755 lynx-ci-server lynx-ci-agent /usr/local/bin/
   ```

3. Create the `/etc/lynx-ci` directory and the server and agent environment files using the examples above. Replace the `${...}` placeholders with values for your installation, including the public `LYNXCI_HOST` URL. Set the same `LYNXCI_AGENT_SECRET` value in both files.

   ```shell
   sudo mkdir -p /etc/lynx-ci
   sudoedit /etc/lynx-ci/lynx-ci-server.env
   sudoedit /etc/lynx-ci/lynx-ci-agent.env
   ```

4. Create the `lynx-ci` system user and its working directory.

   ```shell
   sudo useradd --system --user-group --home-dir /var/lib/lynx-ci --create-home --shell /usr/sbin/nologin lynx-ci
   ```

   Save the server and agent systemd unit examples above as `/etc/systemd/system/lynx-ci-server.service` and `/etc/systemd/system/lynx-ci-agent.service`. Then load and start the services:

   ```shell
   sudo systemctl daemon-reload
   sudo systemctl enable --now lynx-ci-server lynx-ci-agent
   ```

5. Check that both services are running:

   ```shell
   systemctl status lynx-ci-server lynx-ci-agent
   ```

   Check the agent logs for connection errors, then confirm that the agent appears in the LynxCI server's agent list:

   ```shell
   journalctl -u lynx-ci-agent -b
   ```

## Community packages

:::info
LynxCI itself is not responsible for creating these packages. Please reach out to the people responsible for packaging LynxCI for the individual distributions.
:::

- [Alpine (Edge)](https://pkgs.alpinelinux.org/packages?name=lynx-ci&branch=edge&repo=&arch=&maintainer=)
- [Arch Linux](https://archlinux.org/packages/?q=lynx-ci)
- [openSUSE](https://software.opensuse.org/package/lynx-ci)
- [YunoHost](https://apps.yunohost.org/app/lynx-ci)
- [Cloudron](https://www.cloudron.io/store/org.lynx-ci_ci.cloudronapp.html)
- [Easypanel](https://easypanel.io/docs/templates/lynxci)
- [Homebrew](https://formulae.brew.sh/formula/lynx-ci-cli) (CLI only)

### NixOS

:::info
This module is not maintained by the LynxCI developers.
If you experience issues please open a bug report in the [nixpkgs repo](https://github.com/NixOS/nixpkgs/issues/new/choose) where the module is maintained.
:::

In theory, the NixOS installation is very similar to the binary installation and supports multiple backends.
In practice, the settings are specified declaratively in the NixOS configuration and no manual steps need to be taken.

<!-- cspell:words Optimisation -->

```nix
{ config
, ...
}:
let
  domain = "lynx-ci.example.org";
in
{
  # This automatically sets up certificates via let's encrypt
  security.acme.defaults.email = "acme@example.com";
  security.acme.acceptTerms = true;

  # Setting up a nginx proxy that handles tls for us
  services.nginx = {
    enable = true;
    openFirewall = true;
    recommendedTlsSettings = true;
    recommendedOptimisation = true;
    recommendedProxySettings = true;
    virtualHosts."${domain}" = {
      enableACME = true;
      forceSSL = true;
      locations."/".proxyPass = "http://localhost:3007";
    };
  };

  services.lynx-ci-server = {
    enable = true;
    environment = {
      LYNXCI_HOST = "https://${domain}";
      LYNXCI_SERVER_ADDR = ":3007";
      LYNXCI_OPEN = "true";
    };
    # You can pass a file with env vars to the system it could look like:
    # LYNXCI_AGENT_SECRET=XXXXXXXXXXXXXXXXXXXXXX
    environmentFile = "/path/to/my/secrets/file";
  };

  # This sets up a lynx-ci agent
  services.lynx-ci-agents.agents."docker" = {
    enable = true;
    # We need this to talk to the podman socket
    extraGroups = [ "podman" ];
    environment = {
      LYNXCI_SERVER = "localhost:9000";
      LYNXCI_MAX_WORKFLOWS = "4";
      DOCKER_HOST = "unix:///run/podman/podman.sock";
      LYNXCI_BACKEND = "docker";
    };
    # Same as with lynx-ci-server
    environmentFile = [ "/var/lib/secrets/lynx-ci.env" ];
  };

  # Here we setup podman and enable dns
  virtualisation.podman = {
    enable = true;
    defaultNetwork.settings = {
      dns_enabled = true;
    };
  };
  # This is needed for podman to be able to talk over dns
  networking.firewall.interfaces."podman0" = {
    allowedUDPPorts = [ 53 ];
    allowedTCPPorts = [ 53 ];
  };
}
```

All configuration options can be found via [NixOS Search](https://search.nixos.org/options?channel=unstable&size=200&sort=relevance&query=lynx-ci). There are also some additional resources on how to utilize LynxCI more effectively with NixOS on the [Awesome LynxCI](/awesome) page, like using the runners nix-store in the pipeline.
