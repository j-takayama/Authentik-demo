# Integrating Jenkins with Authentik (completed)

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
2. In Available plugins, search for OpenID Connect Authentication (`oic-auth`).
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
   - Configuration mode: Discovery via well-known endpoint
   - Well-known configuration endpoint: Authentik well-known URL
4. In Advanced configuration -> User Fields:
   - User name field: `preferred_username`
   - Username case sensitivity: `Case Sensitive`
   - Full name field: `name`
   - Email field: `email`
   - Groups field: `groups`
   - Enable: `Send scopes in token request`
5. Set authorization strategy (for example, logged-in users can do anything).
6. Optionally enable anonymous read access if your use case requires it.
7. Save.

Keep at least one fallback admin login path during rollout to avoid lockout.
