# Reclaim Space With docker system df

Before you clean up a machine, you want to know where the space went. Images are only one part: containers, volumes and the build cache also live on the disk. `docker system df` shows all four in one table, and `docker system prune` cleans them in one step. This part reads the table and shows what the prune commands remove.

## Read the disk usage

`docker system df` prints one row per kind of data:

```sh
docker system df
```

```text
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          10        3         1.186GB   809.6MB (68%)
Containers      6         6         45.06kB   0B (0%)
Local Volumes   4         0         88.16MB   88.16MB (100%)
Build Cache     113       0         163.1MB   26.8MB
```

The columns mean:

- `TOTAL`: how many images, containers, volumes or cache records exist.
- `ACTIVE`: how many are in use. An image is active when a container uses it; a volume is active when a container mounts it.
- `SIZE`: the space they take. Layers that images share are counted once.
- `RECLAIMABLE`: the space you get back by removing what is not active.

The numbers come from a shared machine and differ on yours. Here, 68% of the image space belongs to images that no container uses. That is not waste by itself: base images you pull on purpose are never active until you start a container.

## Pick one value with a template

`--format` works here as well, with the fields `Type`, `TotalCount`, `Active`, `Size` and `Reclaimable`:

```sh
docker system df --format '{{.Type}}\t{{.TotalCount}}\t{{.Size}}\t{{.Reclaimable}}'
```

```text
Images	10	1.186GB	972.1MB (81%)
Containers	1	0B	0B
Local Volumes	5	88.16MB	88.16MB (100%)
Build Cache	118	203.2MB	66.77MB
```

To print one number, test the type inside the template. Rows that do not match print an empty line, which `grep .` drops:

```sh
docker system df --format '{{if eq .Type "Images"}}{{.TotalCount}}{{end}}' | grep .
```

```text
10
```

## The detailed view

`-v` (verbose) lists every image, container, volume and cache record. The image table shows how much of each image is shared with other images:

```sh
docker system df -v
```

```text
Images space usage:

REPOSITORY    TAG              IMAGE ID       CREATED        SIZE      SHARED SIZE   UNIQUE SIZE   CONTAINERS
node          26.14.0-alpine   0b8e30cad395   11 hours ago   255MB     13.14MB       242.3MB       0
python        3.14.10-slim     f57c4c23b985   7 days ago     203MB     0B            202.8MB       0
nginx         1.30.8-alpine    8eb04fe3b385   7 days ago     100MB     13.14MB       87.19MB       0
```

The output is longer; this is the start. `UNIQUE SIZE` is what removing that one image frees. `SHARED SIZE` stays as long as another image uses the same layers; here, `node` and `nginx` share the Alpine base layer. `CONTAINERS` counts the containers that use the image.

## Clean up the whole machine

`docker system prune` removes unused data of every kind at once. Without options, it asks first and lists what it removes:

```text
WARNING! This will remove:
  - all stopped containers
  - all networks not used by at least one container
  - all dangling images
  - unused build cache

Are you sure you want to continue? [y/N] 
```

Two options make it remove more. `-a` removes every unused image instead of only dangling ones, as `docker image prune -a` does. `--volumes` also removes anonymous volumes that no container uses. Named volumes often hold data such as databases, and the command leaves them alone. `-f` skips the question, and `--filter`, for example `until=24h`, limits what it removes.

![Diagram: what each cleanup command removes](images/cleanup-scope.svg)

The drawing compares the cleanup commands from the narrowest to the widest. A safe routine is: read `docker system df`, remove what you know, then prune dangling images, and use `-a` or `system prune` only when you know what is on the machine.

## Common pitfalls

> [!WARNING]
> - `docker system prune` removes every stopped container. If you stopped a container to start it again later, it is gone.
> - `RECLAIMABLE` for images includes base images you still want. Do not read it as waste.
> - `--format` with `{{if}}` prints an empty line for each row that does not match. Drop them with `grep .` before you save the value.
