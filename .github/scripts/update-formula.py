#!/usr/bin/env python3
"""Sync Formula/spill.rb to the latest published stable spill release."""

import argparse
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

REPOSITORY = "spillrs/spill"
API_BASE = f"https://api.github.com/repos/{REPOSITORY}"
DOWNLOAD_BASE = f"https://github.com/{REPOSITORY}/releases/download"
FORMULA_PATH = Path(__file__).resolve().parents[2] / "Formula" / "spill.rb"

TARGETS = {
    "on_arm": "aarch64-apple-darwin",
    "on_intel": "x86_64-apple-darwin",
}


def fetch(url: str, accept: str | None = None) -> bytes:
    headers = {"User-Agent": "spill-homebrew-tap-updater"}
    if accept:
        headers["Accept"] = accept
    token = os.environ.get("GH_TOKEN") or os.environ.get("GITHUB_TOKEN")
    if token and url.startswith("https://api.github.com/"):
        headers["Authorization"] = f"Bearer {token}"
    request = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(request, timeout=30) as response:
        return response.read()


def fetch_json(url: str) -> dict:
    return json.loads(fetch(url, accept="application/vnd.github+json"))


def fetch_release(tag: str | None, expected_tag: str | None) -> dict:
    if tag:
        return fetch_json(f"{API_BASE}/releases/tags/{tag}")
    attempts = 6 if expected_tag else 1
    release = None
    for attempt in range(attempts):
        release = fetch_json(f"{API_BASE}/releases/latest")
        if not expected_tag or release.get("tag_name") == expected_tag:
            return release
        if attempt + 1 < attempts:
            time.sleep(5)
    assert release is not None
    return release


def parse_checksums(text: str) -> dict[str, str]:
    checksums: dict[str, str] = {}
    for line in text.splitlines():
        line = line.strip()
        if not line:
            continue
        match = re.fullmatch(r"([0-9a-f]{64})  (.+)", line)
        if not match:
            raise ValueError(f"unexpected SHA256SUMS line: {line!r}")
        digest, name = match.groups()
        checksums[name] = digest
    return checksums


def resolve_release(release: dict) -> tuple[str, dict[str, tuple[str, str]]]:
    if release.get("draft") or release.get("prerelease"):
        raise ValueError(f"refusing draft or prerelease: {release.get('tag_name')!r}")
    tag = release.get("tag_name", "")
    if not tag.startswith("v"):
        raise ValueError(f"unexpected release tag: {tag!r}")
    version = tag[1:]
    if not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", version):
        raise ValueError(f"refusing non-stable version: {version!r}")

    assets = {
        asset["name"]: asset["browser_download_url"]
        for asset in release.get("assets", [])
    }
    expected_prefix = f"{DOWNLOAD_BASE}/{tag}/"
    sums_url = assets.get("SHA256SUMS")
    if not sums_url or not sums_url.startswith(expected_prefix):
        raise ValueError(f"missing or unexpected SHA256SUMS asset for {tag}")
    checksums = parse_checksums(fetch(sums_url).decode("utf-8"))

    resolved: dict[str, tuple[str, str]] = {}
    for block, target in TARGETS.items():
        archive = f"spill-{version}-{target}.tar.gz"
        url = assets.get(archive)
        if url != f"{expected_prefix}{archive}":
            raise ValueError(f"missing or unexpected release asset: {archive}")
        digest = checksums.get(archive)
        if not digest:
            raise ValueError(f"missing checksum for {archive}")
        resolved[block] = (url, digest)
    return version, resolved


def replace_once(content: str, pattern: str, replacement: str, label: str) -> str:
    updated, count = re.subn(pattern, replacement, content, flags=re.MULTILINE)
    if count != 1:
        raise ValueError(f"expected 1 match for {label}, found {count}")
    return updated


def update_formula(content: str, version: str, resolved: dict[str, tuple[str, str]]) -> str:
    content = replace_once(
        content,
        r'^  version "[^"]+"$',
        f'  version "{version}"',
        "version",
    )
    for block, (url, digest) in resolved.items():
        content = replace_once(
            content,
            rf'(^  {block} do\n    url )"[^"]+"(\n    sha256 )"[0-9a-f]{{64}}"(\n  end$)',
            rf'\1"{url}"\2"{digest}"\3',
            block,
        )
    return content


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--tag", help="Explicit release tag (e.g. v0.8.2)")
    parser.add_argument(
        "--expected-tag",
        help="Wait briefly for /releases/latest to reflect this dispatched tag",
    )
    parser.add_argument(
        "--formula",
        type=Path,
        default=FORMULA_PATH,
        help="Path to Formula/spill.rb",
    )
    args = parser.parse_args()

    release = fetch_release(args.tag or None, args.expected_tag or None)
    version, resolved = resolve_release(release)
    current = args.formula.read_text(encoding="utf-8")
    updated = update_formula(current, version, resolved)
    if updated == current:
        print(f"{args.formula.name} is already at v{version}")
        return 0
    args.formula.write_text(updated, encoding="utf-8")
    print(f"Updated {args.formula.name} to v{version}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (ValueError, urllib.error.URLError) as error:
        print(f"error: {error}", file=sys.stderr)
        raise SystemExit(1)
