# Docker Compose

This example [docker-compose](https://docs.docker.com/compose/) setup shows the deployment of a LynxCI instance connected to GitHub (`LYNXCI_GITHUB=true`). If you are using another forge, please change this including the respective secret settings.

Before starting, you will need to register an OAuth App with your forge — see the [forge documentation](https://lynx-ci.org/docs/administration/configuration/forges/overview) for instructions.

It creates persistent volumes for the server and agent config directories. The bundled SQLite DB is stored in `/var/lib/lynx-ci` and is the most important part to be persisted as it holds all users and repository information.

The server uses the default port `8000` and gets exposed to the host here, so LynxCIWO can be accessed through this port on the host or by a reverse proxy sitting in front of it.

```yaml title="docker-compose.yaml"
services:
  lynx-ci-server:
    image: lynxci/lynx-ci-server:v3
    ports:
      - 8000:8000
    volumes:
      - lynx-ci-server-data:/var/lib/lynx-ci/
    environment:
      - LYNXCI_OPEN=true
      - LYNXCI_HOST=${LYNXCI_HOST}
      - LYNXCI_GITHUB=true
      - LYNXCI_GITHUB_CLIENT=${LYNXCI_GITHUB_CLIENT}
      - LYNXCI_GITHUB_SECRET=${LYNXCI_GITHUB_SECRET}
      - LYNXCI_AGENT_SECRET=${LYNXCI_AGENT_SECRET}

  lynx-ci-agent:
    image: lynxci/lynx-ci-agent:v3
    command: agent
    restart: always
    depends_on:
      - lynx-ci-server
    volumes:
      - lynx-ci-agent-config:/etc/lynx-ci
      - /var/run/docker.sock:/var/run/docker.sock
    environment:
      - LYNXCI_SERVER=lynx-ci-server:9000
      - LYNXCI_AGENT_SECRET=${LYNXCI_AGENT_SECRET}

volumes:
  lynx-ci-server-data:
  lynx-ci-agent-config:
```

LynxCI must know its own address. You must therefore specify the public address in the format `<scheme>://<hostname>`. Please omit any trailing slashes:

```diff title="docker-compose.yaml"
 services:
   lynx-ci-server:
     [...]
     environment:
       - [...]
+      - LYNXCI_HOST=${LYNXCI_HOST}
```

It is also possible to customize the ports used. LynxCI uses a separate port for gRPC and for HTTP. The agent makes gRPC calls and connects to the gRPC port. They can be configured with `*_ADDR` variables:

```diff title="docker-compose.yaml"
 services:
   lynx-ci-server:
     [...]
     environment:
       - [...]
+      - LYNXCI_GRPC_ADDR=${LYNXCI_GRPC_ADDR}
+      - LYNXCI_SERVER_ADDR=${LYNXCI_HTTP_ADDR}
```

If the agents establish a connection via the Internet, TLS encryption should be activated for gRPC. The agent must then be configured properly:

```diff title="docker-compose.yaml"
 services:
   lynx-ci-agent:
     [...]
     environment:
       - [...]
+      - LYNXCI_GRPC_SECURE=true # defaults to false
+      - LYNXCI_GRPC_SKIP_VERIFY=false # default
```

As agents execute pipeline steps as Docker containers, they require access to the Docker daemon of the host machine:

```diff title="docker-compose.yaml"
 services:
   [...]
   lynx-ci-agent:
     [...]
+    volumes:
+      - /var/run/docker.sock:/var/run/docker.sock
```

Agents require the server address for communication between agents and servers. The agent connects to the gRPC port of the server:

```diff title="docker-compose.yaml"
 services:
   lynx-ci-agent:
     [...]
     environment:
+      - LYNXCI_SERVER=lynx-ci-server:9000
```

The server and the agents use a shared secret to authenticate the communication. This should be a random string, which you should keep secret. You can create such a string with `openssl rand -hex 32`:

```diff title="docker-compose.yaml"
 services:
   lynx-ci-server:
     [...]
     environment:
       - [...]
+      - LYNXCI_AGENT_SECRET=${LYNXCI_AGENT_SECRET}
   lynx-ci-agent:
     [...]
     environment:
       - [...]
+      - LYNXCI_AGENT_SECRET=${LYNXCI_AGENT_SECRET}
```

## Handling sensitive data

There are several options for handling sensitive data in `docker compose` or `docker swarm` configurations:

For Docker Compose, you can use an `.env` file next to your compose configuration to store the secrets outside the compose file. Although this separates the configuration from the secrets, it is still not very secure.

Alternatively, you can also use `docker-secrets`. As it can be difficult to use `docker-secrets` for environment variables, LynxCI allows reading sensitive data from files by providing a `*_FILE` option for all sensitive configuration variables. LynxCI will then attempt to read the value directly from this file. Note that the original environment variable will overwrite the value read from the file if it is specified at the same time.

```diff title="docker-compose.yaml"
 services:
   lynx-ci-server:
     [...]
     environment:
       - [...]
+      - LYNXCI_AGENT_SECRET_FILE=/run/secrets/lynx-ci-agent-secret
+    secrets:
+      - lynx-ci-agent-secret
+
+ secrets:
+   lynx-ci-agent-secret:
+     external: true
```

To store values in a docker secret you can use the following command:

```bash
echo "my_agent_secret_key" | docker secret create lynx-ci-agent-secret -
```

## SELinux Considerations

If you're running LynxCI on a system with SELinux enabled (RHEL, CentOS, Fedora, etc.), you may need to add the `:z` or `:Z` option to volume mounts. For the Docker socket volume:

```yaml
volumes:
  - /var/run/docker.sock:/var/run/docker.sock:z
```

For more details and other SELinux-related solutions, see the [Troubleshooting](../../20-usage/100-troubleshooting.md#selinux-issues) page.
