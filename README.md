# moonbit-docker

[![ghcr.io](https://img.shields.io/badge/ghcr.io-gaato%2Fmoonbit-blue?logo=docker&logoColor=white)](https://github.com/gaato/moonbit-docker/pkgs/container/moonbit)
[![Build](https://github.com/gaato/moonbit-docker/actions/workflows/build.yml/badge.svg)](https://github.com/gaato/moonbit-docker/actions/workflows/build.yml)
[![Build nightly](https://github.com/gaato/moonbit-docker/actions/workflows/nightly.yml/badge.svg)](https://github.com/gaato/moonbit-docker/actions/workflows/nightly.yml)
[![Ask DeepWiki](https://img.shields.io/badge/Ask-DeepWiki-blue)](https://deepwiki.com/gaato/moonbit-docker)
[![License](https://img.shields.io/github/license/gaato/moonbit-docker)](LICENSE.md)

Unofficial [MoonBit](https://www.moonbitlang.com/) toolchain images for
`linux/amd64` and `linux/arm64`, with release and nightly tags.

This project is not affiliated with the MoonBit team. The images contain the
upstream binaries as installed by the official install script; see
[License](#license).

## Usage

Run tests in the current directory:

```fish
podman run --rm -it -v "$PWD:/work:Z" ghcr.io/gaato/moonbit:latest moon test
```

Use `:nightly` to try the nightly toolchain, `:1.0-rc` to try the 1.0
release candidates, or a version tag such as `:0.10` to stay on a release
series.

### Multi-stage builds

```dockerfile
FROM ghcr.io/gaato/moonbit:0.10.22-124d61d05 AS build
COPY . .
RUN moon build --target native --release

FROM gcr.io/distroless/base-debian13
COPY --from=build /work/_build/native/release/build/cmd/main/main.exe /app
ENTRYPOINT ["/app"]
```

Adjust the executable path to match your project. Choose a builder base
compatible with your runtime: native binaries need a compatible glibc and
any other shared libraries they link against. For example, use a
`-bookworm` builder for a Debian 12 runtime.

### GitHub Actions

```yaml
jobs:
  test:
    runs-on: ubuntu-24.04
    container: ghcr.io/gaato/moonbit:0.10
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
      - run: moon test
```

## Bases

Tags without a suffix use Debian trixie and point to the same images as
`-trixie` tags. Use `-bookworm` to choose Debian 12, for example
`0.10-bookworm`.

| Tag suffix | Base image |
|---|---|
| none or `-trixie` | `node:26-trixie-slim` |
| `-bookworm` | `node:26-bookworm-slim` |

The bases are the Debian variants of the official Node.js images, so the
Debian release still determines the glibc the native backend links against.
Node is there because the js backend shells out to it: `moon run` and
`moon test` need it on that target.

The images contain the upstream MoonBit toolchain in `/opt/moon`, plus `node`,
`npm`, `git`, `curl`, `gcc`, and libc development headers. The toolchain
directory is writable by any UID, allowing use with `--user` or
`--userns=keep-id`.

The Node major is fixed at build time and is not updated within a published
release tag, the same as the rest of the base.

## Tags

| Tag | Meaning |
|---|---|
| `latest` | Latest published final release for the base |
| `nightly` | Upstream nightly, rebuilt daily |
| `nightly-YYYYMMDD` | First successful nightly publication on that UTC date |
| `0.10` | Latest published patch release in the `0.10.x` series |
| `0.10.14` | Release version without the build hash |
| `0.10.14-7d59c7ec9` | Exact upstream version `0.10.14+7d59c7ec9` |
| `1.0-rc` | Latest published release candidate in the `1.0.x` series |
| `1.0.0-rc1` | Release candidate without the build hash |
| `1.0.0-rc1-3c0520448` | Exact upstream version `1.0.0-rc1+3c0520448` |

Minor tags stay within their series: `0.10` does not move to `0.11`.
Dated nightly tags are preserved after publication.

Upstream ships release candidates such as `1.0.0-rc1` on its release
channel, so its install script installs them by default. Here they get only
the tags above: `latest` and `1.0` wait for the final `1.0.0`. `1.0-rc`
stays on the last release candidate after that.

Upstream makes breaking changes in patch releases too, and has reissued a
patch version under a new build hash, which moves a tag such as `0.10.19`.
Use a tag with the build hash to pin the toolchain, or an image digest to
pin an exact image.

## Updates

Each base is published once both `linux/amd64` and `linux/arm64` pass smoke
tests. Bases publish independently, so a failed build can leave one base on
an older version. See [`versions.json`](versions.json) for published releases
by base.

Daily workflows check for new releases and rebuild nightly images. Release
images do not receive automatic base image updates. Older releases and dated
nightlies are not backfilled when a base is added.

## Maintenance

The Build workflow accepts an upstream `version` such as
`0.10.14+7d59c7ec9` and a `base` from [`bases.json`](bases.json), or `all`
(the default). Specifying a version forces a rebuild; leaving it empty
builds the current release for bases that have not published it yet.
The nightly workflow also accepts `base`.

When the latest final release has been published on every base, the Build
workflow also moves the multi-stage example above to its exact tag, so
copied builds start from the current toolchain.

Pull requests run the CI workflow, which builds every base for both
architectures from the current upstream release and runs the smoke test
without publishing.

Run the publication tests locally:

```fish
python3 -m unittest discover -s scripts
```

Lint and type check them with [uv](https://docs.astral.sh/uv/):

```fish
uv run ruff check; and uv run ruff format --check; and uv run ty check
```

## License

The build scripts in this repository are under the
[Blue Oak Model License 1.0.0](LICENSE.md). That license does not cover
MoonBit itself. Upstream publishes the sources of
[moon](https://github.com/moonbitlang/moon/blob/main/LICENSE) and
[core](https://github.com/moonbitlang/core/blob/main/LICENSE) under
Apache-2.0, and of the
[compiler](https://github.com/moonbitlang/moonbit-compiler/blob/main/LICENSE.TXT)
under the MoonBit Public Source License.
