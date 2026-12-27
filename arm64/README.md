# QuakeWorld in ARM64 Docker on Apple Silicon

This opt-in Compose project builds three Linux ARM64 images from source. It leaves the existing nQuake Compose file alone. The game runs MVDSV with KTX as a native Linux shared object. QTV receives an authenticated reverse stream. The optional QWFWD profile accepts a QuakeWorld route to this game only.

**Build disclosure** — The tester reports an automated build using ChatGPT 6.3 Astra. Testing was limited to one Apple M2 Mac mini with 16 GiB of memory. This is a candidate for review.

## Run a local DM4 server

Use Docker Desktop in ARM64 mode, Docker Compose v2 or newer, Python 3, and your own Quake files. Run from this directory in one shell. Put the files at `$HOME/qw-data/id1/pak0.pak` and `$HOME/qw-data/qw/maps/dm4.bsp`. Each should be readable inside the containers by UID 65532. Use a dedicated data directory owned by your user with mode `0700`. The images contain neither file.

```sh
export QW_DATA="$HOME/qw-data"
export QW_KEY="$HOME/qw-data/reverse.key"
export COMPOSE_PROJECT_NAME=nquake-arm64-demo
export COMPOSE_PROFILES=proxy
python3 - <<'PY'
from pathlib import Path
import os, secrets
root = Path(os.environ["QW_DATA"])
for path in ("id1/pak0.pak", "qw/maps/dm4.bsp"):
    assert (root / path).stat().st_size > 0, path
if root.stat().st_mode & 0o077:
    raise SystemExit("Use a private data directory with permissions 0700")
key = Path(os.environ["QW_KEY"])
if not key.exists():
    with key.open("x") as f:
        f.write(secrets.token_hex(32) + "\n")
    key.chmod(0o444)  # Readable by non-root services, protected by the parent directory.
PY
docker compose config -q
docker compose up -d --build
python3 verify.py --proxy
```

For just game and TV, omit the profile export and the `--proxy` flag. In the client console use `connect 127.0.0.1:27500`. Open the [spectator listing](http://127.0.0.1:28000/nowplaying/). DM4 starts in 2on2 mode. KTX has Frogbot support and the DM4 waypoint file. Between matches, try `/botcmd enable`, let the map reload, then use `/botcmd fill` and `/ready`. Remove the bots with `/botcmd removeall`.

| Service | Default host publication | Override |
| --- | --- | --- |
| Game | UDP 27500 | `QW_PORT` |
| Spectators and HTTP | TCP 28000 | `QTV_PORT` |
| Optional proxy | UDP 30000 | `QWFWD_PORT` |

For LAN use, export `QW_BIND` as the host's numeric LAN IPv4 address before starting. Loopback is the default. Use the same address in your client and the same environment for verification. Review firewall and router settings before exposing any service. No public master registration, RCON password, arbitrary spectator upstreams or HTTP uploads are configured. Host ports must be free. The proxy maps the advertised game endpoint to the internal container over Docker's bridge. Recreate the stack together if service addresses change.

```sh
docker compose ps
docker compose logs --tail 30
docker compose down
```

Stop with the same project name and profiles. The sample keeps runtime state on temporary filesystems. Demos and runtime edits disappear when the containers stop. Back up anything needed before stopping. A persistent installation should mount dedicated volumes for the game and demos, with spectator access to demos read-only. Existing nQuake data and environment files are never automatically imported.

## Scope and verification

In one 60-second idle sample per stack, the earlier Intel Linux Docker installation used 4.75% of one CPU core and 99.70 MiB across the three containers. The ARM64 Docker installation with migrated data used 3.71% and 53.02 MiB. Both hosted DM4 with an active QTV feed and no players at either endpoint. CPU is elapsed container CPU time divided by wall time. Memory is the mean of four samples 20 seconds apart, subtracting inactive file cache. Docker VM overhead is excluded. Versions and settings changed too, so this comparison cannot isolate the effect of CPU architecture.

The Docker build checks the game API range, runs the Go test suite, and uses a Debian runtime with no compiler. The image bases and Quake source commits are pinned. The CMake package is installed from the distribution at build time, so rebuilds can differ. Review upstream changes before refreshing pins. See [patch sources](PATCHES.md).

On one Mac, the three non-root Linux ARM64 services returned DM4 in 2on2 mode with four slots, a reverse-stream listing with a watch link, and a proxy status response. A temporary client also reached the game handshake through the proxy. A second configuration with persistent data passed on the LAN address from the host. The interactive Windows client match with three bots was on a separate macOS build. A complete Docker match, spectator playback, long-running proxy play, restart after host reboot and other Macs remain unverified.

Source review only. The [GPL text](licenses/GPL-2.0.md) is shared by MVDSV, KTX and QWFWD. QTV uses the [BSD 2-Clause license](licenses/qtv.txt). Check distribution terms and third-party notices before publishing images. The forwarder also displays a non-commercial-use notice at startup. Keep private keys, game assets, logs and recordings outside the repository.
