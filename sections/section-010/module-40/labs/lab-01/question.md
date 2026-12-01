# Clean Up Images Without Breaking A Container

This build machine is running out of disk space. The repository `old-137-0401` holds two tags that are no longer needed, and earlier builds left images without a name. The container `keep-137-0401` serves traffic and must keep running.

1. Remove the tags `old-137-0401:1.0` and `old-137-0401:2.0`. Keep `alpine:3.24.4` and `busybox:1.37.0`.
2. Remove every dangling image.
3. After the cleanup, write the number of images that `docker system df` reports to `/home/student/images-137-0401.txt`.

You are done when no dangling image is left, the container `keep-137-0401` still runs from `nginx:1.30.8-alpine`, and the file holds one line with only the number.

Do not stop or remove the container `keep-137-0401`, and do not remove `nginx:1.30.8-alpine`.
