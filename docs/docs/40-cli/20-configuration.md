# Configuration

## First steps

Connect the CLI to your server with `lynx-ci-cli setup`. It opens the LynxCI UI in your browser, where you confirm the login, and saves the server and your token as a context. If the machine has no browser, pass the personal access token from the **CLI & API** page of your user settings with `--token`. `lynx-ci-cli info` then shows the user you are logged in as:

```shell
lynx-ci-cli setup --server https://ci.example.test
lynx-ci-cli info
```

To work with more than one server, run `lynx-ci-cli setup --context <name>` once per server and switch between them with [`lynx-ci-cli context use`](./90-reference.md#context-ctx).

Shell completion is available for bash, zsh, fish and PowerShell. To enable it for bash, add this line to your `.bashrc`:

```shell
source <(lynx-ci-cli completion bash)
```

Run `lynx-ci-cli completion --help` for the other shells.

## Configuration storage

lynx-ci-cli stores named contexts in a `contexts.json` file under the user's configuration directory. `XDG_CONFIG_HOME` overrides the base directory. The default paths are:

| Platform                     | Path                                                     |
| ---------------------------- | -------------------------------------------------------- |
| Linux and other Unix systems | `~/.config/lynx-ci/contexts.json`                     |
| macOS                        | `~/Library/Application Support/lynx-ci/contexts.json` |
| Windows                      | `C:\Users\<user>\AppData\Local\lynx-ci\contexts.json` |

The file records the selected context and its non-secret connection settings:

```json
{
  "current_context": "production",
  "contexts": {
    "production": {
      "name": "production",
      "server_url": "https://ci.example.test",
      "log_level": "info"
    }
  }
}
```

`current_context` must name an entry in `contexts`. The `lynx-ci-cli context use` command changes that selection. Authentication tokens are never written to this JSON file; they are stored in the operating system's keyring and looked up by server URL.

## Legacy configuration

:::warning
Legacy `config.json` support will be removed in the next major release. Run `lynx-ci-cli setup` to switch to contexts.
:::

If no usable current context can be loaded, lynx-ci-cli falls back to the legacy `config.json` file in the same configuration directory. `--config` or `LYNXCI_CONFIG` selects a different legacy file. The legacy JSON accepts `server_url` and `log_level`; its token is also read from the operating system's keyring, not from JSON.

## Precedence

Command-line flags take precedence over their matching environment variables, and either source takes precedence over stored context or legacy values:

| Flag          | Environment variable   |
| ------------- | ---------------------- |
| `--server`    | `LYNXCI_SERVER`    |
| `--token`     | `LYNXCI_TOKEN`     |
| `--log-level` | `LYNXCI_LOG_LEVEL` |

The `--config` flag and `LYNXCI_CONFIG` only choose the legacy configuration file; they do not replace or select a context.
