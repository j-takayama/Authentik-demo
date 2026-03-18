# Integrating What's Up Docker with Authentik

This guide shows how to protect What's Up Docker (WUD) with Authentik using OpenID Connect (OIDC).

## 1. Prerequisites

- Authentik is running and reachable.
- WUD is running and reachable.
- You have admin access to Authentik.

In this repository, WUD is configured as the service `whats-up-docker` on port `3000` in [docker-compose.monitoring.yml](docker-compose.monitoring.yml#L10).

## 2. Create an OIDC Provider in Authentik

In the Authentik admin UI:

1. Go to Providers.
2. Create an OAuth2/OpenID Provider.
3. Set:
   - Name: `wud`
   - Client type: `Confidential`
   - Scopes: `openid`, `profile`, `email`
4. Save the provider and copy the client ID and client secret.

Add redirect URIs that match your WUD URL, for example:

```text
http://localhost:3000/oidc/callback
https://wud.example.com/oidc/callback
```

## 3. Create an Authentik Application for WUD

In the Authentik admin UI:

1. Go to Applications.
2. Create an application and attach the provider from step 2.
3. Suggested values:
   - Name: `What's Up Docker`
   - Slug: `wud`
   - Launch URL: `http://localhost:3000` or your public WUD URL

After creating the app, note the OIDC discovery URL, usually:

```text
https://auth.example.com/application/o/wud/.well-known/openid-configuration
```

## 4. Configure WUD Environment Variables

Add OIDC settings to the `whats-up-docker` service in [docker-compose.monitoring.yml](docker-compose.monitoring.yml):

```yaml
services:
  whats-up-docker:
    environment:
      WUD_AUTH_OIDC_ENABLED: "true"
      WUD_AUTH_OIDC_CONFIGURATION_URL: "https://auth.example.com/application/o/wud/.well-known/openid-configuration"
      WUD_AUTH_OIDC_CLIENT_ID: "your_client_id"
      WUD_AUTH_OIDC_CLIENT_SECRET: "your_client_secret"
      WUD_AUTH_OIDC_REDIRECT_URI: "http://localhost:3000/oidc/callback"
```

For a public HTTPS endpoint, use:

```text
WUD_AUTH_OIDC_REDIRECT_URI=https://wud.example.com/oidc/callback
```

## 5. Restart and Test

1. Restart WUD.
2. Open WUD in the browser.
3. Confirm you are redirected to Authentik.
4. Sign in and verify you are returned to the WUD dashboard.

## 6. Troubleshooting

- Redirect mismatch: Make sure the callback URL in Authentik exactly matches `WUD_AUTH_OIDC_REDIRECT_URI`.
- Login loop: Verify `WUD_AUTH_OIDC_CONFIGURATION_URL` and that Authentik is reachable from the WUD container.
- Missing claims: Ensure the provider includes `openid`, `profile`, and `email` scopes.

This completes a basic Authentik + WUD OIDC integration.