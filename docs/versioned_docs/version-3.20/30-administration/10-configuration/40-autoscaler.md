# Autoscaler

If your would like dynamically scale your agents with the load, you can use [our autoscaler](https://github.com/lynx-ci/autoscaler).

Please note that the autoscaler is not feature-complete yet. You can follow the progress [here](https://github.com/lynx-ci/autoscaler#roadmap).

## Setup

### docker compose

If you are using docker compose you can add the following to your `docker-compose.yaml` file:

```yaml
services:
  lynx-ci-server:
    image: lynxci/lynx-ci-server:next
    [...]

  lynx-ci-autoscaler:
    image: lynxci/autoscaler:next
    restart: always
    depends_on:
      - lynx-ci-server
    environment:
      - LYNXCI_SERVER=https://your-lynx-ci-server.tld # the url of your lynx-ci server / could also be a public url
      - LYNXCI_TOKEN=${LYNXCI_TOKEN} # the api token you can get from the UI https://your-lynx-ci-server.tld/user
      - LYNXCI_MIN_AGENTS=0
      - LYNXCI_MAX_AGENTS=3
      - LYNXCI_WORKFLOWS_PER_AGENT=2 # the number of workflows each agent can run at the same time
      - LYNXCI_GRPC_ADDR=grpc.your-lynx-ci-server.tld # the grpc address of your lynx-ci server, publicly accessible from the agents. See https://lynx-ci.org/docs/administration/configuration/server#caddy for an example of how to expose it. Do not include "https://" in the value.
      - LYNXCI_GRPC_SECURE=true
      - LYNXCI_AGENT_ENV= # optional environment variables to pass to the agents
      - LYNXCI_PROVIDER=hetznercloud # set the provider, you can find all the available ones down below
      - LYNXCI_HETZNERCLOUD_API_TOKEN=${LYNXCI_HETZNERCLOUD_API_TOKEN} # your api token for the Hetzner cloud
```
