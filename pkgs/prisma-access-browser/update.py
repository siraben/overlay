"""Refresh the stable Linux x64 pin from the overlay repository root."""

import base64
import json
import re
from pathlib import Path
from urllib.parse import urlencode
from urllib.request import urlopen

# Same stable application ID and platform as the vendor's Linux installer.
params = urlencode({
    "appid": "{dfef2477-4f0e-454b-bc0d-03ce61074e4c}",
    "platform": "linux_deb",
    "architecture": "x64",
    "channel": "stable",
    "redirect": "false",
})
with urlopen(f"https://releases.talon-sec.com/api/v1/latest?{params}", timeout=30) as response:
    data = json.loads(response.read().decode().removeprefix(")]}'"))

app, = data["response"]["apps"]
update = app["updatecheck"]
if update["status"] != "ok":
    raise SystemExit(f"Unexpected release status: {update['status']}")
version = update["nextversion"]
download = next(
    op for pipeline in update["pipelines"]
    for op in pipeline["operations"] if op["type"] == "download"
)
url = download["urls"][0]["url"]
digest = bytes.fromhex(download["out"]["sha256"])
if not (
    re.fullmatch(r"\d+(?:\.\d+){3}", version)
    and url.startswith("https://updates.talon-sec.com/releases/Prisma%20Access%20Browser/linux_deb/stable/x64/")
    and version in url.rsplit("/", 1)[-1]
    and url.endswith("_amd64.deb")
    and len(digest) == 32
):
    raise SystemExit("Unexpected Prisma stable release metadata")

release = {"version": version, "url": url, "hash": "sha256-" + base64.b64encode(digest).decode()}
Path("pkgs/prisma-access-browser/release.json").write_text(json.dumps(release, indent=2) + "\n")
