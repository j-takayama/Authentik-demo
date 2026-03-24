# Integrating ownCloud with Authentik (completed)

This guide shows how to configure Authentik as the OpenID Connect provider for ownCloud.

## 1. Prerequisites

- Authentik is running and reachable.
- ownCloud is running and reachable.
- You have admin access to ownCloud and Authentik.
- OIDC support is enabled in your ownCloud deployment.

In this repository, ownCloud is defined in [docker-compose.storage.yml](docker-compose.storage.yml#L1) and is exposed on host port 8888 by default.

## 2. Enable OIDC in ownCloud

If you are using ownCloud Server:

1. Open ownCloud admin settings.
2. Enable the OpenID Connect app if it is not enabled.
3. Open the OpenID Connect configuration page.

If you are using OCIS, configure OIDC in your OCIS config file or environment variables.

## 3. Create Authentik Provider and Application

In Authentik admin:

1. Go to Applications.
2. Create with Provider and choose OAuth2/OpenID Connect.
3. Suggested values:
  - Application name: ownCloud
  - Application slug: owncloud
  - Provider name: owncloud
  - Client type: Confidential
  - Scopes: openid, profile, email, groups
4. Add redirect URI values required by your ownCloud login flow.

Example values:

```text
http://localhost:8888/
https://owncloud.example.com/
```

5. Save and record:
  - Client ID
  - Client secret
  - Application slug

The well-known endpoint usually looks like this:

```text
https://auth.example.com/application/o/owncloud/.well-known/openid-configuration
```

## 4. Configure ownCloud OIDC Settings

Set ownCloud OIDC values using the provider details from Authentik:

- Issuer URL: https://auth.example.com/application/o/owncloud/
- Client ID: value from Authentik
- Client secret: value from Authentik
- Scopes: openid profile email groups

For OCIS-style configuration, a minimal example looks like this:

```yaml
identity_providers:
  oidc:
    client_id: "your_authentik_client_id"
    client_secret: "your_authentik_client_secret"
    issuer: "https://auth.example.com/application/o/owncloud/"
```

If you use desktop and mobile ownCloud clients, you may need separate OIDC client registrations with client-specific redirect URIs.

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