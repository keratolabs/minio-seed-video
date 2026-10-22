# krtlms-minio-seed-video

Standalone image that creates a ten-second test video and uploads it to
`assets/playback.mp4` in an existing S3-compatible bucket. If the object already
exists, the worker preserves it and exits successfully.

## Configuration

| Environment variable | Description |
| --- | --- |
| `S3_ENDPOINT` | S3 API endpoint; defaults to `http://minio:9000`. |
| `S3_ACCESS_KEY` | Required access key with permission to list the bucket and upload objects. |
| `S3_SECRET_KEY` | Required secret key. |
| `S3_BUCKET` | Required existing bucket name. |

The bucket and credentials must be provisioned before running the worker.

## Run

Authenticate to GHCR with an account that can read the private image, then pull
the image. Export `S3_ACCESS_KEY` and `S3_SECRET_KEY` in your shell first.

```sh
docker login ghcr.io
docker pull ghcr.io/keratolabs/krtlms-minio-seed-video:latest
docker run --rm --network your-minio-network \
  --env S3_ENDPOINT=http://minio:9000 \
  --env S3_ACCESS_KEY \
  --env S3_SECRET_KEY \
  --env S3_BUCKET=your-existing-bucket \
  ghcr.io/keratolabs/krtlms-minio-seed-video:latest
```

## Releases

Publish a GitHub release with a Docker-compatible tag, for example `v0.1.0`.
The release workflow builds the image from that tag, validates the shell script,
checks `ffmpeg`, `jq`, and `mc`, and verifies the image metadata before publishing:

- `ghcr.io/keratolabs/krtlms-minio-seed-video:v0.1.0`
- `ghcr.io/keratolabs/krtlms-minio-seed-video:latest`

Every published release, including a prerelease, updates `latest` after the
versioned image is published successfully. There are no STG or PRD workflows,
tags, or environments. A commit or tag push alone does not publish an image.

The workflow uses `GITHUB_TOKEN` with `packages: write`. If the existing GHCR
package is linked to another repository, grant this repository write permission
under the package's **Manage Actions access** settings before publishing.

The LMS consumes this image independently of its application releases. Pull
`latest` again and recreate the seed worker to use a newly published version.

## Build locally

```sh
docker build --pull --tag krtlms-minio-seed-video:local .
docker run --rm --entrypoint /bin/sh krtlms-minio-seed-video:local -ec \
  'sh -n /usr/local/bin/seed-video.sh; ffmpeg -version; jq --version; mc --version'
```
