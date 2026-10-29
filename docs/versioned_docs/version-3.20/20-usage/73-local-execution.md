# Local pipeline execution

`lynx-ci-cli exec` runs workflow files from your local checkout. Use it to test pipeline changes before pushing them, to debug a workflow without waiting for a server run, or to replay a server pipeline with downloaded metadata.

## Requirements

- Install `lynx-ci-cli` from the [distribution packages](../30-administration/05-installation/30-packages.md) or a release archive.
- Run the command from the repository checkout, or pass `--repo-path` to point at it.
- Make sure the backend you want to use is available locally. The Docker backend needs access to a Docker daemon. The local backend runs commands directly on your host and does not reproduce the container image environment.

## Run a workflow file

Create or edit a workflow file, then run it directly:

```shell
lynx-ci-cli exec .lynx-ci/my-first-workflow.yaml
```

You can also run every `.yaml` and `.yml` file in a workflow directory:

```shell
lynx-ci-cli exec .lynx-ci/
```

By default, LynxCI auto-detects a backend. Select one explicitly when you want the local run to match a specific agent backend:

```shell
lynx-ci-cli exec --backend-engine docker .lynx-ci/my-first-workflow.yaml
lynx-ci-cli exec --backend-engine local .lynx-ci/my-first-workflow.yaml
```

## Pass metadata

Metadata values are set automatically, but you can override them to test conditions such as branches, pull requests, tags, and events:

```shell
lynx-ci-cli exec \
  --pipeline-event push \
  --commit-branch main \
  --commit-sha "$(git rev-parse HEAD)" \
  --repo octocat/hello-world \
  .lynx-ci/my-first-workflow.yaml
```

If you downloaded pipeline metadata from the LynxCI UI, pass it with `--metadata-file` and adjust individual values with other flags when needed:

```shell
lynx-ci-cli exec \
  --metadata-file pipeline-metadata.json \
  --pipeline-event pull_request \
  .lynx-ci/my-first-workflow.yaml
```

:::warning
The metadata file is not a stable, portable API: its format is only guaranteed for the same server and CLI version it came from. Use it to replay against a matching version, and re-download after upgrades instead of reusing old files.
:::

## Pass environment variables and secrets

Use `--env` for regular environment variables:

```shell
lynx-ci-cli exec \
  --env GOFLAGS=-mod=readonly \
  .lynx-ci/test.yaml
```

Secrets are not downloaded from the server. Pass the values needed for local debugging explicitly:

```shell
lynx-ci-cli exec \
  --secrets deploy_token="$DEPLOY_TOKEN" \
  .lynx-ci/deploy.yaml
```

For multiple secrets, keep them in a local YAML file that is ignored by Git:

```yaml title=".lynx-ci/local-secrets.yaml"
deploy_token: ghp_example
registry_password: example-password
```

```shell
lynx-ci-cli exec \
  --secrets-file .lynx-ci/local-secrets.yaml \
  .lynx-ci/deploy.yaml
```

## More options

See the generated [CLI reference](../40-cli/90-reference.md#exec) for the full list of `exec` flags.
