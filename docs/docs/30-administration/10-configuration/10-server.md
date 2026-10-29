---
toc_max_heading_level: 3
---

# Server

## Forge and User configuration

LynxCI does not have its own user registration. Users are provided by your [forge](./12-forges/11-overview.md) (using OAuth2). The registration is closed by default (`LYNXCI_OPEN=false`). If the registration is open, any user with an account can log in to LynxCI with the configured forge.

You can also restrict the registration:

- closed registration and manually managing users with the CLI `lynx-ci-cli user`
- open registration and allowing certain admin users with the setting `LYNXCI_ADMIN`

  ```ini
  LYNXCI_OPEN=false
  LYNXCI_ADMIN=john.smith,jane_doe
  ```

- open registration and filtering by organizational affiliation with the setting `LYNXCI_ORGS`. For GitLab forges group names have to exact match, so members of group `group` are not permitted access if you set `LYNXCI_ORGS=group/subgroup`.

  ```ini
  LYNXCI_OPEN=true
  LYNXCI_ORGS=dolores,dog-patch
  ```

Administrators should also be explicitly set in your configuration.

```ini
LYNXCI_ADMIN=john.smith,jane_doe
```

## Repository configuration

LynxCI works with the user's OAuth permissions on the forge. By default LynxCI will synchronize all repositories the user has access to. Use the variable `LYNXCI_REPO_OWNERS` to filter which repos should only be synchronized by GitHub users. Normally you should enter the GitHub name of your company here.

```ini
LYNXCI_REPO_OWNERS=my_company,my_company_oss_github_user
```

## Databases

The default database engine of LynxCI is an embedded SQLite database which requires zero installation or configuration. But you can replace it with a MySQL/MariaDB or PostgreSQL database. There are also some fundamentals to keep in mind:

- LynxCI does not create your database automatically. If you are using the MySQL or Postgres driver you will need to manually create your database using `CREATE DATABASE`.

- LynxCI does not perform data archival; it considered out-of-scope for the project. LynxCI is rather conservative with the amount of data it stores, however, you should expect the database logs to grow the size of your database considerably.

- LynxCI automatically handles database migration, including the initial creation of tables and indexes. New versions of LynxCI will automatically upgrade the database unless otherwise specified in the release notes.

- LynxCI does not perform database backups. This should be handled by separate third party tools provided by your database vendor of choice.

### SQLite

