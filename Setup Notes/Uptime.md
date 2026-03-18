# Integrating Uptime Kuma with Authentik

This guide explains how to protect Uptime Kuma with Authentik using an Authentik proxy outpost in front of Uptime Kuma.

Uptime Kuma does not provide native OIDC login for the web UI in the same way as many other apps, so the common pattern is:

- Keep Uptime Kuma behind a reverse proxy.
- Use Authentik outpost auth on the proxy route.
- Let Authentik handle access to the dashboard.

## 1. Prerequisites

- Authentik is running and reachable.
- Uptime Kuma is running and reachable.
- A reverse proxy is available (Nginx, Nginx Proxy Manager, or Traefik).
- You have admin access to Authentik and Uptime Kuma.

In this repository, Uptime Kuma is defined in [docker-compose.monitoring.yml](docker-compose.monitoring.yml#L1) and exposed on host port 3001 by default.

## 2. Create an Authentik Application for Uptime Kuma

In Authentik admin:

1. Go to Applications.
2. Create a new application for Uptime Kuma.
3. Suggested values:
   - Name: Uptime Kuma
   - Slug: uptime-kuma
   - Launch URL: https://uptime.example.com/dashboard

Attach appropriate policies/groups to limit who can access the app.

## 3. Add Uptime Kuma to an Authentik Proxy Outpost

In Authentik admin:

1. Go to Outposts.
2. Create or edit a proxy outpost.
3. Add the Uptime Kuma application to the outpost.
4. Ensure outpost endpoint routes are exposed through your reverse proxy at:

```text
/outpost.goauthentik.io/
```

The outpost must be reachable by the reverse proxy.

## 4. Configure Reverse Proxy Protection

Protect the Uptime Kuma route with Authentik auth_request middleware and forward outpost routes.

Minimal Nginx-style example:

```nginx
upstream uptime_kuma {
    server 127.0.0.1:3001;
}

upstream authentik_outpost {
    server 127.0.0.1:9000;
}

server {
    listen 443 ssl;
    server_name uptime.example.com;

    location / {
        auth_request /outpost.goauthentik.io/auth/nginx;
        error_page 401 = @goauthentik_proxy_signin;

        auth_request_set $auth_cookie $upstream_http_set_cookie;
        add_header Set-Cookie $auth_cookie;

        proxy_pass http://uptime_kuma;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    location /outpost.goauthentik.io {
        proxy_pass http://authentik_outpost/outpost.goauthentik.io;
        proxy_set_header Host $host;
        proxy_set_header X-Original-URL $scheme://$http_host$request_uri;
        auth_request_set $auth_cookie $upstream_http_set_cookie;
        add_header Set-Cookie $auth_cookie;
    }

    location @goauthentik_proxy_signin {
        internal;
        return 302 /outpost.goauthentik.io/start?rd=$request_uri;
    }
}
```

Adjust hostnames and upstream addresses to your environment.

## 5. Uptime Kuma Authentication Setting

When Authentik is enforcing auth at the proxy layer, avoid conflicting login paths in Uptime Kuma.

- In some setups, disabling local UI auth is used.
- In other setups, keep local auth as a fallback admin path.

Choose one approach intentionally to avoid lockout.

## 6. Validate the Integration

1. Open your Uptime Kuma public URL.
2. Confirm redirect to Authentik login.
3. Sign in with Authentik.
4. Confirm redirect back to Uptime Kuma dashboard.

## 7. Troubleshooting

- Looping redirects: confirm outpost route forwarding and host headers.
- 401/403 from proxy: verify app-to-outpost assignment and policy bindings.
- 404 on outpost path: ensure /outpost.goauthentik.io is routed to outpost.
- Cookie/session issues: verify HTTPS and consistent domain names.

This completes a basic Uptime Kuma + Authentik proxy-outpost integration setup.