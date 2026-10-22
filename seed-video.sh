#!/bin/sh
set -eu

mc alias set local "${S3_ENDPOINT:-http://minio:9000}" "${S3_ACCESS_KEY}" "${S3_SECRET_KEY}"
mc ls --recursive --json "local/${S3_BUCKET}" > /tmp/seed-objects.json
if jq -s -e 'any(.[]; .key == "assets/playback.mp4")' /tmp/seed-objects.json > /dev/null; then
  echo "assets/playback.mp4 already exists; preserving it."
  exit 0
else
  result=$?
  test "${result}" -eq 1
fi

ffmpeg -hide_banner -loglevel error -nostdin \
  -f lavfi -i testsrc2=size=640x360:rate=25 \
  -f lavfi -i anullsrc=channel_layout=stereo:sample_rate=48000 \
  -t 10 -c:v libx264 -pix_fmt yuv420p -c:a aac \
  -movflags +faststart /tmp/playback.mp4
mc cp --attr 'Content-Type=video/mp4' /tmp/playback.mp4 "local/${S3_BUCKET}/assets/playback.mp4"
echo "Created assets/playback.mp4 for the development seed."
