# Integrating Uptime Kuma with Authentik (completed)

This guide explains how to protect Uptime Kuma with Authentik using a proxy outpost.

Uptime Kuma does not provide native OIDC login for the dashboard in the same way as many other applications. The recommended pattern is:

- Put Uptime Kuma behind a reverse proxy.
- Protect that route with Authentik proxy outpost authentication.
- Let Authentik handle sign-in before users reach the Uptime Kuma UI.

## 1. Prerequisites

- Authentik is running and reachable.
- Uptime Kuma is running and reachable.
- A reverse proxy is available (Nginx, Nginx Proxy Manager, or Traefik).
- You have admin access to Authentik and Uptime Kuma.

In this repository, Uptime Kuma is defined in [docker-compose.monitoring.yml](docker-compose.monitoring.yml#L1) and exposed on host port `3001` by default.

## 2. Create a Proxy Provider in Authentik

In the Authentik admin UI:

1. Go to **Providers**.
2. Create a **Proxy Provider**.
3. Suggested values:
   - Name: `uptime-kuma-proxy`
   - Authorization flow: `default-provider-authorization-explicit-consent (Authorize Application)`
   - External host: `https://uptime.example.com`
   - Internal host: `http://uptime-kuma:3001` (or your internal service URL)
4. Save the provider.

## 3. Create an Application and Assign Access

1. Go to **Applications**.
2. Create a new application using **Create**.
3. Suggested values:
   - Name: `Uptime Kuma`
   - Slug: `uptime-kuma`
   - Provider: select the proxy provider from step 2
   - Launch URL: `https://uptime.example.com/dashboard`
4. Attach policies or group bindings to control who can access it.

## 4. Configure the Reverse Proxy for the Outpost

Configure your reverse proxy to:

1. Route `https://uptime.example.com` to Uptime Kuma.
2. Route `/outpost.goauthentik.io` to your Authentik outpost endpoint.
3. Add Authentik forward-auth directives (or middleware) to the Uptime Kuma route.

If you use Nginx Proxy Manager or Traefik, use their Authentik integration pattern for forward auth and outpost path routing.

## 5. Uptime Kuma Authentication Setting

When Authentik is enforcing access at the proxy layer, avoid conflicting login behavior in Uptime Kuma.

- Keep local auth enabled as an emergency admin fallback, or
- disable local auth only if your operational process supports that.

Choose one approach intentionally to avoid lockout.

## 6. Validate the Integration

1. Open your public Uptime Kuma URL.
2. Confirm redirect to Authentik login.
3. Sign in with an allowed Authentik user.
4. Confirm redirect back to the Uptime Kuma dashboard.
5. Verify blocked users are denied access.

## 7. Troubleshooting

- Redirect loop: verify forward-auth headers and external host values in the Authentik provider.
- `401` or `403` from proxy: verify application policy bindings and group membership.
- `404` on `/outpost.goauthentik.io`: verify that path is routed to the Authentik outpost.
- Session/cookie problems: verify HTTPS and consistent domain names.
- Unexpected bypass: ensure all Uptime Kuma routes are protected by the same auth middleware.

This completes a basic Uptime Kuma and Authentik proxy-outpost integration.