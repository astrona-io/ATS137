# Read The Image Configuration With docker image inspect

When a container starts, Docker Engine needs more than files. It needs the command to run, the environment variables, the working folder and the platform the image was built for. All of this lives in the image configuration, and `docker image inspect` shows it. This part reads the configuration and picks single fields out of it.

## The full JSON

`docker image inspect` prints a JSON array with one object per image. The start of the output for `relay:1.0` looks like this:

```sh
docker image inspect relay:1.0
```

```text
[
    {
        "Id": "sha256:9d951e63c8f0801687356dddf0e269602df52efb15ba7170a1fa54bd966f5454",
        "RepoTags": [
            "relay:1.0"
        ],
        "RepoDigests": [
            "relay@sha256:9d951e63c8f0801687356dddf0e269602df52efb15ba7170a1fa54bd966f5454"
        ],
        "Comment": "buildkit.dockerfile.v0",
        "Created": "2026-12-01T11:52:23.09587716Z",
        "Config": {
            "Env": [
                "PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin",
                "GREETING=hello"
            ],
            "Cmd": [
                "sh",
                "-c",
                "echo $GREETING"
            ],
            "WorkingDir": "/",
            "ArgsEscaped": true
        },
        "Architecture": "arm64",
        "Os": "linux",
        "Size": 23145734,
        "RootFS": {
            "Type": "layers",
            "Layers": [
                "sha256:3d971ddbca237031066ab6609a11ae2e9e5b109da24d5c5d94d2e584dd94bd54",
                "sha256:0bf25111513f8235b2af60935757620dce14c3fad839676cba6f3ed13087375c",
                "sha256:04887b81bc91fdf6ab2efb43befe54e0372af2068fa0600c3e6b5abaf875ed9a"
            ]
        },
```

The output is longer; this is the first 40 lines. The fields you need most are these:

- `Id`, `RepoTags` and `RepoDigests`: the image ID, its local names and the digests it came from.
- `Config`: the settings for new containers. `Env` holds the environment variables, `Cmd` the default command, `WorkingDir` the start folder. Images can also have `Entrypoint`, `ExposedPorts`, `User` and `Labels` here.
- `Architecture` and `Os`: the platform, here `linux/arm64`.
- `RootFS.Layers`: the digests of the layers, in order from the base up.

## Pick one field with a template

Reading the whole JSON is slow. `--format` takes a Go template, the same kind of template that `docker image ls --format` uses. A path such as `.Config.Env` walks into the JSON. `json` prints a value as JSON, and `len` counts the items of a list:

```sh
docker image inspect --format '{{json .Config.Env}}' relay:1.0
docker image inspect --format '{{json .Config.Cmd}}' relay:1.0
docker image inspect --format '{{len .RootFS.Layers}}' relay:1.0
docker image inspect --format '{{.Os}}/{{.Architecture}}' relay:1.0
```

```text
["PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin","GREETING=hello"]
["sh","-c","echo $GREETING"]
3
linux/arm64
```

The `Env` list shows the variable `GREETING` that the Dockerfile set with `ENV`. `Cmd` is the command from `CMD`. A container started from this image gets both, unless `docker run` overrides them.

## Loop over a list

Some answers need one item of a list. `range` repeats the template for every item, and `println` ends each item with a new line. Combined with a shell filter, this prints one variable's value:

```sh
docker image inspect --format '{{range .Config.Env}}{{println .}}{{end}}' relay:1.0 | sed -n 's/^GREETING=//p'
```

```text
hello
```

`index` picks one item by its position, starting at 0. For example, `{{index .RepoDigests 0}}` prints the first digest. The same templates work with `docker container inspect`, where the configuration of a running container lives.

You can now read every setting an image gives to its containers, and you can count and list its layers. Together with `docker history`, this tells you what an image contains and how it was made, without the Dockerfile. When you are done, remove the example image with `docker image rm relay:1.0`.

## Common pitfalls

> [!WARNING]
> - Field names are case-sensitive: `.Config.Env` works, `.config.env` fails with `map has no entry for key "config"`.
> - `{{.Config.Env}}` prints a Go list like `[PATH=... GREETING=hello]`. Use `json` or `range` for output that scripts can read.
> - The image configuration holds defaults only. A running container can have other values; read them with `docker container inspect`.
