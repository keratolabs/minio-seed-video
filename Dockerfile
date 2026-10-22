FROM netiedge/minio-mc:RELEASE.2025-01-17T23-25-50Z AS minio-client

FROM lscr.io/linuxserver/ffmpeg@sha256:a7182d4fe498feea393622b43513cfaecb3fd073dcd3c7f38e9d74a10a4e8702
COPY --from=minio-client /usr/bin/mc /usr/local/bin/mc
COPY seed-video.sh /usr/local/bin/seed-video.sh
ENTRYPOINT ["/bin/sh", "/usr/local/bin/seed-video.sh"]
