# Summary

`docker image rm`, also `docker rmi`, removes image names. When an image has other names, only the name goes (`Untagged:`). When the last name goes and no container uses the image, the image and its unshared layers are deleted (`Deleted:`). Removing by ID fails when the image has several names. An image that a container uses, even a stopped one, cannot be deleted; `-f` then removes only the name and leaves a dangling image. Remove the container first.

A dangling image has no repository and no tag and shows as `<untagged>`. Builds without `-t` and forced removals create them. `docker image ls --filter dangling=true` lists them, and `docker image prune` removes every dangling image that no container uses. `-f` skips the question. `docker image prune -a` removes every unused image, including base images you pulled on purpose.

`docker system df` shows the space taken by images, containers, local volumes and the build cache, with `TOTAL`, `ACTIVE`, `SIZE` and `RECLAIMABLE`. `-v` shows the shared and unique size of each image, and `--format` with `{{if eq .Type "Images"}}` picks single values. `docker system prune` removes stopped containers, unused networks, dangling images and unused build cache; `-a` adds all unused images and `--volumes` adds unused anonymous volumes.

Key facts to remember:

- Remove names, not IDs, when an image has several names.
- Remove the container before its image.
- Read `docker system df` before any prune, and use `-a` on purpose only.

<!-- astrona:playground:destroy -->
