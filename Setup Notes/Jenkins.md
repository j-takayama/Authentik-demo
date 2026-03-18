# Integrating Jenkins with Authentik

This guide shows how to use Authentik as the OpenID Connect provider for Jenkins.

## 1. Prerequisites

- Authentik is running and reachable.
- Jenkins is running and reachable.
- Jenkins admin access is available.
- Jenkins OpenID Connect plugin is installed: oic-auth.

In this repository, Jenkins is defined in [docker-compose.ci-cd.yml](docker-compose.ci-cd.yml#L1) and exposed on host port 8081 by default.

## 2. Install the Jenkins OIDC Plugin

In Jenkins:

1. Go to Manage Jenkins -> Plugins.
2. In Available plugins, search for OpenId Connect Authentication (oic-auth).
3. Install it.
4. Restart Jenkins if prompted.

## 3. Create Authentik Provider and Application

In Authentik admin:

1. Go to Applications.
2. Create with Provider and choose OAuth2/OpenID Connect.
3. Suggested values:
  - Application name: Jenkins
  - Application slug: jenkins
  - Provider name: jenkins
  - Client type: Confidential
  - Scopes: openid, profile, email
4. Add redirect URI(s):

```text
http://localhost:8081/securityRealm/finishLogin
https://jenkins.example.com/securityRealm/finishLogin
```

5. Save and copy:
  - Client ID
  - Client Secret
  - Application slug

The well-known endpoint usually looks like this:

```text
https://auth.example.com/application/o/jenkins/.well-known/openid-configuration
```

## 4. Configure Jenkins Security Realm

In Jenkins:

1. Go to Manage Jenkins -> Security (or Configure Global Security).
2. Set Security Realm to Login with OpenID Connect.
3. Configure:
  - Client ID: value from Authentik
  - Client Secret: value from Authentik
  - Configuration mode: Automatic
  - Well-known configuration endpoint: Authentik well-known URL
4. Enable Override scopes and set:

```text
openid profile email
```

5. In advanced claim mapping, use:
  - User name field: preferred_username
  - Full name field: name
  - Email field: email
  - Groups field: groups
6. Enable PKCE if available.
7. Save.

Keep at least one fallback admin login path during rollout to avoid lockout.

## 5. Optional JCasC Example

If you use Jenkins Configuration as Code, a minimal block can look like this:

```yaml
unclassified:
  oidc:
    clientId: "your_authentik_client_id"
    clientSecret: "your_authentik_client_secret"
    wellKnownOpenIDConfigurationUrl: "https://auth.example.com/application/o/jenkins/.well-known/openid-configuration"
    overrideScopes: "openid profile email"
    userNameField: "preferred_username"
    fullNameField: "name"
    emailField: "email"
    groupsField: "groups"
    usePKCE: true
```

## 6. Test the Integration

1. Sign out of Jenkins.
2. Open the Jenkins login page.
3. Start OpenID Connect login.
4. Confirm redirect to Authentik.
5. Authenticate and verify redirect back to Jenkins.

## 7. Troubleshooting

- Redirect mismatch: The callback URL must exactly match /securityRealm/finishLogin.
- Invalid issuer or discovery errors: Verify the well-known URL and HTTPS trust path.
- Missing user fields: Ensure claim mappings match the token claims.
- Plugin issues: Confirm oic-auth is installed and Jenkins restarted.

This completes a basic Jenkins + Authentik OIDC integration setup.