---
toc_max_heading_level: 2
---

# Bitbucket Datacenter / Server

:::warning
LynxCI comes with experimental support for Bitbucket Datacenter / Server, formerly known as Atlassian Stash.
:::

To enable Bitbucket Server you should configure the LynxCI container using the following environment variables:

```diff title="docker-compose.yaml"
 services:
   lynx-ci-server:
     [...]
     environment:
       - [...]
+      - LYNXCI_BITBUCKET_DC=true
+      - LYNXCI_BITBUCKET_DC_GIT_USERNAME=foo
+      - LYNXCI_BITBUCKET_DC_GIT_PASSWORD=bar
+      - LYNXCI_BITBUCKET_DC_CLIENT_ID=xxx
+      - LYNXCI_BITBUCKET_DC_CLIENT_SECRET=yyy
+      - LYNXCI_BITBUCKET_DC_URL=http://stash.mycompany.com
+      - LYNXCI_BITBUCKET_DC_ENABLE_OAUTH2_SCOPE_PROJECT_ADMIN=true

   lynx-ci-agent:
     [...]
```

## Service Account

LynxCI uses `git+https` to clone repositories, however, Bitbucket Server does not currently support cloning repositories with an OAuth token. To work around this limitation, you must create a service account and provide the username and password to LynxCI. This service account will be used to authenticate and clone private repositories.

## Registration

LynxCI must be registered with Bitbucket Datacenter / Server.
In the administration section of Bitbucket choose "Application Links" and then "Create link".
LynxCI should be listed as "External Application" and the direction should be set to "Incoming".
Note the client id and client secret of the registration to be used in the configuration of LynxCI.

See also [Configure an incoming link](https://confluence.atlassian.com/bitbucketserver/configure-an-incoming-link-1108483657.html).

## Configuration

This is a full list of configuration options. Please note that many of these options use default configuration values that should work for the majority of installations.

---

### BITBUCKET_DC

- Name: `LYNXCI_BITBUCKET_DC`
- Default: `false`

Enables the Bitbucket Server driver.

---

### BITBUCKET_DC_URL

- Name: `LYNXCI_BITBUCKET_DC_URL`
- Default: none

Configures the Bitbucket Server address.

---

### BITBUCKET_DC_CLIENT_ID

- Name: `LYNXCI_BITBUCKET_DC_CLIENT_ID`
- Default: none

Configures your Bitbucket Server OAUth 2.0 client id.

---

### BITBUCKET_DC_CLIENT_SECRET

- Name: `LYNXCI_BITBUCKET_DC_CLIENT_SECRET`
- Default: none

Configures your Bitbucket Server OAUth 2.0 client secret.

---

### BITBUCKET_DC_GIT_USERNAME

- Name: `LYNXCI_BITBUCKET_DC_GIT_USERNAME`
- Default: none

This username is used to authenticate and clone all private repositories.

---

### BITBUCKET_DC_GIT_USERNAME_FILE

- Name: `LYNXCI_BITBUCKET_DC_GIT_USERNAME_FILE`
- Default: none

Read the value for `LYNXCI_BITBUCKET_DC_GIT_USERNAME` from the specified filepath

---

### BITBUCKET_DC_GIT_PASSWORD

- Name: `LYNXCI_BITBUCKET_DC_GIT_PASSWORD`
- Default: none

The password is used to authenticate and clone all private repositories.

---

### BITBUCKET_DC_GIT_PASSWORD_FILE

- Name: `LYNXCI_BITBUCKET_DC_GIT_PASSWORD_FILE`
- Default: none

Read the value for `LYNXCI_BITBUCKET_DC_GIT_PASSWORD` from the specified filepath

---

### BITBUCKET_DC_SKIP_VERIFY

- Name: `LYNXCI_BITBUCKET_DC_SKIP_VERIFY`
- Default: `false`

Configure if SSL verification should be skipped.

---

### BITBUCKET_DC_ENABLE_OAUTH2_SCOPE_PROJECT_ADMIN

- Name: `LYNXCI_BITBUCKET_DC_ENABLE_OAUTH2_SCOPE_PROJECT_ADMIN`
- Default: `false`

When enabled, the Bitbucket Application Link for LynxCI should include the `PROJECT_ADMIN` scope. Enabling this feature flag will allow the users of Bitbucket Datacenter to use organization secrets and properly list repositories within the organization.
