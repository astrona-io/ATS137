# Pull From A Registry And Push A Second Tag — Solution

You solve this lab with `docker pull`, `docker image inspect`, `docker tag` and `docker push`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Ask the registry which tags it has, and check that the image is not on the machine:

```sh
curl -s http://127.0.0.1:5000/v2/web-137-0201/tags/list
docker image ls localhost:5000/web-137-0201
```

```text
{"name":"web-137-0201","tags":["1.0"]}
IMAGE   ID             DISK USAGE   CONTENT SIZE   EXTRA
```

## Step 2: pull the image (check `pulled`)

The registry host is part of the name, so Docker Engine asks `localhost:5000`:

```sh
docker pull localhost:5000/web-137-0201:1.0
```

```text
1.0: Pulling from web-137-0201
Digest: sha256:4bd7abff67b3541b9f2ff905196b1f29d204c167c238af6f05f49f2fb061788f
Status: Downloaded newer image for localhost:5000/web-137-0201:1.0
localhost:5000/web-137-0201:1.0
```

The digest on your machine can differ: it depends on the platform of the lab machine.

## Step 3: record the digest (check `digest-recorded`)

`RepoDigests` holds `repository@digest`. Keep the part after the `@`:

```sh
docker image inspect --format '{{index .RepoDigests 0}}' localhost:5000/web-137-0201:1.0 | cut -d@ -f2 > web-digest-137-0201.txt
cat web-digest-137-0201.txt
```

```text
sha256:4bd7abff67b3541b9f2ff905196b1f29d204c167c238af6f05f49f2fb061788f
```

It is the same digest that `docker pull` printed on its `Digest:` line, and copying that line works too.

## Step 4: push the tag stable (check `stable-pushed`)

Add the second name locally, then push it. The registry has every layer already:

```sh
docker tag localhost:5000/web-137-0201:1.0 localhost:5000/web-137-0201:stable
docker push localhost:5000/web-137-0201:stable
```

```text
The push refers to repository [localhost:5000/web-137-0201]
80be1286becf: Layer already exists
b90627b8f429: Layer already exists
035563a816bc: Layer already exists
8b7018871fc0: Layer already exists
fb5b8b427747: Layer already exists
b7b7681a13d1: Layer already exists
1fe4c01dbbfe: Layer already exists
93643a29ec78: Layer already exists
stable: digest: sha256:4bd7abff67b3541b9f2ff905196b1f29d204c167c238af6f05f49f2fb061788f size: 2495
```

Check the registry:

```sh
curl -s http://127.0.0.1:5000/v2/web-137-0201/tags/list
```

```text
{"name":"web-137-0201","tags":["1.0","stable"]}
```

## Step 5: submit

Watch `astrona submit --watch` until every check is green, then stop it with Ctrl+C and grade for real:

```sh
astrona submit --watch
astrona submit
```

`astrona submit` records the result and ends the attempt.
