# ON6ZQ fork — changes vs upstream `master`

This branch tracks local customisations applied on top of the upstream
Galène `master` branch.

---

## Client defaults (`static/galene.js`)

| Setting | Upstream default | This fork | Rationale |
|---------|-----------------|-----------|-----------|
| `preprocessing` | read from checkbox state (effectively off for new users) | **on** | Keep browser echo cancellation, noise suppression, and AGC active by default — appropriate for normal meetings |
| `hqaudio` | read from checkbox state (effectively off) | **off** (explicit) | Avoid accidentally enabling the music-oriented high-bitrate audio profile; speech mode is the right default |
| Invite *not-before* | blank | **now** | Pre-filling the field avoids an easy mistake where an invite is sent with no start time |
| Invite *expires* | now + 2 days | **now + 4 hours** | Shorter default lifetime is safer; adjust manually when a longer window is needed |

---

## Docker build (`Dockerfile`)

A `Dockerfile` is included that builds the server directly from this
branch rather than cloning upstream at build time and applying patches.

Key differences from an ad-hoc patching approach:

- Patches live in the source tree (this branch) — diffs are reviewable
  with `git diff master`.
- The build image does not need `git`, `python3`, or `perl`.
- Background-blur assets (MediaPipe) are still fetched at build time via
  `npm pack` + `wget` because they are large binary blobs not suited for
  version control.

### Build and run

```sh
# From the directory containing this repo:
docker build -t galene:on6zq .

# Run (adjust paths / ports to your setup):
docker run -d \
  -p 8443:8443 \
  -v /path/to/groups:/groups \
  -v /path/to/data:/data \
  galene:on6zq
```

See [`galene-install.md`](galene-install.md) for full configuration
details (TLS certificates, group files, TURN server, etc.).
