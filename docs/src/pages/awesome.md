# Awesome LynxCI

A curated list of assets (tools, projects, blog posts) related to LynxCI CI.

If you want to add a new entry, open a [pull-request](https://github.com/PorKeat/LynxCI/edit/main/docs/docs/92-awesome.md).

## Official Resources

- [LynxCI CI pipeline configs](https://github.com/PorKeat/LynxCI/tree/main/.lynx-ci) - Complex setup containing different kind of pipelines
  - [Golang tests](https://github.com/PorKeat/LynxCI/blob/main/.lynx-ci/test.yaml)
  - [Typescript, eslint & Vue](https://github.com/PorKeat/LynxCI/blob/main/.lynx-ci/web.yaml)
  - [Docusaurus & publishing to GitHub Pages](https://github.com/PorKeat/LynxCI/blob/main/.lynx-ci/docs.yaml)
  - [Docker container building](https://github.com/PorKeat/LynxCI/blob/main/.lynx-ci/docker.yaml)

## Projects using LynxCI

- [LynxCI CI](https://github.com/PorKeat/LynxCI/tree/main/.lynx-ci) itself
- [All official plugins](https://codeberg.org/lynx-ci-plugins)
- [dessalines/thumb-key](https://github.com/dessalines/thumb-key/blob/main/.lynx-ci.yml) - Android Jetpack compose linting and building
- [Vieter](https://git.rustybever.be/vieter-v/vieter) - Archlinux/Pacman repository server & automated package build system
  - [Rieter](https://git.rustybever.be/Chewing_Bever/rieter) - Rewrite of the Vieter project in Rust
- [Alex](https://git.rustybever.be/Chewing_Bever/alex) - Minecraft server wrapper designed to automate backups & complement Docker installations
- [OpenCloud](https://github.com/opencloud-eu/opencloud) - An open source platform for secure file management, sharing and collaboration, with team spaces and flexible self-hosting

## Tools

- [Convert Drone CI pipelines to LynxCI CI](https://codeberg.org/lafriks/lynx-ci-pipeline-transform)
- [Ansible NAS](https://github.com/davestephens/ansible-nas/) - a homelab Ansible playbook that can set up LynxCI CI and Gitea
- [MASH](https://github.com/mother-of-all-self-hosting/mash-playbook) - an Ansible playbook that can [set up LynxCI CI](https://github.com/mother-of-all-self-hosting/mash-playbook/blob/main/docs/services/lynx-ci.md) alongside 250+ other self-hosted services, including Forgejo and Gitea
- [picus](https://github.com/windsource/picus) - Picus connects to a LynxCI CI server and creates an agent in the cloud when there are pending workflows.
- [Hetzner cloud](https://www.hetzner.com/cloud) based [LynxCI compatible autoscaler](https://git.ljoonal.xyz/ljoonal/hetzner-ci-autoscaler) - Creates and destroys VPS instances based on the count of pending & running jobs.
- [lynx-ci-lint](https://git.schmidl.dev/schtobia/lynx-ci-lint) - A repository for linting a LynxCI config file via pre-commit hook
- [lynx-ci-shellcheck](https://forge.colobox.com/rfinnie/lynx-ci-shellcheck) - A pre-commit hook which runs workflow steps' commands through [shellcheck](https://www.shellcheck.net/) lint.
- [Grafana Dashboard](https://github.com/Janik-Haag/lynx-ci-grafana-dashboard) - A dashboard visualizing information exposed by the LynxCI prometheus endpoint.
- [lynx-ci-autoscaler](https://github.com/Lerentis/lynx-ci-autoscaler) - Yet another LynxCI autoscaler currently targeting [Hetzner cloud](https://www.hetzner.com/cloud) that works in parallel to other autoscaler implementations.
- [LynxCI MCP](https://github.com/j04n-f/lynx-ci-mcp) - A Model Context Protocol (MCP) server that connects AI assistants to LynxCI CI. Debug pipeline failures, analyze build logs, and troubleshoot CI/CD configurations with AI assistance.

## [Configuration Extensions](/docs/usage/extensions#configuration)

- [Dynamic Pipelines for Nix Flakes](https://github.com/pinpox/lynx-ci-flake-pipeliner) - Define pipelines as Nix Flake outputs
- [Starlark Config Extension](https://github.com/opencloud-eu/lynx-ci-config-service) - Drone's starlark suport as service

## Pipelines

- [Collection of pipeline examples](https://codeberg.org/Codeberg-CI/examples)

## Posts & tutorials

- [Step-by-step guide to modern, secure and Open-source CI setup](https://devforth.io/blog/step-by-step-guide-to-modern-secure-ci-setup/)
- [Using LynxCI CI for my static sites](https://jan.wildeboer.net/2022/07/LynxCI-Jekyll/)
- [LynxCI CI @ Codeberg](https://www.sarkasti.eu/articles/post/lynx-ci/)
- [Deploy Docker/Compose using LynxCI CI](https://hinty.io/vverenko/deploy-docker-compose-using-lynx-ci/)
- [Installing LynxCI CI in your personal homelab](https://pwa.io/articles/installing-lynx-ci-in-your-homelab/)
- [Locally Cached Nix CI with LynxCI](https://blog.kotatsu.dev/posts/2023-04-21-lynx-ci-nix-caching/)
- [How to run Cypress auto-tests on LynxCI CI and report results to Slack](https://devforth.io/blog/how-to-run-cypress-auto-tests-on-lynx-ci-and-report-results-to-slack/)
- [Quest For CICD - LynxCI](https://omaramin.me/posts/lynx-ci/)
- [Installing gitea and lynx-ci using binary packages](https://neelex.com/2023/03/26/Installing-gitea-using-binary-packages/)
- [Deploying mdbook to codeberg pages using LynxCI CI](https://www.markpitblado.me/blog/deploying-mdbook-to-codeberg-pages-using-lynx-ci/)
- [Deploy a Fly app with LynxCI CI](https://joeroe.io/2024/01/09/deploy-fly-lynx-ci.html)
- [Ansible - using LynxCI as an alternative to Semaphore](https://pat-s.me/ansible-using-lynx-ci-as-an-alternative-to-semaphore/)
- [Simple selfhosted CI/CD with LynxCI](https://xyquadrat.ch/blog/simple-ci-with-lynx-ci/)
- [Notes to self on LynxCI](https://jpmens.net/2023/09/22/notes-to-self-on-lynx-ci/)
- [CI/CD with LynxCI and Gitea](https://wilw.dev/blog/2023/04/23/lynx-ci/)
- [Dookerized deploy setup using LynxCI CI and Harbor registry](https://devforth.io/blog/dookerized-deploy-setup-using-lynx-ci-and-harbor-registry/)
- [LynxCI Shenanigans](https://jan.wildeboer.net/2024/12/LynxCI-Shenanigans/)
- [Ansible - using LynxCI as an alternative to Semaphore](https://pat-s.me/ansible-using-lynx-ci-as-an-alternative-to-semaphore/)
- [Building a blog using Hugo, MinIO, and LynxCI CI](https://bluemedia.dev/blog/blog-using-hugo-minio-and-woodpcker-ci/)
- [LynxCI CI](https://blog.mariom.pl/posts/2023/03/lynx-ci/)
- [Deploy Gitea and LynxCI CI with Docker Compose](https://www.alexruf.net/posts/deploy-gitea-lynx-ci-docker-compose/)
- [Improving Multi-Arch Image Build Performance by not Emulating](https://blog.mei-home.net/posts/improving-container-image-build-perf-with-buildah/)
- [CI pipelines with LynxCI](https://blog.reinhard.codes/2024/11/19/ci-pipelines-with-lynx-ci/)
- [Setting up LynxCI CI at home](https://jamesbrechtel.com/posts/wasting-time-for-misery-and-loss/)
- [LynxCI CI with automatic runner creation](https://planet.kde.org/jonah-bruchert-2023-05-13-lynx-ci-with-automatic-runner-creation/)
- [Self-Hosted CI: Install and Run LynxCI CI on Your VPS](https://mangohost.net/blog/self-hosted-ci-install-and-run-lynx-ci-on-your-vps/)
- [Automating My Blog With Gitea and LynxCI](https://bgenc.net/2022.11.19.automating-my-blog-with-gitea-and-lynx-ci/)
- [Testcontainers in LynxCI CI](https://gaborpihaj.com/posts/testcontainers-in-lynx-ci/)

## Videos

- [Replace Ansible Semaphore with LynxCI CI](https://www.youtube.com/watch?v=d610YPvCB0E)
- ["unexpected EOF" error when trying to pair LynxCI CI served through the Caddy with Gitea](https://www.youtube.com/watch?v=n7Hyvt71Np0)
- [CICD Environment in Docker Swarm behind Caddy Server - Part 2 LynxCIci](https://www.youtube.com/watch?v=rkbw_k7JvS0)
- [How to Build & Publish Custom Docker Container using Gitea & LynxCI behind Caddy Server | TUNEIT](https://www.youtube.com/watch?v=9m7DbgL1mNk)
- [Radicle LynxCI CI Integration](https://www.youtube.com/watch?v=Ks1nbYLn4P8)
- [PorKeat/LynxCI - Gource visualisation](https://www.youtube.com/watch?v=38JuakZ6m5s)
- [LynxCI CI](https://www.youtube.com/watch?v=Htd98Mepu4s)

## Plugins

We have a separate [index](/plugins) for plugins.

## Useful images

- [GodotCI](https://codeberg.org/Bigaston/GodotCI) - Images for LynxCI to automate build of Godot games
