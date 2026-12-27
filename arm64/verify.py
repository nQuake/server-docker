"""Read-only check of the ARM64 Compose project from the Docker host."""
import argparse
import os
import socket
import subprocess
import time
import urllib.request


def compose(*args):
    return subprocess.check_output(["docker", "compose", *args], text=True).strip()


def check_service(name):
    container = compose("ps", "-q", name)
    if not container:
        raise SystemExit(f"{name} is not running")
    image = subprocess.check_output(
        ["docker", "inspect", "-f", "{{.Image}}", container], text=True).strip()
    platform = subprocess.check_output(
        ["docker", "image", "inspect", "-f", "{{.Os}}/{{.Architecture}}", image],
        text=True).strip()
    if platform != "linux/arm64" or compose("exec", "-T", name, "id", "-u") != "65532":
        raise SystemExit(f"{name} is not the expected non-root ARM64 container")
    print(f"PASS {name} {platform}, non-root")


def udp(port):
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
        s.settimeout(1)
        s.connect((host, port))
        s.send(b"\xff" * 4 + b"status\n")
        return s.recv(8192)


def game():
    fields = udp(int(os.getenv("QW_PORT", "27500"))).split(b"\n")[0].split(b"\\")
    info = dict(zip(fields[1::2], fields[2::2]))
    return (info.get(b"hostname") == b"QuakeWorld ARM64" and
            info.get(b"map") == b"dm4" and info.get(b"*progs") == b"so" and
            info.get(b"maxclients") == b"4" and info.get(b"mode") == b"2on2")


def stream():
    port = int(os.getenv("QTV_PORT", "28000"))
    http = urllib.request.build_opener(urllib.request.ProxyHandler({}))
    with http.open(f"http://{host}:{port}/nowplaying/", timeout=2) as response:
        page = response.read(100000)
    return b"(dm4)" in page and b"/qtvplay" in page


def wait_for(probe, description):
    deadline = time.monotonic() + 40
    while time.monotonic() < deadline:
        try:
            if probe():
                print("PASS", description, flush=True)
                return
        except OSError:
            pass
        time.sleep(1)
    raise SystemExit("Timeout checking " + description)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--proxy", action="store_true")
    args = parser.parse_args()
    host = os.getenv("QW_BIND", "127.0.0.1")
    check_service("mvdsv")
    check_service("qtv")
    wait_for(game, "DM4, native Linux mod, 2on2 and four player slots")
    wait_for(stream, "QTV reverse feed and watch link")
    if args.proxy:
        check_service("qwfwd")
        wait_for(lambda: b"qwfwd" in udp(int(os.getenv("QWFWD_PORT", "30000"))).lower(),
                 "QWFWD UDP status")
