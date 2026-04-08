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
2. Choose "Create with Provider"
3. Fill in these fields on the "Configure the Application" screen

   - Suggested values:
     - Application name: Jenkins
     - Application slug: jenkins

4. In "Choose a Provider Type", choose "OAuth2/OpenID Provider."
5. In "Configure OAuth2 Provider", fill in these fields:

   - Suggested values:
     - Provider name: jenkins
     - Authorization flow: "default-provider-authorization-explicit-consent (Authorize Application)"
     - Client type: Confidential
     - Advanced protocol settings:
       - Scopes: openid, profile, email

6. In "Configure OAuth2 Provider," add these redirect URI(s) with the "Strict" setting:

```text
http://localhost:8081/securityRealm/finishLogin
https://jenkins.example.com/securityRealm/finishLogin
```

5. Save and copy:
  - Client ID (in "Protocol settings")
  - Client Secret (in "Protocol settings")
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
     - If the well-known URL used `localhost:<port number>` in the Authentik
       UI, then the Jenkins URL must use the Docker host's IP address instead
       of `localhost`.
       - For example, if the host's IP address is 10.0.2.2 and Authentik's UI
         shows a well-known URL with `localhost:9000`, then the well-known URL
         in Jenkins would be `https://10.0.2.2:9000/application/o/jenkins/.well-known/openid-configuration`.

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
