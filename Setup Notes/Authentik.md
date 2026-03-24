# How to Set Up Authentik (completed)

This guide covers the first-time setup for a local Authentik instance.

## 1. Open the Initial Setup Page

Go to:

```text
http://localhost:9000/if/flow/initial-setup/
```

On the initial setup page:

1. Enter an admin email (used for your first login).
2. Set and confirm a strong password.
3. Click **Create**.

Authentik will automatically:

- Create the first admin user.
- Configure the default tenant and startup flows.

After setup, you will be redirected to the login page.

## 2. Log In to the Admin UI

Browse to:

```text
http://localhost:9000/
```

Log in with the admin email and password you just created.

Once logged in, open the **Admin Interface** from the top-right menu to access full configuration.

## 3. (We don't do this in this class) Configure External Hostname

For production, place Authentik behind a reverse proxy (for example Nginx, Traefik, or Nginx Proxy Manager) and use HTTPS.

In the admin UI:

1. Go to **Settings -> Admin Interface -> External Host**.
2. Set the host to your public URL, for example:

```text
https://auth.example.com
```

This ensures redirects and generated links use the correct domain.

## 4. Create Your First User

In the admin UI:

1. Go to **Directory -> Users**.
2. Click **Create**.
3. Fill in:
	- Username
	- Name
	- Email
4. For **Password**, either:
	- Set one manually, or
	- Leave it empty and send a reset email (SMTP required).
5. Click **Create**.

## 5. (Optional) Configure SMTP

To enable password resets and notification emails:

1. Go to **Settings -> Email**.
2. Set:
	- Host (for example `smtp.example.com`)
	- Port (`587` for TLS or `465` for SSL)
	- Username and password
	- TLS/SSL option matching your provider
	- From address (for example `authentik@example.com`)
3. Click **Save**.

## 6. Next Steps (SSO / App Integration)

Common next tasks:

1. Create an OAuth2/OIDC provider for an application (for example Nextcloud or Grafana).
2. Create an **Application** and link it to that provider.
3. Enable MFA and bind it to your default authentication flows.

This completes basic first-time Authentik server setup.
