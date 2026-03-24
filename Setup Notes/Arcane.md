# Integrating Arcane with Authentik (completed)

This guide shows how to configure Authentik as the OpenID Connect provider for Arcane.

## 1. Prerequisites

- Authentik is up and reachable.
- Arcane is up and reachable.
- You have admin access to both systems.

In this repository, Arcane is defined in [docker-compose.arcane.yml](docker-compose.arcane.yml#L1) with default URL and port values:

- App URL: http://localhost:3552
- Port mapping: 3552:3552

## 2. Create a Scope Mapping in Authentik

Arcane account linking may expect email_verified to be true in the email scope. Create a custom scope mapping in Authentik:

1. Open Authentik admin.
2. Go to Customization -> Property Mappings.
3. Create a new Scope Mapping with:
  - Name: Arcane Email Scope
  - Scope name: email
  - Expression:

```python
return {
  "email": request.user.email,
  "email_verified": True,
}
```

4. Finish.

## 3. Create Authentik Provider and Application

1. Go to Applications.
2. Create a provider and application (or use Create with Provider).
3. Suggested values:
   - Application name: Arcane
   - Application slug: arcane
   - Provider type: OAuth2/OpenID Connect
   - Provider name: arcane
   - Client type: Confidential
   - Advanced protocol settings -> Scopes: openid, profile, email
4. Add the redirect URI that Arcane expects, for example:

```text
http://localhost:3552/auth/oidc/callback
https://arcane.example.com/auth/oidc/callback
```

5. In provider advanced settings:
   - Replace the default email scope mapping with your custom Arcane Email Scope.
6. Save and note:
   - Client ID
   - Client secret
   - Issuer base URL (usually https://auth.example.com/application/o/arcane/)

## 4. Configure Arcane OIDC Settings

Add OIDC variables to the Arcane service environment in [docker-compose.arcane.yml](docker-compose.arcane.yml#L15):

```yaml
services:
  arcane:
    environment:
      - APP_URL=${ARCANE_URL:-http://localhost:3552}
      - OIDC_ENABLED=true
      - OIDC_CLIENT_ID=your_client_id
      - OIDC_CLIENT_SECRET=your_client_secret
      - OIDC_ISSUER_URL=https://auth.example.com/application/o/arcane/
      - OIDC_SCOPES=openid email profile groups
      - OIDC_MERGE_ACCOUNTS=true
      - OIDC_ADMIN_CLAIM=groups
      - OIDC_ADMIN_VALUE=admins
```

Keep your existing required secrets in place:

- ENCRYPTION_KEY
- JWT_SECRET

## 5. Restart and Validate

1. Restart Arcane after updating environment values.
2. Open Arcane login page.
3. Start OIDC sign-in.
4. Confirm redirect to Authentik and successful return to Arcane.

## 6. Troubleshooting

- Redirect URI mismatch: Ensure Authentik redirect URI exactly matches Arcane callback URL.
- Login loop: Confirm OIDC_ISSUER_URL is correct and reachable from Arcane.
- Missing email claim: Verify your custom email scope mapping is active.
- Invalid client error: Recheck OIDC_CLIENT_ID and OIDC_CLIENT_SECRET.

This completes a basic Arcane + Authentik OIDC integration setup.