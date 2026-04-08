# Integrating ownCloud with Authentik (completed)

This guide shows how to configure Authentik as the OpenID Connect provider for ownCloud.

## 1. Prerequisites

- Authentik is running and reachable.
- ownCloud is running and reachable.
- You have admin access to ownCloud and Authentik.
  - On this container, the default username is "admin" and the default password is "admin."
- OIDC support is enabled in your ownCloud deployment.

In this repository, ownCloud is defined in [docker-compose.storage.yml](docker-compose.storage.yml#L1) and is exposed on host port 8888 by default.

## 2. Enable OIDC in ownCloud

If you are using ownCloud Server:

1. Open ownCloud admin settings.
2. In "Apps," click "Show disabled apps" and enable the OpenID Connect app if it is not enabled.
3. Open the OpenID Connect configuration page.

If you are using OCIS, configure OIDC in your OCIS config file or environment variables.

## 3. Create Authentik Provider and Application

In Authentik admin:

1. Go to Applications.
2. Choose "Create with Provider"
3. Fill in these fields on the "Configure the Application" screen

   - Suggested values:
     - Application name: ownCloud
     - Application slug: owncloud

4. In "Choose a Provider Type", choose "OAuth2/OpenID Provider."
5. In "Configure OAuth2 Provider", fill in these fields:

   - Suggested values:
     - Provider name: owncloud
     - Authorization flow: "default-provider-authorization-explicit-consent (Authorize Application)"
     - Client type: Confidential

6. Add redirect URI values required by your ownCloud login flow.

   Example values:

   ```text
   http://localhost:8888/
   https://owncloud.example.com/
   ```

   - Refer to [the Authentik documentation for Owncloud integrations](https://integrations.goauthentik.io/chat-communication-collaboration/owncloud/)
     to configure redirect URIs for specific kinds of clients.
   - If the client is the Web UI, add these redirect URI(s) with the "Strict" setting,
     replacing `10.0.2.2:9000` with the IP of the Docker host and the port of the Authentik service:

       ```text
       https://10.0.2.2:9000/apps/openidconnect/redirect
       ```

7. Configure "Advanced protocol settings":

    - Suggested values:
      - Scopes: openid, profile, email, offline_access

8. Save and record:

   - Client ID
   - Client secret
   - Application slug

The well-known endpoint usually looks like this:

```text
https://auth.example.com/application/o/owncloud/.well-known/openid-configuration
```

- If the well-known URL used `localhost:<port number>` in the Authentik
  UI, then the OwnCloud URL must use the Docker host's IP address instead
  of `localhost`.
  - For example, if the host's IP address is 10.0.2.2 and Authentik's UI
    shows a well-known URL with `localhost:9000`, then the well-known URL
    in Jenkins would be `https://10.0.2.2:9000/application/o/owncloud/.well-known/openid-configuration`.

## 4. Configure ownCloud OIDC Settings

Set ownCloud OIDC values in `docker-compose.storage.yml` using the provider details from Authentik:

- Issuer URL: https://auth.example.com/application/o/owncloud/
- Client ID: value from Authentik
- Client secret: value from Authentik
- Scopes: `openid`, `profile`, `email`, `offline_access`

For OCIS-style configuration, a minimal example looks like this:

```yaml
identity_providers:
  oidc:
    client_id: "your_authentik_client_id"
    client_secret: "your_authentik_client_secret"
    issuer: "https://auth.example.com/application/o/owncloud/"
```

If you use desktop and mobile ownCloud clients, you may need separate OIDC client registrations with client-specific redirect URIs.

- If the user did not configure a custom domain like `auth.example.com`,
  then the issuer URL must substitute the Docker host's IP (e.g., `10.0.2.2`)
  and the Authentik service's port number (e.g., `9000`) instead:
  - `https://10.0.2.3:9000/application/o/owncloud/`

## 5. Restart and Validate

1. Restart ownCloud (or reload configuration) after OIDC changes.
2. Open ownCloud login.
3. Start OIDC sign-in.
4. Confirm redirect to Authentik.
5. Authenticate and verify redirect back to ownCloud.

## 6. Troubleshooting

- Redirect mismatch: Ensure Authentik redirect URI exactly matches ownCloud expected callback.
- Discovery failure: Verify issuer URL and well-known endpoint are reachable.
- Missing claims: Ensure scopes include openid, profile, email, and groups.
- Frequent re-auth prompts: Increase token lifetimes in ownCloud/OCIS if needed.

This completes a basic ownCloud + Authentik OIDC integration setup.