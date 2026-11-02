# LynxCI

<p align="center">
  <a href="https://github.com/PorKeat/LynxCI">
    <img alt="LynxCI" src="docs/static/img/logo.png" width="180" />
  </a>
</p>

<p align="center">
  A fast, self-hosted CI/CD engine with a workspace built for humans.
</p>

<p align="center">
  <a href="LICENSE"><img alt="License: Apache-2.0" src="https://img.shields.io/badge/license-Apache%202.0-blue.svg" /></a>
  <img alt="Go 1.27" src="https://img.shields.io/badge/Go-1.27-00ADD8?logo=go&logoColor=white" />
  <img alt="Node.js 24" src="https://img.shields.io/badge/Node.js-24-339933?logo=node.js&logoColor=white" />
  <img alt="Vue 3" src="https://img.shields.io/badge/Vue-3-4FC08D?logo=vue.js&logoColor=white" />
</p>

<p align="center">
  <img src="docs/lynx-ci.png" alt="LynxCI repository dashboard in light mode" width="100%" />
</p>

LynxCI is a self-hosted continuous integration and delivery server for building, testing, and deploying software on your own infrastructure. It is a fork of [Woodpecker CI](https://woodpecker-ci.org) with a reworked workspace UI and the same Apache-2.0 licensing model.

## Highlights

- **Workspace-first interface**: a repository switcher with pinned and recent repos, a command palette, and a responsive mobile drawer.
- **Repository cockpit**: build health, success rate, recent run status, and pipeline history at a glance.
- **Pipeline views**: list, execution flow, and timeline views for every run.
- **Live logs**: resizable log panel with search, auto-scroll, and jump-to-error.
- **Admin control center**: queue, agent fleet, users, organizations, repositories, and forge integrations.
- **Themes**: light and dark mode plus compact density and focus mode.
- **Multiple forges**: GitHub, GitLab, Gitea, Forgejo, Bitbucket, and Bitbucket Data Center.
- **Self-hosted by default**: a server and agent architecture with SQLite as the default database and Docker-based pipeline execution.

## Supported forges

LynxCI can connect to:

- GitHub
- GitLab
- Gitea
- Forgejo
- Bitbucket
- Bitbucket Data Center

An administrator configures forge connections in **Admin Settings → Forges**. Repositories can then be enabled from **Add repository**.

## Quick start

The [installation guide](https://lynx-ci.org/docs/administration/general) covers binary and container deployments. LynxCI runs as a server plus one or more agents and serves the web UI on port `8000` by default.

From source:

```bash
git clone https://github.com/PorKeat/LynxCI.git
cd LynxCI
make build
```

`make build` builds the Vue frontend and the server, agent, and CLI into `dist/`. Configure the server and agent following the [administration documentation](https://lynx-ci.org/docs/administration/general), then start them:

```bash
./dist/lynx-ci-server
./dist/lynx-ci-agent
```

## Development

Requirements:

- Go 1.27+
- Node.js 24+ with pnpm 12+ (`corepack enable`)
- Docker for running pipeline containers

Start the whole stack locally with one command:

```bash
make run   # install dependencies, generate local secrets, start server + UI
```

Open <http://localhost:8000>. `make run` creates `.env` from `.env.example` when
it is missing, generates the agent and gRPC secrets, then starts the server and
the Vite dev server; the server proxies the UI to Vite. The agent starts as well
when Docker is running.

Other useful commands:

```bash
make dev       # start the stack without re-running setup
make doctor    # check toolchain, ports, and .env
make build     # frontend, server, agent, and CLI into dist/
make test      # Go test suites
make test-ui   # lint, format check, typecheck, and frontend tests
make help      # list every target
```

The documentation site lives in [`docs/`](docs/) and is built with Docusaurus.

## Project layout

| Path      | Purpose                                             |
| --------- | --------------------------------------------------- |
| `cmd/`    | Server, agent, and CLI entrypoints                  |
| `server/` | API, pipeline engine, forge integrations, and store |
| `agent/`  | Pipeline execution runtime                          |
| `web/`    | Vue 3 + Vite web interface                          |
| `docs/`   | Docusaurus documentation                            |

## Contributing

Issues and pull requests are welcome at [github.com/PorKeat/LynxCI](https://github.com/PorKeat/LynxCI). Please keep upstream attribution notices intact when modifying the project.

## License

LynxCI code is licensed under the [Apache License 2.0](LICENSE). Documentation in [`docs/`](docs/) is licensed under [CC BY-SA 4.0](docs/LICENSE).

LynxCI is an independent fork of [Woodpecker CI](https://github.com/woodpecker-ci/woodpecker), which began as a fork of Drone 0.8. Upstream copyright notices are retained in [NOTICE](NOTICE). LynxCI is not affiliated with or endorsed by Woodpecker CI, Drone.IO, or their maintainers.
