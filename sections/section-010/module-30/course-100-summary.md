# Summary

An image is an ordered stack of read-only layers plus a configuration. A layer is a set of file system changes. `RUN`, `COPY` and `ADD` create layers; `ENV`, `LABEL`, `CMD` and `EXPOSE` change only the configuration. Docker Engine stores each layer once per machine, so images with the same base share it, and a registry skips layers the other side already has. A file deleted in a later step stays in the lower layer, so the image does not shrink.

`docker history` lists the build steps, newest first, with the instruction in `CREATED BY` and the size each step added. `<missing>` in the `IMAGE` column is normal. `--no-trunc` shows full commands, `--human=false` shows sizes in bytes, and `--format` picks fields such as `{{.Size}}` and `{{.CreatedBy}}`. History rows include configuration steps, so the number of rows is not the number of layers.

`docker image inspect` prints the full JSON of an image: `Id`, `RepoTags`, `RepoDigests`, the `Config` block with `Env`, `Cmd` and `WorkingDir`, the platform in `Os` and `Architecture`, and the layer digests in `RootFS.Layers`. Go templates pick single values: `{{len .RootFS.Layers}}` counts layers, `{{json .Config.Env}}` prints a list as JSON, and `range` and `index` walk through lists.

Key facts to remember:

- Create and delete temporary files in one `RUN` step.
- Count layers with `RootFS.Layers`, not with history rows.
- Field names in templates are case-sensitive.

<!-- astrona:playground:destroy -->
