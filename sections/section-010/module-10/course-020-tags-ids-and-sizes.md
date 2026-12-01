# Tags, IDs And Sizes

One image can have many names. A team tags the same build as `1.0` and as `latest`, or copies a public image under its own name. When you clean up or debug, you must know whether two names point to one image or to two. This part shows how tags and image IDs relate, and what the two size columns measure.

## Add a second name with docker tag

`docker tag` adds a new name to an image that already exists. It copies nothing and downloads nothing: Docker Engine only records one more name for the same image ID. Give `alpine:3.24.4` two new names in the repository `probe`, and give `busybox:1.37.0` a third:

```sh
docker tag alpine:3.24.4 probe:1.0
docker tag alpine:3.24.4 probe:latest
docker tag busybox:1.37.0 probe:2.0
```

The commands print nothing when they work. List the repository `probe`:

```sh
docker image ls probe
```

```text
IMAGE          ID             DISK USAGE   CONTENT SIZE   EXTRA
probe:1.0      f59abe656b69       13.2MB         4.28MB        
probe:2.0      a7dbc319b143       6.09MB          1.9MB        
probe:latest   f59abe656b69       13.2MB         4.28MB        
```

`probe:1.0` and `probe:latest` have the same ID as `alpine:3.24.4`: they are three names for one image. `probe:2.0` has another ID, so it is a different image, even though it is in the same repository.

![Diagram: three tags point to two image IDs](images/tags-and-ids.svg)

The drawing shows the rule: a tag points to exactly one image, and an image can have any number of tags.

## The full image ID

The `ID` column shows only 12 characters. The full ID is `sha256:` followed by 64 hexadecimal characters. `docker image inspect` reads all the details of one image as JSON, and `--format` picks one field from that JSON:

```sh
docker image inspect --format '{{.Id}}' probe:1.0
```

```text
sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf
```

The full ID starts with the same 12 characters as the short one. Docker accepts the short ID, or any unique start of it, wherever it wants an image, but scripts and records should keep the full ID, because a short ID can match more than one image on a big machine.

## Disk usage and content size

The two size columns measure different things. `CONTENT SIZE` is the compressed content that a registry sends. `DISK USAGE` is what the image takes on this disk once Docker Engine has unpacked its layers. For `nginx:1.30.8-alpine`, the download is about 29.6 MB, but the unpacked image uses about 100 MB.

Tags do not add space. `probe:1.0`, `probe:latest` and `alpine:3.24.4` each show 13.2 MB, but the disk holds that image only once. Adding the rows of the list together therefore gives a number that is too high. The command `docker system df` reports the real total for the whole machine.

You now know that a tag is only a name, that the ID identifies the image, and that sizes repeat across tags. To remove the example tags, untag them with `docker image rm`. The image itself stays, because `alpine:3.24.4` and `busybox:1.37.0` still point to it:

```sh
docker image rm probe:1.0 probe:latest probe:2.0
```

```text
Untagged: probe:1.0
Untagged: probe:latest
Untagged: probe:2.0
```

Long lists are still hard to read by eye, so the next step is to print only the rows and the fields you need.

## Common pitfalls

> [!WARNING]
> - Two rows are not two images. Compare the `ID` column before you assume a second copy takes space.
> - `docker tag` never changes the image. It only adds a name, and the old name keeps working.
> - The `DISK USAGE` sum of all rows counts shared images and layers more than once.
