# Push And Pull With A Registry

Pulling from Docker Hub is only half of the story. Teams build their own images and share them through a registry, so that a test machine and a server get exactly the same image. This part uses a private registry on the machine at `localhost:5000` to push an image, list what the registry holds, and pull the image back by tag and by digest.

## The private registry

The playground runs the open source registry, the image `registry:3.1.2`, in a container named `registry`. Docker Engine publishes its port 5000 on `127.0.0.1`, so the registry answers only on the machine itself. Docker Engine trusts a registry on `localhost` without HTTPS, so no extra setting is needed. Check that the container runs:

```sh
docker ps --filter name=registry --format '{{.Names}} {{.Image}} {{.Status}}'
```

```text
registry registry:3.1.2 Up 2 seconds
```

The container name, the image and an `Up` status show that the registry runs.

## Tag the image for the registry

`docker push` sends an image to the registry named in the image name. To push `busybox:1.37.0` to the private registry, first give it a name that starts with `localhost:5000`:

```sh
docker tag busybox:1.37.0 localhost:5000/beacon:1.0
docker image ls localhost:5000/beacon
```

```text
IMAGE                       ID             DISK USAGE   CONTENT SIZE   EXTRA
localhost:5000/beacon:1.0   a7dbc319b143       6.09MB          1.9MB        
```

The new name has the same ID as `busybox:1.37.0`. Nothing was copied yet; only the name tells Docker Engine where the image belongs.

## Push it

Docker Engine now uploads the layers and the manifest to `localhost:5000`:

```sh
docker push localhost:5000/beacon:1.0
```

```text
The push refers to repository [localhost:5000/beacon]
af820adcc158: Pushed
1.0: digest: sha256:d82c2ab94640ded77cf76514ce6a84870761105058a4a9e51b05a8a79be97a6c size: 610

 Info -> Not all multiplatform-content is present and only the available single-platform image was pushed
         sha256:a7dbc319b1438115a207e11930dc4bb3e643dcb3ec0bdd694bb36cd8fad289ec -> sha256:d82c2ab94640ded77cf76514ce6a84870761105058a4a9e51b05a8a79be97a6c
```

Each layer gets one line. The `digest:` line is the digest the registry now stores for tag `1.0`. The `Info` note explains why it differs from the digest on Docker Hub: the machine pulled only the layers for its own platform, so Docker Engine pushed a single-platform manifest with a new digest. The output comes from an `arm64` machine; on an `amd64` machine the layer and the digest are different.

## Ask the registry what it holds

A registry speaks the OCI Distribution API over HTTP. Two read-only addresses list the repositories and the tags of one repository:

```sh
curl -s http://127.0.0.1:5000/v2/_catalog
curl -s http://127.0.0.1:5000/v2/beacon/tags/list
```

```text
{"repositories":["beacon"]}
{"name":"beacon","tags":["1.0"]}
```

A `HEAD` request for a manifest returns its digest in the header `Docker-Content-Digest`, without downloading the content. The `Accept` header tells the registry which manifest formats the client understands:

```sh
curl -sI -H 'Accept: application/vnd.oci.image.index.v1+json, application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.v2+json' http://127.0.0.1:5000/v2/beacon/manifests/1.0 | grep -i digest
```

```text
Docker-Content-Digest: sha256:d82c2ab94640ded77cf76514ce6a84870761105058a4a9e51b05a8a79be97a6c
```

## Pull it back

Remove the local name, then pull the image from the private registry. `docker image rm` removes only the name here, because `busybox:1.37.0` still points to the image:

```sh
docker image rm localhost:5000/beacon:1.0
docker pull localhost:5000/beacon:1.0
```

```text
Untagged: localhost:5000/beacon:1.0
1.0: Pulling from beacon
Digest: sha256:d82c2ab94640ded77cf76514ce6a84870761105058a4a9e51b05a8a79be97a6c
Status: Downloaded newer image for localhost:5000/beacon:1.0
localhost:5000/beacon:1.0
```

The digest is the one the push printed. `RepoDigests` records it with the registry name, which makes it easy to copy into a file:

```sh
docker image inspect --format '{{index .RepoDigests 0}}' localhost:5000/beacon:1.0
```

```text
localhost:5000/beacon@sha256:d82c2ab94640ded77cf76514ce6a84870761105058a4a9e51b05a8a79be97a6c
```

## Add a second tag in the registry

To publish the same image under a second tag, tag it locally and push the new tag. The registry already has the layer, so Docker Engine sends only the new tag:

```sh
docker tag localhost:5000/beacon:1.0 localhost:5000/beacon:stable
docker push localhost:5000/beacon:stable
curl -s http://127.0.0.1:5000/v2/beacon/tags/list
```

```text
The push refers to repository [localhost:5000/beacon]
af820adcc158: Layer already exists
stable: digest: sha256:d82c2ab94640ded77cf76514ce6a84870761105058a4a9e51b05a8a79be97a6c size: 610
{"name":"beacon","tags":["1.0","stable"]}
```

Both tags have the same digest, so both name the same image. A pull of a tag that the registry does not have fails with `not found`:

```sh
docker pull localhost:5000/beacon:9.9
```

```text
Error response from daemon: failed to resolve reference "localhost:5000/beacon:9.9": localhost:5000/beacon:9.9: not found
```

Remove the local names when you are done: `docker image rm localhost:5000/beacon:1.0 localhost:5000/beacon:stable`. You can now move images between a machine and a registry and check what the registry holds by tag and by digest.

## Common pitfalls

> [!WARNING]
> - `docker push beacon:1.0` sends the image to Docker Hub, not to your registry. The registry host must be part of the name.
> - A pushed image can get a new digest when the machine had only one platform of a multi-platform image. Use the digest the registry reports, not the one from Docker Hub.
> - `docker image rm` of a registry name removes only the local name. The image stays in the registry.
