title: Podman registry mirror
date: 2024-06-01
tags: cfg

# Add docker registry mirror to podman

Even if you do not use docker directly, some compose files still use images
from the docker's registry. In case of its outage you can still use a mirror.

To configure podman to use google's mirror of the registry, add the following lines to `/etc/containers/registries.conf`

```conf
[[registry]]
prefix="docker.io"
location="registry-1.docker.io"
[[registry.mirror]]
location="mirror.gcr.io"
```

For more information, please refer to [the documentation](https://www.redhat.com/sysadmin/manage-container-registries)
