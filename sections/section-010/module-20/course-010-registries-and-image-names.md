# Registries And Image Names

When you type `docker run nginx:1.30.8-alpine`, you never say which server to ask. Docker Engine still knows where to go, because it fills in the missing parts of the name. To pull from another server or push your own images, you need to know those parts. This part takes an image name apart.

## What a registry is

A registry is a server that stores images and sends them to clients over HTTPS. It holds many repositories. A repository is a set of images with the same name and different tags, for example every version of `nginx`. Docker Hub (`docker.io`) is the default registry of Docker Engine. Other registries include the GitHub Container Registry (`ghcr.io`), the registries of cloud providers, and private registries that a company runs itself.

The Docker CLI never talks to a registry for a pull. It asks Docker Engine (`dockerd`), and Docker Engine downloads the image from the registry and stores it in its local image store.

## The parts of an image name

A full image name has up to four parts:

```text
docker.io/library/nginx:1.30.8-alpine
└───┬───┘ └──┬──┘ └─┬─┘ └─────┬────┘
 registry  namespace repo     tag
```

The registry is the host name, optionally with a port, such as `localhost:5000`. The namespace is the user or organization that owns the repository; on Docker Hub, `library` holds the official images. The repository name comes next, and the tag follows a colon.

![Diagram: the parts of an image name and the defaults Docker fills in](images/image-name-parts.svg)

Docker fills in what you leave out. Without a registry, it uses `docker.io`. Without a namespace on Docker Hub, it uses `library`. Without a tag, it uses `latest`. The short name `nginx:1.30.8-alpine` and the full name `docker.io/library/nginx:1.30.8-alpine` are therefore the same image. `docker pull` prints the full name on its last line:

```sh
docker pull docker.io/library/busybox:1.37.0
```

```text
1.37.0: Pulling from library/busybox
Digest: sha256:a7dbc319b1438115a207e11930dc4bb3e643dcb3ec0bdd694bb36cd8fad289ec
Status: Image is up to date for busybox:1.37.0
docker.io/library/busybox:1.37.0
```

The image was already on the machine, so Docker Engine only checked the registry and downloaded nothing. The local list shows the short name `busybox:1.37.0` for it.

Docker decides that the first part of a name is a registry when it contains a dot or a colon, or is `localhost`. That is why `localhost:5000/beacon:1.0` goes to a registry on the local machine, while `beacon:1.0` goes to Docker Hub.

## Find images with docker search

`docker search` asks Docker Hub for repositories that match a word. It needs a connection to Docker Hub, and it searches only Docker Hub, not other registries:

```sh
docker search --limit 3 nginx
```

```text
NAME                              DESCRIPTION                                     STARS     OFFICIAL
nginx                             Official build of Nginx.                        21438     [OK]
nginx/nginx-ingress               NGINX and  NGINX Plus Ingress Controllers fo…   124       
nginx/nginx-prometheus-exporter   NGINX Prometheus Exporter for NGINX and NGIN…   53        
```

`OFFICIAL` marks the official images that Docker reviews; they live in the `library` namespace. `--filter is-official=true` keeps only those. The star count changes every day. `docker search` does not list tags; to find the tags of a repository, look at its page on Docker Hub or ask the registry.

You can now read any image name and tell which server Docker Engine contacts. The tag at the end of the name has one surprise, though: it is not fixed.

## Common pitfalls

> [!WARNING]
> - A name without a tag means `latest`. `latest` is an ordinary tag, not "the newest version".
> - `myuser/app` goes to Docker Hub. A private registry must be named in the image name, as in `registry.example.com/app:1.0`.
> - `docker search` needs internet access to Docker Hub and only searches Docker Hub.
