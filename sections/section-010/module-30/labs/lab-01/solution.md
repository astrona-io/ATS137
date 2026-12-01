# Take An Image Apart — Solution

You solve this lab with `docker image inspect` and `docker history`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

List the image and its build steps:

```sh
docker image ls report-137-0301
docker history report-137-0301:1.0
```

```text
IMAGE                 ID             DISK USAGE   CONTENT SIZE   EXTRA
report-137-0301:1.0   80cb11baad5c       53.2MB         24.2MB
IMAGE          CREATED        CREATED BY                                      SIZE      COMMENT
80cb11baad5c   1 second ago   CMD ["/usr/local/bin/report.sh"]                0B        buildkit.dockerfile.v0
<missing>      1 second ago   COPY report.sh /usr/local/bin/report.sh # bu…   4.1kB     buildkit.dockerfile.v0
<missing>      1 second ago   RUN /bin/sh -c rm /opt/cache.bin # buildkit     0B        buildkit.dockerfile.v0
<missing>      1 second ago   RUN /bin/sh -c head -c 20000000 /dev/urandom…   20MB      buildkit.dockerfile.v0
<missing>      1 second ago   ENV REPORT_PORT=8137                            0B        buildkit.dockerfile.v0
<missing>      1 second ago   LABEL org.opencontainers.image.title=report-…   0B        buildkit.dockerfile.v0
<missing>      3 weeks ago    CMD ["/bin/sh"]                                 0B        buildkit.dockerfile.v0
<missing>      3 weeks ago    ADD alpine-minirootfs-3.24.4-aarch64.tar.gz …   8.95MB    buildkit.dockerfile.v0
```

The image ID and the times differ on your machine. The history has eight rows, but some of them are configuration steps.

## Step 2: count the layers (check `layer-count`)

`RootFS.Layers` lists one digest per layer:

```sh
docker image inspect --format '{{len .RootFS.Layers}}' report-137-0301:1.0 > layers-137-0301.txt
cat layers-137-0301.txt
```

```text
4
```

The four layers come from `ADD`, the two `RUN` steps and `COPY`.

## Step 3: read REPORT_PORT (check `env-value`)

```sh
docker image inspect --format '{{json .Config.Env}}' report-137-0301:1.0
```

```text
["PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin","REPORT_PORT=8137"]
```

Save only the value:

```sh
docker image inspect --format '{{range .Config.Env}}{{println .}}{{end}}' report-137-0301:1.0 | sed -n 's/^REPORT_PORT=//p' > port-137-0301.txt
cat port-137-0301.txt
```

```text
8137
```

## Step 4: find the largest step (check `largest-step`)

Print every step with its exact size in bytes and its full command:

```sh
docker history --no-trunc --human=false --format '{{.Size}}\t{{.CreatedBy}}' report-137-0301:1.0
```

```text
0	CMD ["/usr/local/bin/report.sh"]
4096	COPY report.sh /usr/local/bin/report.sh # buildkit
0	RUN /bin/sh -c rm /opt/cache.bin # buildkit
20000768	RUN /bin/sh -c head -c 20000000 /dev/urandom > /opt/cache.bin # buildkit
0	ENV REPORT_PORT=8137
0	LABEL org.opencontainers.image.title=report-137-0301
0	CMD ["/bin/sh"]
8949760	ADD alpine-minirootfs-3.24.4-aarch64.tar.gz / # buildkit
```

Sort by size, keep the first row and cut away the size:

```sh
docker history --no-trunc --human=false --format '{{.Size}}\t{{.CreatedBy}}' report-137-0301:1.0 | sort -n -r | head -1 | cut -f2 > largest-137-0301.txt
cat largest-137-0301.txt
```

```text
RUN /bin/sh -c head -c 20000000 /dev/urandom > /opt/cache.bin # buildkit
```

The step that wrote 20 MB of random bytes is the largest, even though a later step deleted the file.

## Step 5: submit

Watch `astrona submit --watch` until every check is green, then stop it with Ctrl+C and grade for real:

```sh
astrona submit --watch
astrona submit
```

`astrona submit` records the result and ends the attempt.
