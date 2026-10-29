# Website

This website is built using [Docusaurus 3](https://docusaurus.io/), a modern static website generator.

## Installation

```bash
pnpm install
```

## Local Development

```bash
pnpm start
```

This command starts a local development server and opens up a browser window. Most changes are reflected live without having to restart the server.

## Build

```bash
pnpm build
```

This command generates static content into the `build` directory and can be served using any static contents hosting service.

## Deployment

Deployment happen via [CI](https://github.com/PorKeat/LynxCI/blob/d59fdb4602bfdd0d00078716ba61b05c02cbd1af/.lynx-ci/docs.yml#L8-L30) to [lynx-ci.org](https://lynx-ci.org).

To manually build the website and push it exec:

```sh
GIT_USER=lynx-ci-bot USE_SSH=true DEPLOYMENT_BRANCH=main pnpm deploy
```