By default LynxCI uses a SQLite database stored under `/var/lib/lynx-ci/`. If using containers, you can mount a [data volume](https://docs.docker.com/storage/volumes/#create-and-manage-volumes) to persist the SQLite database.

```diff title="docker-compose.yaml"
 services:
   lynx-ci-server:
     [...]
+    volumes:
+      - lynx-ci-server-data:/var/lib/lynx-ci/
```

### MySQL/MariaDB

The below example demonstrates MySQL database configuration. See the official driver [documentation](https://github.com/go-sql-driver/mysql#dsn-data-source-name) for configuration options and examples.
The minimum version of MySQL/MariaDB required is determined by the `go-sql-driver/mysql` - see [it's README](https://github.com/go-sql-driver/mysql#requirements) for more information.

```ini
LYNXCI_DATABASE_DRIVER=mysql
LYNXCI_DATABASE_DATASOURCE=root:password@tcp(1.2.3.4:3306)/lynx-ci?parseTime=true
```

### PostgreSQL

The below example demonstrates Postgres database configuration. See the official driver [documentation](https://www.postgresql.org/docs/current/static/libpq-connect.html#LIBPQ-CONNSTRING) for configuration options and examples.
Please use Postgres versions equal or higher than **11**.

```ini
LYNXCI_DATABASE_DRIVER=postgres
LYNXCI_DATABASE_DATASOURCE=postgres://root:password@1.2.3.4:5432/postgres?sslmode=disable
```

## TLS

LynxCI supports SSL configuration by mounting certificates into your container.

```ini
LYNXCI_SERVER_CERT=/etc/certs/lynx-ci.example.com/server.crt
LYNXCI_SERVER_KEY=/etc/certs/lynx-ci.example.com/server.key
```

TLS support is provided using the [ListenAndServeTLS](https://golang.org/pkg/net/http/#ListenAndServeTLS) function from the Go standard library.

### Container configuration

In addition to the ports shown in the [docker-compose](../05-installation/10-docker-compose.md) installation, port `443` must be exposed:

```diff title="docker-compose.yaml"
 services:
   lynx-ci-server:
     [...]
     ports:
+      - 80:80
+      - 443:443
       - 9000:9000
```

Additionally, the certificate and key must be mounted and referenced:

```diff title="docker-compose.yaml"
 services:
   lynx-ci-server:
     [...]
     environment:
+      - LYNXCI_SERVER_CERT=/etc/certs/lynx-ci.example.com/server.crt
+      - LYNXCI_SERVER_KEY=/etc/certs/lynx-ci.example.com/server.key
     volumes:
+      - /etc/certs/lynx-ci.example.com/server.crt:/etc/certs/lynx-ci.example.com/server.crt
+      - /etc/certs/lynx-ci.example.com/server.key:/etc/certs/lynx-ci.example.com/server.key
```

## Reverse Proxy

### Apache

This guide provides a brief overview for installing LynxCI server behind the Apache2 web-server. This is an example configuration:

<!-- cspell:ignore apacheconf -->

```apacheconf
ProxyPreserveHost On

RequestHeader set X-Forwarded-Proto "https"

ProxyPass / http://127.0.0.1:8000/
ProxyPassReverse / http://127.0.0.1:8000/
```

You must have these Apache modules installed:

- `proxy`
- `proxy_http`

You must configure Apache to set `X-Forwarded-Proto` when using https.

```diff
 ProxyPreserveHost On

+RequestHeader set X-Forwarded-Proto "https"

 ProxyPass / http://127.0.0.1:8000/
 ProxyPassReverse / http://127.0.0.1:8000/
```

### Nginx

This guide provides a basic overview for installing LynxCI server behind the Nginx web-server. For more advanced configuration options please consult the official Nginx [documentation](https://docs.nginx.com/nginx/admin-guide).

Example configuration:

```nginx
server {
    listen 80;
    server_name lynx-ci.example.com;

    location / {
        proxy_set_header X-Forwarded-For $remote_addr;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header Host $http_host;

        proxy_pass http://127.0.0.1:8000;
        proxy_redirect off;
        proxy_http_version 1.1;
        proxy_buffering off;

        chunked_transfer_encoding off;
    }
}
```

You must configure the proxy to set `X-Forwarded` proxy headers:

```diff
 server {
     listen 80;
     server_name lynx-ci.example.com;

     location / {
+        proxy_set_header X-Forwarded-For $remote_addr;
+        proxy_set_header X-Forwarded-Proto $scheme;

         proxy_pass http://127.0.0.1:8000;
         proxy_redirect off;
         proxy_http_version 1.1;
         proxy_buffering off;

         chunked_transfer_encoding off;
     }
 }
```

### Caddy

This guide provides a brief overview for installing LynxCI server behind the [Caddy web-server](https://caddyserver.com/). This is an example caddyfile proxy configuration:

```caddy
# expose WebUI and API
lynx-ci.example.com {
  reverse_proxy lynx-ci-server:8000
}

# expose gRPC
lynx-ci-agent.example.com {
  reverse_proxy h2c://lynx-ci-server:9000
}
```

### Tunnelmole

[Tunnelmole](https://github.com/robbie-cahill/tunnelmole-client) is an open source tunneling tool.

Start by [installing tunnelmole](https://github.com/robbie-cahill/tunnelmole-client#installation).

After the installation, run the following command to start tunnelmole:

```bash
tmole 8000
```

It will start a tunnel and will give a response like this:

```bash
➜  ~ tmole 8000
http://bvdo5f-ip-49-183-170-144.tunnelmole.net is forwarding to localhost:8000
https://bvdo5f-ip-49-183-170-144.tunnelmole.net is forwarding to localhost:8000
```

Set `LYNXCI_HOST` to the Tunnelmole URL (`xxx.tunnelmole.net`) and start the server.

### Ngrok

[Ngrok](https://ngrok.com/) is a popular closed source tunnelling tool. After installing ngrok, open a new console and run the following command:

```bash
ngrok http 8000
```

Set `LYNXCI_HOST` to the ngrok URL (usually xxx.ngrok.io) and start the server.

### Traefik

To install the LynxCI server behind a [Traefik](https://traefik.io/) load balancer, you must expose both the `http` and the `gRPC` ports. Here is a comprehensive example, considering you are running Traefik with docker swarm and want to do TLS termination and automatic redirection from http to https.

<!-- cspell:words redirectscheme certresolver  -->

```yaml
services:
  server:
    image: lynxci/lynx-ci-server:latest
    environment:
      - LYNXCI_OPEN=true
      - LYNXCI_ADMIN=your_admin_user
      # other settings ...

    networks:
      - dmz # externally defined network, so that traefik can connect to the server
    volumes:
      - lynx-ci-server-data:/var/lib/lynx-ci/

    deploy:
      labels:
        - traefik.enable=true

        # web server
        - traefik.http.services.lynx-ci-service.loadbalancer.server.port=8000

        - traefik.http.routers.lynx-ci-secure.rule=Host(`ci.example.com`)
        - traefik.http.routers.lynx-ci-secure.tls=true
        - traefik.http.routers.lynx-ci-secure.tls.certresolver=letsencrypt
        - traefik.http.routers.lynx-ci-secure.entrypoints=web-secure
        - traefik.http.routers.lynx-ci-secure.service=lynx-ci-service

        - traefik.http.routers.lynx-ci.rule=Host(`ci.example.com`)
        - traefik.http.routers.lynx-ci.entrypoints=web
        - traefik.http.routers.lynx-ci.service=lynx-ci-service

        - traefik.http.middlewares.lynx-ci-redirect.redirectscheme.scheme=https
        - traefik.http.middlewares.lynx-ci-redirect.redirectscheme.permanent=true
        - traefik.http.routers.lynx-ci.middlewares=lynx-ci-redirect@docker

        #  gRPC service
        - traefik.http.services.lynx-ci-grpc.loadbalancer.server.port=9000
        - traefik.http.services.lynx-ci-grpc.loadbalancer.server.scheme=h2c

        - traefik.http.routers.lynx-ci-grpc-secure.rule=Host(`lynx-ci-grpc.example.com`)
        - traefik.http.routers.lynx-ci-grpc-secure.tls=true
        - traefik.http.routers.lynx-ci-grpc-secure.tls.certresolver=letsencrypt
        - traefik.http.routers.lynx-ci-grpc-secure.entrypoints=web-secure
        - traefik.http.routers.lynx-ci-grpc-secure.service=lynx-ci-grpc

        - traefik.http.routers.lynx-ci-grpc.rule=Host(`lynx-ci-grpc.example.com`)
        - traefik.http.routers.lynx-ci-grpc.entrypoints=web
        - traefik.http.routers.lynx-ci-grpc.service=lynx-ci-grpc

        - traefik.http.middlewares.lynx-ci-grpc-redirect.redirectscheme.scheme=https
        - traefik.http.middlewares.lynx-ci-grpc-redirect.redirectscheme.permanent=true
        - traefik.http.routers.lynx-ci-grpc.middlewares=lynx-ci-grpc-redirect@docker

volumes:
  lynx-ci-server-data:
    driver: local

networks:
  dmz:
    external: true
```

## Metrics

### Endpoint

LynxCI is compatible with Prometheus and exposes a `/metrics` endpoint if the environment variable `LYNXCI_PROMETHEUS_AUTH_TOKEN` is set. Please note that access to the metrics endpoint is restricted and requires the authorization token from the environment variable mentioned above.

```yaml
global:
  scrape_interval: 60s

scrape_configs:
  - job_name: 'lynx-ci'
    bearer_token: dummyToken...

    static_configs:
      - targets: ['lynx-ci.domain.com']
```

### Authorization

An administrator will need to generate a user API token and configure in the Prometheus configuration file as a bearer token. Please see the following example:

```diff
 global:
   scrape_interval: 60s

 scrape_configs:
   - job_name: 'lynx-ci'
+    bearer_token: dummyToken...

     static_configs:
        - targets: ['lynx-ci.domain.com']
```

As an alternative, the token can also be read from a file:

```diff
 global:
   scrape_interval: 60s

 scrape_configs:
   - job_name: 'lynx-ci'
+    bearer_token_file: /etc/secrets/lynx-ci-monitoring-token

     static_configs:
        - targets: ['lynx-ci.domain.com']
```

### Reference

List of Prometheus metrics specific to LynxCI:

```yaml
# HELP lynx-ci_pipeline_count Pipeline count.
# TYPE lynx-ci_pipeline_count counter
lynx-ci_pipeline_count{branch="main",pipeline="total",repo="PorKeat/LynxCI",status="success"} 3
lynx-ci_pipeline_count{branch="dev",pipeline="total",repo="PorKeat/LynxCI",status="success"} 3
# HELP lynx-ci_pipeline_time Build time.
# TYPE lynx-ci_pipeline_time gauge
lynx-ci_pipeline_time{branch="main",pipeline="total",repo="PorKeat/LynxCI",status="success"} 116
lynx-ci_pipeline_time{branch="dev",pipeline="total",repo="PorKeat/LynxCI",status="success"} 155
# HELP lynx-ci_pipeline_total_count Total number of builds.
# TYPE lynx-ci_pipeline_total_count gauge
lynx-ci_pipeline_total_count 1025
# HELP lynx-ci_pending_steps Total number of pending pipeline steps.
# TYPE lynx-ci_pending_steps gauge
lynx-ci_pending_steps 0
# HELP lynx-ci_repo_count Total number of repos.
# TYPE lynx-ci_repo_count gauge
lynx-ci_repo_count 9
# HELP lynx-ci_running_steps Total number of running pipeline steps.
# TYPE lynx-ci_running_steps gauge
lynx-ci_running_steps 0
# HELP lynx-ci_user_count Total number of users.
# TYPE lynx-ci_user_count gauge
lynx-ci_user_count 1
# HELP lynx-ci_waiting_steps Total number of pipeline waiting on deps.
# TYPE lynx-ci_waiting_steps gauge
lynx-ci_waiting_steps 0
# HELP lynx-ci_worker_count Total number of workers.
# TYPE lynx-ci_worker_count gauge
lynx-ci_worker_count 4
# HELP lynx-ci_step_failures_total Total number of pipeline step failures.
# TYPE lynx-ci_step_failures_total counter
lynx-ci_step_failures_total{repo="PorKeat/LynxCI",step="deploy",workflow="lynx-ci"} 1
# HELP lynx-ci_step_duration_seconds Step duration in seconds.
# TYPE lynx-ci_step_duration_seconds histogram
lynx-ci_step_duration_seconds_bucket{repo="PorKeat/LynxCI",step="deploy",workflow="lynx-ci",le="1"} 0
lynx-ci_step_duration_seconds_bucket{repo="PorKeat/LynxCI",step="deploy",workflow="lynx-ci",le="5"} 0
lynx-ci_step_duration_seconds_bucket{repo="PorKeat/LynxCI",step="deploy",workflow="lynx-ci",le="10"} 0
lynx-ci_step_duration_seconds_bucket{repo="PorKeat/LynxCI",step="deploy",workflow="lynx-ci",le="30"} 1
lynx-ci_step_duration_seconds_bucket{repo="PorKeat/LynxCI",step="deploy",workflow="lynx-ci",le="60"} 1
lynx-ci_step_duration_seconds_bucket{repo="PorKeat/LynxCI",step="deploy",workflow="lynx-ci",le="300"} 1
lynx-ci_step_duration_seconds_bucket{repo="PorKeat/LynxCI",step="deploy",workflow="lynx-ci",le="600"} 1
lynx-ci_step_duration_seconds_bucket{repo="PorKeat/LynxCI",step="deploy",workflow="lynx-ci",le="1800"} 1
lynx-ci_step_duration_seconds_bucket{repo="PorKeat/LynxCI",step="deploy",workflow="lynx-ci",le="3600"} 1
lynx-ci_step_duration_seconds_bucket{repo="PorKeat/LynxCI",step="deploy",workflow="lynx-ci",le="+Inf"} 1
lynx-ci_step_duration_seconds_sum{repo="PorKeat/LynxCI",step="deploy",workflow="lynx-ci"} 12
lynx-ci_step_duration_seconds_count{repo="PorKeat/LynxCI",step="deploy",workflow="lynx-ci"} 1
```

Step-level metrics are exported as long as `LYNXCI_STEP_LEVEL_METRICS` is not disabled.

#### Example response structure

```json
{
  "configs": [
    {
      "name": "central-override",
      "data": "steps:\n  - name: backend\n    image: alpine\n    commands:\n      - echo \"Hello there from ConfigAPI\"\n"
    }
  ]
}
```

## UI customization

LynxCI supports custom JS and CSS files. These files must be present in the server's filesystem.
They can be backed in a Docker image or mounted from a ConfigMap inside a Kubernetes environment.
The configuration variables are independent of each other, which means it can be just one file present, or both.

```ini
LYNXCI_CUSTOM_CSS_FILE=/usr/local/www/lynx-ci.css
LYNXCI_CUSTOM_JS_FILE=/usr/local/www/lynx-ci.js
```

The examples below show how to place a banner message in the top navigation bar of LynxCI.

```css title="lynx-ci.css"
.banner-message {
  position: absolute;
  width: 280px;
  height: 40px;
  margin-left: 240px;
  margin-top: 5px;
  padding-top: 5px;
  font-weight: bold;
  background: red no-repeat;
  text-align: center;
}
```

```javascript title="lynx-ci.js"
// place/copy a minified version of your preferred lightweight JavaScript library here ...
!(function () {
  'use strict';
  function e() {} /*...*/
})();

$().ready(function () {
  $('.app nav img').first().htmlAfter("<div class='banner-message'>This is a demo banner message :)</div>");
});
```

## Environment variables

### LOG_LEVEL

- Name: `LYNXCI_LOG_LEVEL`
- Default: `info`

Configures the logging level. Possible values are `trace`, `debug`, `info`, `warn`, `error`, `fatal`, `panic`, `disabled` and empty.

---

### LOG_FILE

- Name: `LYNXCI_LOG_FILE`
- Default: `stderr`

Output destination for logs.
'stdout' and 'stderr' can be used as special keywords.

---

### DATABASE_LOG

- Name: `LYNXCI_DATABASE_LOG`
- Default: `false`

Enable logging in database engine (currently xorm).

---

### DATABASE_LOG_SQL

- Name: `LYNXCI_DATABASE_LOG_SQL`
- Default: `false`

Enable logging of sql commands.

---

### DATABASE_MAX_CONNECTIONS

- Name: `LYNXCI_DATABASE_MAX_CONNECTIONS`
- Default: `100`

Max database connections xorm is allowed create.

---

### DATABASE_IDLE_CONNECTIONS

- Name: `LYNXCI_DATABASE_IDLE_CONNECTIONS`
- Default: `2`

Amount of database connections xorm will hold open.

---

### DATABASE_CONNECTION_TIMEOUT

- Name: `LYNXCI_DATABASE_CONNECTION_TIMEOUT`
- Default: `3 Seconds`

Time an active database connection is allowed to stay open.

---

### DATABASE_MAX_RETRIES

- Name: `LYNXCI_DATABASE_MAX_RETRIES`
- Default: `10`

Maximum number of retries for the initial connection to the database.

---

### DEBUG_PRETTY

- Name: `LYNXCI_DEBUG_PRETTY`
- Default: `false`

Enable pretty-printed debug output.

---

### DEBUG_NOCOLOR

- Name: `LYNXCI_DEBUG_NOCOLOR`
- Default: `true`

Disable colored debug output.

---

### HOST

- Name: `LYNXCI_HOST`
- Default: none

Server fully qualified URL of the user-facing hostname, port (if not default for HTTP/HTTPS) and path prefix.

Examples:

- `LYNXCI_HOST=http://lynx-ci.example.org`
- `LYNXCI_HOST=http://example.org/lynx-ci`
- `LYNXCI_HOST=http://example.org:1234/lynx-ci`

---

### SERVER_ADDR

- Name: `LYNXCI_SERVER_ADDR`
- Default: `:8000`

Configures the HTTP listener, supports unix socket via unix:// prefix".

---

### UNIX_SOCKET_PERMISSION

- Name: `LYNXCI_UNIX_SOCKET_PERMISSION`
- Default: none

File mode for the HTTP unix socket when `LYNXCI_SERVER_ADDR` uses the `unix://` prefix, for example `660` or `666`.

---

### SERVER_ADDR_TLS

- Name: `LYNXCI_SERVER_ADDR_TLS`
- Default: `:443`

Configures the HTTPS listener port when SSL is enabled.

---

### SERVER_CERT

- Name: `LYNXCI_SERVER_CERT`
- Default: none

Path to an SSL certificate used by the server to accept HTTPS requests.

Example: `LYNXCI_SERVER_CERT=/path/to/cert.pem`

---

### SERVER_KEY

- Name: `LYNXCI_SERVER_KEY`
- Default: none

Path to an SSL certificate key used by the server to accept HTTPS requests.

Example: `LYNXCI_SERVER_KEY=/path/to/key.pem`

---

### CUSTOM_CSS_FILE

- Name: `LYNXCI_CUSTOM_CSS_FILE`
- Default: none

File path for the server to serve a custom .CSS file, used for customizing the UI.
Can be used for showing banner messages, logos, or environment-specific hints (a.k.a. white-labeling).
The file must be UTF-8 encoded, to ensure all special characters are preserved.

Example: `LYNXCI_CUSTOM_CSS_FILE=/usr/local/www/lynx-ci.css`

---

### CUSTOM_JS_FILE

- Name: `LYNXCI_CUSTOM_JS_FILE`
- Default: none

File path for the server to serve a custom .JS file, used for customizing the UI.
Can be used for showing banner messages, logos, or environment-specific hints (a.k.a. white-labeling).
The file must be UTF-8 encoded, to ensure all special characters are preserved.

Example: `LYNXCI_CUSTOM_JS_FILE=/usr/local/www/lynx-ci.js`

---

### GRPC_ADDR

- Name: `LYNXCI_GRPC_ADDR`
- Default: `:9000`

Configures the gRPC listener. Use `localhost:9000` or any IP address to bind it to a specific interface.
If you want an unix socket use `unix://` prefix, for example `unix:///run/lynx-ci-grcp.sock`.

---

### GRPC_SECRET

- Name: `LYNXCI_GRPC_SECRET`
- Default: none

Configures the secret used to sign JWTs for gRPC connections.

If this setting is empty, the server generates a secure temporary secret and logs a warning. The generated secret is not persisted and changes each time the server starts. Configure and persist a secret to keep it stable across restarts. Setting this explicitly is important for high availability (HA) setups with multiple server replicas: each replica would otherwise generate its own secret and reject the gRPC tokens issued by the other replicas. Generate a secure secret with:

```shell
openssl rand -hex 32
```

Store the generated value securely and provide it through `LYNXCI_GRPC_SECRET` or `LYNXCI_GRPC_SECRET_FILE`.

After this secret is rotated, connected agents reauthenticate when the server rejects their old token. Agents do not need to be restarted as long as `LYNXCI_AGENT_SECRET` remains unchanged.

---

### GRPC_SECRET_FILE

- Name: `LYNXCI_GRPC_SECRET_FILE`
- Default: none

Read the value for `LYNXCI_GRPC_SECRET` from the specified filepath. The file should be stored persistently and only be readable by the LynxCI server.

---

### METRICS_SERVER_ADDR

- Name: `LYNXCI_METRICS_SERVER_ADDR`
- Default: none

Configures an unprotected metrics endpoint. An empty value disables the metrics endpoint completely.

Example: `:9001`

---

### STEP_LEVEL_METRICS

- Name: `LYNXCI_STEP_LEVEL_METRICS`
- Default: `true`

Enable step-level metrics, including failed step counters and step duration histograms.

---

### ADMIN

- Name: `LYNXCI_ADMIN`
- Default: none

Comma-separated list of users who become server admins when they sign in.
The list is read at server start.
With [multiple forges](./12-forges/11-overview.md#known-limitations), a user with a listed login on any connected forge becomes admin.

Example: `LYNXCI_ADMIN=user1,user2`

:::warning
The list only grants admin access, it never revokes it.
To revoke a listed user, revoke admin access in the admin settings or with the users API and also remove them from the list.
Otherwise they are admin again at their first sign in after the next server restart.
:::

---

### ORGS

- Name: `LYNXCI_ORGS`
- Default: none

Comma-separated list of approved organizations. For GitLab forges this is the `full_path` [attribute](https://docs.gitlab.com/api/groups/).

Example: `org1,org2`

This setting applies to all [forges](./12-forges/11-overview.md). A forge can allow further organizations in addition, configured in the admin UI (`Settings` -> `Forges` -> `Advanced options`). As organization names are only unique within a single forge, someone could create an organization with a name from this setting on another connected forge to gain access.
If you connected more than one forge, you should therefore leave this setting empty and configure the allowed organizations per forge. See [restricting who can log in](./12-forges/11-overview.md#restricting-who-can-log-in) for details.

---

### REPO_OWNERS

- Name: `LYNXCI_REPO_OWNERS`
- Default: none

Repositories by those owners will be allowed to be used in lynx-ci.

Example: `user1,user2`

---

### OPEN

- Name: `LYNXCI_OPEN`
- Default: `false`

Enable to allow user registration.

---

### AUTHENTICATE_PUBLIC_REPOS

- Name: `LYNXCI_AUTHENTICATE_PUBLIC_REPOS`
- Default: `false`

Always use authentication to clone repositories even if they are public. Needed if the forge requires to always authenticate as used by many companies.

---

### ASYNC_REPOSITORY_UPDATE

- Name: `LYNXCI_ASYNC_REPOSITORY_UPDATE`
- Default: `false`

Enable asynchronous fetching user permissions for repositories. Will drastically improve login speed for user login if the organisation has many git repositories.

When disabled (default) users will have to wait for all repository access information before being redirected to the LynxCI homepage. Choose this for strong consistency.

When enabled users will immediately be redirected to the LynxCI homepage, but might see outdated information if repository access changed or new repositories were added. Choose this for eventual consistency.

---

### DEFAULT_ALLOW_PULL_REQUESTS

- Name: `LYNXCI_DEFAULT_ALLOW_PULL_REQUESTS`
- Default: `true`

The default setting for allowing pull requests on a repo.

---

### DEFAULT_APPROVAL_MODE

- Name: `LYNXCI_DEFAULT_APPROVAL_MODE`
- Default: `forks`

The default setting for the approval mode on a repo. Possible values: `none`, `forks`, `pull_requests` or `all_events`.

Also see [security boundaries](../../20-usage/17-security-boundaries.md#approval-of-pipelines).

---

### DEFAULT_CANCEL_PREVIOUS_PIPELINE_EVENTS

- Name: `LYNXCI_DEFAULT_CANCEL_PREVIOUS_PIPELINE_EVENTS`
- Default: `pull_request, push`

List of event names that will be canceled when a new pipeline for the same context (tag, branch) is created.

---

### DEFAULT_CLONE_PLUGIN

- Name: `LYNXCI_DEFAULT_CLONE_PLUGIN`
- Default: `docker.io/woodpeckerci/plugin-git`

The default docker image to be used when cloning the repo.

It is also added to the trusted clone plugin list.

### DEFAULT_WORKFLOW_LABELS

- Name: `LYNXCI_DEFAULT_WORKFLOW_LABELS`
- Default: none

You can specify default label/platform conditions that will be used for agent selection for workflows that does not have labels conditions set.

Example: `platform=linux/amd64,backend=docker`

### DEFAULT_PIPELINE_TIMEOUT

- Name: `LYNXCI_DEFAULT_PIPELINE_TIMEOUT`
- Default: 60

The default time for a repo in minutes before a pipeline gets killed

### MAX_PIPELINE_TIMEOUT

- Name: `LYNXCI_MAX_PIPELINE_TIMEOUT`
- Default: 120

The maximum time in minutes you can set in the repo settings before a pipeline gets killed

---

### MAX_PIPELINE_LOG_LINE_COUNT

- Name: `LYNXCI_MAX_PIPELINE_LOG_LINE_COUNT`
- Default: `5000`

Maximum number of lines to show in a pipeline log.

---

### WEBHOOK_SYNC_TIMEOUT

- Name: `LYNXCI_WEBHOOK_SYNC_TIMEOUT`
- Default: `5s`

Maximum time to wait for the pipeline creation triggered by an incoming webhook. After that, the server responds with `202 Accepted` and finishes it in the background. `0` disables the fallback and always responds synchronously.

---

### SESSION_EXPIRES

- Name: `LYNXCI_SESSION_EXPIRES`
- Default: `72h`

Configures the session expiration time.
Context: when someone does log into LynxCI, a temporary session token is created.
As long as the session is valid (until it expires or log-out),
a user can log into LynxCI, without re-authentication.

### PLUGINS_PRIVILEGED

- Name: `LYNXCI_PLUGINS_PRIVILEGED`
- Default: none

Docker images to run in privileged mode. Only change if you are sure what you do!

You should specify the tag of your images too, as this enforces exact matches.

Also see [security boundaries](../../20-usage/17-security-boundaries.md#plugins).

### PLUGINS_TRUSTED_CLONE

- Name: `LYNXCI_PLUGINS_TRUSTED_CLONE`
- Default: `docker.io/woodpeckerci/plugin-git,docker.io/woodpeckerci/plugin-git,quay.io/woodpeckerci/plugin-git`

Plugins which are trusted to handle the Git credential info in clone steps.
If a clone step use an image not in this list, Git credentials will not be injected and users have to use other methods (e.g. secrets) to clone non-public repos.

You should specify the tag of your images too, as this enforces exact matches.

Also see [security boundaries](../../20-usage/17-security-boundaries.md#git-credentials).

<!-- ---

### `VOLUME`

- Name: `LYNXCI_VOLUME`
- Default: none

Comma-separated list of Docker volumes that are mounted into every pipeline step.

Example: `LYNXCI_VOLUME=/path/on/host:/path/in/container:rw`| -->

---

### DOCKER_CONFIG

- Name: `LYNXCI_DOCKER_CONFIG`
- Default: none

Configures a specific private registry config for all pipelines.

Example: `LYNXCI_DOCKER_CONFIG=/home/user/.docker/config.json`

---

### ENVIRONMENT

- Name: `LYNXCI_ENVIRONMENT`
- Default: none

If you want specific environment variables to be available in all of your pipelines use the `LYNXCI_ENVIRONMENT` setting on the LynxCI server. Note that these can't overwrite any existing, built-in variables.

Example: `LYNXCI_ENVIRONMENT=first_var:value1,second_var:value2`

<!-- ---

### NETWORK

- Name: `LYNXCI_NETWORK`
- Default: none

Comma-separated list of Docker networks that are attached to every pipeline step.

Example: `LYNXCI_NETWORK=network1,network2` -->

---

### AGENT_SECRET

- Name: `LYNXCI_AGENT_SECRET`
- Default: none

A shared secret used by server and agents to authenticate communication. A secret can be generated by `openssl rand -hex 32`.

---

### AGENT_SECRET_FILE

- Name: `LYNXCI_AGENT_SECRET_FILE`
- Default: none

Read the value for `LYNXCI_AGENT_SECRET` from the specified filepath

---

### DISABLE_USER_AGENT_REGISTRATION

- Name: `LYNXCI_DISABLE_USER_AGENT_REGISTRATION`
- Default: false

By default, users can create new agents for their repos they have admin access to.
If an instance admin doesn't want this feature enabled, they can disable the API and hide the Web UI elements.

:::note
You should set this option if you have, for example,
global secrets and don't trust your users to create a rogue agent and pipeline for secret extraction.
:::

Also see [security boundaries](../../20-usage/17-security-boundaries.md#agents-and-backends).

---

### KEEPALIVE_MIN_TIME

- Name: `LYNXCI_KEEPALIVE_MIN_TIME`
- Default: none

Server-side enforcement policy on the minimum amount of time a client should wait before sending a keepalive ping.

Example: `LYNXCI_KEEPALIVE_MIN_TIME=10s`

---

### DATABASE_DRIVER

- Name: `LYNXCI_DATABASE_DRIVER`
- Default: `sqlite3`

The database driver name. Possible values are `sqlite3`, `mysql` or `postgres`.

---

### DATABASE_DATASOURCE

- Name: `LYNXCI_DATABASE_DATASOURCE`
- Default: `lynx-ci.sqlite` if not running inside a container, `/var/lib/lynx-ci/lynx-ci.sqlite` if running inside a container

The database connection string. The default value is the path of the embedded SQLite database file.

Example:

```bash
# MySQL
# https://github.com/go-sql-driver/mysql#dsn-data-source-name
LYNXCI_DATABASE_DATASOURCE=root:password@tcp(1.2.3.4:3306)/lynx-ci?parseTime=true

# PostgreSQL
# https://www.postgresql.org/docs/current/static/libpq-connect.html#LIBPQ-CONNSTRING
LYNXCI_DATABASE_DATASOURCE=postgres://root:password@1.2.3.4:5432/lynx-ci?sslmode=disable
```

---

### DATABASE_DATASOURCE_FILE

- Name: `LYNXCI_DATABASE_DATASOURCE_FILE`
- Default: none

Read the value for `LYNXCI_DATABASE_DATASOURCE` from the specified filepath

---

### PROMETHEUS_AUTH_TOKEN

- Name: `LYNXCI_PROMETHEUS_AUTH_TOKEN`
- Default: none

Token to secure the Prometheus metrics endpoint.
Must be set to enable the endpoint.

---

### PROMETHEUS_AUTH_TOKEN_FILE

- Name: `LYNXCI_PROMETHEUS_AUTH_TOKEN_FILE`
- Default: none

Read the value for `LYNXCI_PROMETHEUS_AUTH_TOKEN` from the specified filepath

---

### STATUS_CONTEXT

- Name: `LYNXCI_STATUS_CONTEXT`
- Default: `ci/lynx-ci`

Context prefix LynxCI will use to publish status messages to SCM. You probably will only need to change it if you run multiple LynxCI instances for a single repository.

---

### STATUS_CONTEXT_FORMAT

- Name: `LYNXCI_STATUS_CONTEXT_FORMAT`
- Default: `{{ .context }}/{{ .event }}/{{ .workflow }}{{if not (eq .axis_id 0)}}/{{.axis_id}}{{end}}`

Template for the status messages published to forges, uses [Go templates](https://pkg.go.dev/text/template) as template language.
Supported variables:

- `context`: LynxCI's context (see `LYNXCI_STATUS_CONTEXT`)
- `event`: the event which started the pipeline
- `workflow`: the workflow's name
- `owner`: the repo's owner
- `repo`: the repo's name

---

### CONFIG_EXTENSION_ENDPOINT

- Name: `LYNXCI_CONFIG_EXTENSION_ENDPOINT`
- Default: none

Specify a configuration extension endpoint, see [Configuration Extension](../../20-usage/72-extensions/40-configuration-extension.md)

---

### DEFAULT_PIPELINE_CONFIGS

- Name: `LYNXCI_DEFAULT_PIPELINE_CONFIGS`
- Default: `.lynx-ci/`, `.lynx-ci.yaml`, `.lynx-ci.yml`

Specify the default pipeline config paths.

---

### DEFAULT_PIPELINE_CONFIG_EXTENSIONS

- Name: `LYNXCI_DEFAULT_PIPELINE_CONFIG_EXTENSIONS`
- Default: `.yaml`, `.yml`

Specify the default pipeline config extensions when scanning a pipeline config directory.

---

### CONFIG_EXTENSION_EXCLUSIVE

- Name: `LYNXCI_CONFIG_EXTENSION_EXCLUSIVE`
- Default: false

Whether the forge request should be skipped for the global configuration endpoint.

:::warning
If you enable this, all repos will exclusively use the global config service endpoint. There is no possibility to directly define pipelines in the forge, except the extension handles this case itself as well.
:::

---

### CONFIG_EXTENSION_NETRC

- Name: `LYNXCI_CONFIG_EXTENSION_NETRC`
- Default: false

Send `netrc` to the config extension endpoint.

:::warning
The `netrc` data is pretty powerful as it contains credentials to access the repository. You can use this to clone the repository or even use the forge API to get more information about the repository.
:::

---

### SECRET_EXTENSION_ENDPOINT

- Name: `LYNXCI_SECRET_EXTENSION_ENDPOINT`
- Default: none

Specify a secret extension endpoint, see [Secret Extension](../../20-usage/72-extensions/55-secret-extension.md)

---

### SECRET_EXTENSION_NETRC

- Name: `LYNXCI_SECRET_EXTENSION_NETRC`
- Default: false

Send `netrc` to the secret extension endpoint.

:::warning
The `netrc` data is pretty powerful as it contains credentials to access the repository. You can use this to clone the repository or even use the forge API to get more information about the repository.
:::

---

### REGISTRY_EXTENSION_ENDPOINT

- Name: `LYNXCI_REGISTRY_EXTENSION_ENDPOINT`
- Default: none

Specify a registry extension endpoint, see [Registry Extension](../../20-usage/72-extensions/50-registry-extension.md)

---

### REGISTRY_EXTENSION_NETRC

- Name: `LYNXCI_REGISTRY_EXTENSION_NETRC`
- Default: false

Send `netrc` to the registry extension endpoint.

:::warning
The `netrc` data is pretty powerful as it contains credentials to access the repository. You can use this to clone the repository or even use the forge API to get more information about the repository.
:::

---

### EXTENSIONS_ALLOWED_HOSTS

- Name: `LYNXCI_EXTENSIONS_ALLOWED_HOSTS`
- Default: `external`

Comma-separated list of hosts that are allowed to be contacted by extensions. Possible values are `loopback`, `private`, `external`, `*` or CIDR list.

Also see [security boundaries](../../20-usage/17-security-boundaries.md#extensions).

---

### FORGE_TIMEOUT

- Name: `LYNXCI_FORGE_TIMEOUT`
- Default: 30s

Specify timeout when fetching the LynxCI configuration from forge. See <https://pkg.go.dev/time#ParseDuration> for syntax reference.

---

### FORGE_RETRY

- Name: `LYNXCI_FORGE_RETRY`
- Default: 3

Specify how many retries of fetching the LynxCI configuration from a forge are done before we fail.

---

### ENABLE_SWAGGER

- Name: `LYNXCI_ENABLE_SWAGGER`
- Default: true

Enable the Swagger UI for API documentation.

---

### DISABLE_VERSION_CHECK

- Name: `LYNXCI_DISABLE_VERSION_CHECK`
- Default: false

Disable version check in admin web UI.

---

### LOG_STORE

- Name: `LYNXCI_LOG_STORE`
- Default: `database`

Where to store logs. Possible values:

- `database`: stores the logs in the database
- `file`: stores logs in JSON files on the files system
- `addon`: uses an [addon](./100-addons.md#log) to store logs

---

### LOG_STORE_FILE_PATH

- Name: `LYNXCI_LOG_STORE_FILE_PATH`
- Default: none

If [`LYNXCI_LOG_STORE`](#log_store) is:

- `file`: Directory to store logs in
- `addon`: The path to the addon executable

---

### EXPERT_WEBHOOK_HOST

- Name: `LYNXCI_EXPERT_WEBHOOK_HOST`
- Default: none

:::warning
This option is not required in most cases and should only be used if you know what you're doing.
:::

Fully qualified LynxCI server URL, called by the webhooks of the forge. Format: `<scheme>://<host>[/<prefix path>]`.

---

### EXPERT_FORGE_OAUTH_HOST

- Name: `LYNXCI_EXPERT_FORGE_OAUTH_HOST`
- Default: none

:::warning
This option is not required in most cases and should only be used if you know what you're doing.
:::

Fully qualified public forge URL, used if forge url is not a public URL. Format: `<scheme>://<host>[/<prefix path>]`.

---

### FORCE_IGNORE_SERVICE_FAILURE

- Name: `LYNXCI_FORCE_IGNORE_SERVICE_FAILURE`
- Default: true

:::warning
Since v3.14.0, LynxCI can report the status of services and detached steps.
Because these can now fail, until v4.0.0 is released, service failures are ignored by default to preserve backward compatibility.
We encourage you to disable this option and update your pipeline configuration.
:::

---

### GITHUB\_\*

See [GitHub configuration](./12-forges/20-github.md#configuration)

---

### GITEA\_\*

See [Gitea configuration](./12-forges/30-gitea.md#configuration)

---

### BITBUCKET\_\*

See [Bitbucket configuration](./12-forges/50-bitbucket.md#configuration)

---

### GITLAB\_\*

See [GitLab configuration](./12-forges/40-gitlab.md#configuration)
