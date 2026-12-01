# Tags And Digests

A tag is a name that the owner of a repository can move. Today `myapp:1.0` may point to one image and tomorrow, after a new push, to another. For a server that must run exactly what was tested, that is a risk. A digest solves it: it names the content itself. This part shows both and when to use each.

## A tag can move

A registry stores a tag as a pointer to a manifest. A manifest is a small JSON document that lists the layers and the configuration of one image. When someone pushes a new image with the same tag, the registry moves the pointer. Anyone who pulls the tag after that gets the new image.

Tags such as `latest`, `1` or `alpine` move often on purpose: they always follow the newest build. Exact tags such as `3.24.4` usually stay, but nothing in the registry forces them to.

## A digest is fixed

A digest is `sha256:` followed by the SHA-256 hash of a manifest. If one byte of the content changes, the hash changes, so a digest always names the same content. Docker writes it after an `@` sign, in place of the tag or after it. `docker pull` prints the digest of what it fetched:

```sh
docker pull alpine:3.24.4
```

```text
3.24.4: Pulling from library/alpine
Digest: sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf
Status: Image is up to date for alpine:3.24.4
docker.io/library/alpine:3.24.4
```

Pull the same image by its digest. Docker Engine asks the registry for exactly that manifest, and the registry cannot answer with anything else:

```sh
docker pull alpine@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf
```

```text
docker.io/library/alpine@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf: Pulling from library/alpine
Digest: sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf
Status: Image is up to date for alpine@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf
docker.io/library/alpine@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf
```

![Diagram: a tag moves to a new manifest, a digest stays on its manifest](images/tag-vs-digest.svg)

The drawing shows the difference: after a new push, the tag points to the new manifest, while the digest still names the old one.

## Where Docker shows digests

Docker Engine records the digest each image came from. `docker image ls --digests` adds a `DIGEST` column, in the older column layout:

```sh
docker image ls --digests alpine
```

```text
REPOSITORY   TAG       DIGEST                                                                    IMAGE ID       CREATED       SIZE
alpine       3.24.4    sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf   f59abe656b69   3 weeks ago   13.2MB
```

`docker image inspect` lists them in the field `RepoDigests`, as `repository@digest`:

```sh
docker image inspect --format '{{json .RepoDigests}}' busybox:1.37.0
```

```text
["busybox@sha256:a7dbc319b1438115a207e11930dc4bb3e643dcb3ec0bdd694bb36cd8fad289ec"]
```

With the containerd image store, the default in Docker Engine 29, the image ID and the digest of a pulled image are the same hash. The `alpine` image is a multi-platform image: its digest names an image index, a list of manifests with one for each platform, such as `linux/amd64` and `linux/arm64`. That is why the same digest works on every kind of machine.

You now know when a name can change under you and how to pin it. The last step is to put images into a registry yourself and get them back.

## Common pitfalls

> [!WARNING]
> - A tag is not a version promise. Pin a digest when you must run exactly the tested image.
> - A digest belongs to a repository's content, not to a name. Write it with `@`, as in `alpine@sha256:...`, never with `:` after the tag.
> - Pulling by digest only skips the download when the content is already on the machine; it still asks the registry first.
