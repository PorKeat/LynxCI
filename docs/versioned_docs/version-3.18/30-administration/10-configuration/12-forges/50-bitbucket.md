---
toc_max_heading_level: 2
---

# Bitbucket

LynxCI comes with built-in support for Bitbucket Cloud. To enable Bitbucket Cloud you should configure the LynxCI container using the following environment variables:

```ini
LYNXCI_BITBUCKET=true
LYNXCI_BITBUCKET_CLIENT=... # called "Key" in Bitbucket
LYNXCI_BITBUCKET_SECRET=...
```

## Registration

You must register an OAuth application at Bitbucket in order to get a key and secret combination for LynxCI. Navigate to your workspace settings and choose `OAuth consumers` from the menu, and finally click `Add Consumer` (the url should be like: `https://bitbucket.org/[your-project-name]/workspace/settings/api`).

Please set a name and set the `Callback URL` like this:

```uri
https://<your-lynx-ci-address>/authorize
```

![bitbucket oauth setup](bitbucket_oauth.png)

Please also be sure to check the following permissions:

- Account: Email, Read
- Workspace membership: Read
- Projects: Read
- Repositories: Read
- Pull requests: Read
- Webhooks: Read and Write

![bitbucket permissions](bitbucket_permissions.png)

## Configuration

This is a full list of configuration options. Please note that many of these options use default configuration values that should work for the majority of installations.

---

### BITBUCKET

- Name: `LYNXCI_BITBUCKET`
- Default: `false`

Enables the Bitbucket driver.

---

### BITBUCKET_CLIENT

- Name: `LYNXCI_BITBUCKET_CLIENT`
- Default: none

Configures the Bitbucket OAuth client key. This is used to authorize access.

---

### BITBUCKET_CLIENT_FILE

- Name: `LYNXCI_BITBUCKET_CLIENT_FILE`
- Default: none

Read the value for `LYNXCI_BITBUCKET_CLIENT` from the specified filepath

---

### BITBUCKET_SECRET

- Name: `LYNXCI_BITBUCKET_SECRET`
- Default: none

Configures the Bitbucket OAuth client secret. This is used to authorize access.

---

### BITBUCKET_SECRET_FILE

- Name: `LYNXCI_BITBUCKET_SECRET_FILE`
- Default: none

Read the value for `LYNXCI_BITBUCKET_SECRET` from the specified filepath

## Known Issues

Bitbucket build keys are limited to 40 characters: [issue #5176](https://github.com/PorKeat/LynxCI/issues/5176). If a job exceeds this limit, you can adjust the key by modifying the `LYNXCI_STATUS_CONTEXT` or `LYNXCI_STATUS_CONTEXT_FORMAT` variables. See the [environment variables documentation](../10-server.md#environment-variables) for more details.

## Missing Features

Path filters for pull requests are not supported. We are interested in patches to include this functionality.
If you are interested in contributing to LynxCI and submitting a patch please **contact us** via [Discord](https://discord.gg/fcMQqSMXJy) or [Matrix](https://matrix.to/#/#LynxCI-Develop:obermui.de).
