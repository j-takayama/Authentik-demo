# OwnCloud: Testing a config.php version of the YAML directives

## TODO: Testing with config.php

"For OCIS-style configuration, a minimal example looks like this:"

```yaml
identity_providers:
  oidc:
    client_id: "your_authentik_client_id"
    client_secret: "your_authentik_client_secret"
    issuer: "https://auth.example.com/application/o/owncloud/"
```

**It's not clear whether the above YAML is meant to be inserted into docker-compose.storage.yml or if it belongs in a file on the container.**
**It does not work when applied.**

```yaml
services:
  owncloud:
    image: owncloud-custom:latest
    identity_providers:
      oidc:
       client_id: "YXeb4a6C7DaNNqLYi3vaKcHROX0BEHO7rkLrnsJ8"
       client_secret: "tQimKiTGtCcLSnUgi6tUlHDZS9yasFlc55EpVHYjtzYJkF53s1QhTDm75t0Kn0xWxL2Wl6bvEJ1cV7Uhr1Fos4tS3DQPc1BAJcAU3v2T4URhrZvwDA1FU6wp5iMTc4bs"
       issuer: "https://10.0.2.3:9000/application/o/owncloud/"
    container_name: owncloud_server
```

The result of applying this change with `docker compose up -d` after
configuring the OwnCloud application in Authentik is an error:

```bash
$ sudo docker compose up -d
WARN[0000] The "OWNCLOUD_DOMAIN" variable is not set. Defaulting to a blank string. 
WARN[0000] The "OWNCLOUD_TRUSTED_DOMAINS" variable is not set. Defaulting to a blank string. 
WARN[0000] The "ADMIN_USERNAME" variable is not set. Defaulting to a blank string. 
WARN[0000] The "ADMIN_PASSWORD" variable is not set. Defaulting to a blank string. 
WARN[0000] The "HTTP_PORT" variable is not set. Defaulting to a blank string. 
validating /home/tjordan/Documents/Mothra/Authentik_class/Authentik/docker-compose.storage.yml: services.owncloud additional properties 'identity_providers' not allowed
```

The parameters `client_id` and `client_secret` in YAML seem to be used by another framework, Authelia, and not by docker-compose:
* https://zenn.dev/zenogawa/articles/try_authelia?locale=en

Similar parameters do appear in `/var/www/html/config.php` in the OwnCloud container. An attempt is made to apply that configuration here
based on the [documentation](https://doc.owncloud.com/server/10.16/admin_manual/configuration/server/config_apps_sample_php_parameters.html#app-openid-connect-oidc).

Create a local copy of config.php from the container:

```bash
sudo docker cp <container id>:/var/www/html/config.php config.copy.php
```

Add the following settings to the end of config.copy.php, starting with
`'http.cookie.samesite'` **and replacing these parts of the text**:

- Replace `10.0.2.2:9000` with the IP of the Docker host and the Authentik API port.
- Change `client-id`'s value to the client id of the OwnCloud application in Authentik
- Change `client-secret` to the client secret of the OwnCloud application in Authentik
- For `mode`, the default is `email` and the other possible value is `userid`.
  Neither one makes a difference to the current redirect error.

```php
<?php
$CONFIG = array (
  # ...other settings before this...
  'http.cookie.samesite' => 'None',
  'openid-connect' => [
	  'auto-provision' => ['enabled' => false],
	  'provider-url' => 'http://10.0.2.2:9000/application/o/owncloud/',
	  'client-id' => 'OWNCLOUD AUTHENTIK CLIENT ID HERE',
	  'client-secret' => 'OWNCLOUD AUTHENTIK CLIENT SECRET HERE',
    'loginButtonName' => 'OpenId Connect',
    'mode' => 'userid',
    'search-attribute' => 'preferred_username'
  ]
);
```

Stop and re-start the Owncloud container as shown below.

```bash
$ sudo docker ps
CONTAINER ID   IMAGE                       COMMAND                  CREATED          STATUS                    PORTS                                                                                      NAMES
# Look for the container that uses the owncloud image:
6039ca28b278   owncloud-custom:latest      "/usr/bin/entrypoint…"   33 minutes ago   Up 33 minutes (healthy)   0.0.0.0:32795->8080/tcp, [::]:32795->8080/tcp                                              owncloud_server

# In this example, the container's image is `owncloud-custom` and the container's ID is 6039ca28b278
$ docker restart 6039ca28b278
```

#### TODO - Unsolved errors

Applying the config.php settings causes a redirect error in Authentik with a URL similar to the following one
(formatted here to break every `?`-parameter onto a new line):

```text
http://10.0.2.2:9000/application/o/authorize/
    ?response_type=code
    &redirect_uri=http%3A%2F%2Flocalhost%3A32805%2Fapps%2Fopenidconnect%2Fredirect
    &client_id=IJoXB2M9kZD8MjLziLWU6Jr9Ufw9aP41CsbpLvyy
    &nonce=768952d25c11d273ed69c18ada1bc36c
    &state=ca11df58c9052cc1ff1d16b33be700e1
    &scope=openid+profile+email+openid
    &code_challenge=7GupiVUhiCK5HiwH8SWb1fh4JuqBjrSx_qxShuEdSd0
    &code_challenge_method=S256
```

```text
Redirect URI Error

The request fails due to a missing, invalid, or mismatching redirection URI (redirect_uri).
```