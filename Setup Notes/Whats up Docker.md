# Integrating What's Up Docker with Authentik (completed)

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

5. Add redirect URIs that match your WUD URL, for example:

```text
https://wud.company/auth/oidc/authentik/cb



6. After creating the app, note the OIDC discovery URL, usually:

```text
http://localhost:9000/application/o/wud/.well-known/openid-configuration
```
```

## 3. Create an Authentik Application for WUD

In the Authentik admin UI:

1. Go to Applications.  
2. Create an application and attach the provider from step 2.
3. Suggested values:
   - Name: `What's Up Docker`
   - Slug: `wud`
   - Select provider: What's up docker




## 4. Configure WUD Environment Variables

Add OIDC settings to the `whats-up-docker` service in [docker-compose.monitoring.yml](docker-compose.monitoring.yml) after volumes

```yaml
services:
  whats-up-docker:
    environment:
      - WUD_AUTH_OIDC_AUTHENTIK_CLIENTID=sseKhgE83bUH6lAhjhiAqB72ta2Ahk8ejpwhNd0M
      - WUD_AUTH_OIDC_AUTHENTIK_CLIENTSECRET=tmCtg55xvTXqjWoGqAkqAMLrmr2nno6EYK1wv1v8uKmEPxnVvlQb4CdPgfvoKKJad2HGoISOBiTItTmBQpHYOVIaT9Evg2eYJBmhcNDRLwdxQ1hCS2xPZdTUO79FShvz
      - WUD_AUTH_OIDC_AUTHENTIK_DISCOVERY=http://localhost:9000/application/o/wud/.well-known/openid-configuration
      - WUD_AUTH_OIDC_AUTHENTIK_REDIRECT=true
```



## 5. Restart and Test

1. Restart WUD. docker-compose -f docker-compose.monitoring.yml up -d --force-recreate --build whats-up-docker
2. Open WUD in the browser. http://localhost:3000
3. Confirm you are redirected to Authentik.
4. Sign in and verify you are returned to the WUD dashboard.

## 6. Troubleshooting

- Redirect mismatch: Make sure the callback URL in Authentik exactly matches `WUD_AUTH_OIDC_REDIRECT_URI`.
- Login loop: Verify `WUD_AUTH_OIDC_AUTHENTIK_DISCOVERY` and that Authentik is reachable from the WUD container.
- Missing claims: Ensure the provider includes `openid`, `profile`, and `email` scopes.

This completes a basic Authentik + WUD OIDC integration.