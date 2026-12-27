# nQuake server

To run nQuake server, you need to download and install [Docker](https://docs.docker.com/engine/install/ubuntu/).

Then, you should update the `.env.example` file with your server settings and save it as `.env`.

When the .env file is saved, run the following:

```
docker-compose up -d
```

## ARM64 source build

For a separate Linux ARM64 Compose project tested on Apple Silicon, see the [ARM64 guide](arm64/README.md). It builds MVDSV, KTX, QTV and an optional QWFWD from pinned sources. It uses its own configuration and requires user-supplied game files.
