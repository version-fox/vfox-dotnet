# vfox-dotnet

[中文](README_CN.md) | [English](README.md)

A [vfox](https://vfox.dev/) plugin for .NET. It installs SDKs, the .NET Runtime
or ASP.NET Core Runtime from Microsoft's official
[release metadata](https://builds.dotnet.microsoft.com/dotnet/release-metadata/releases-index.json)
and verifies every download with the SHA-512 checksum published next to it.

## Install

After installing [vfox](https://github.com/version-fox/vfox), add the plugin and
install an SDK:

```
vfox add dotnet
vfox install dotnet@10.0
vfox use --global dotnet@10.0
dotnet --version
```

For `dotnet` to be on your `PATH`, hook vfox into your shell; see the
[vfox quick start](https://vfox.dev/guides/quick-start.html).

## Versions and names

A version is a .NET channel or a full release version:

```
vfox install dotnet@10       # newest stable release in the 10.x line
vfox install dotnet@10.0     # newest stable release in the 10.0 channel
vfox install dotnet@10.0.15  # a specific .NET release, installed as the SDK
```

`vfox search dotnet 10.0` lists the releases the plugin knows about. See
[versions and names](docs/versions.md) for how a version is resolved, preview
builds and the environment the plugin sets.

## Distribution variants

A version can carry a suffix to install a smaller distribution instead of the
full SDK:

```
vfox install dotnet@10.0.15-runtime     # .NET Runtime only
vfox install dotnet@10.0.15-aspnetcore  # ASP.NET Core Runtime (includes .NET Runtime)
```

| Suffix | Distribution | Approx. size on disk |
| --- | --- | --- |
| *(none)* | .NET SDK (default) | ~600 MB |
| `-runtime` | .NET Runtime only | ~70 MB |
| `-aspnetcore` | ASP.NET Core Runtime | ~100 MB |

The suffix works anywhere a version is accepted, including `vfox use` and
`.tool-versions`. Existing installations without a suffix keep using the SDK.
See [versions and names](docs/versions.md#distribution-variants) for details.

## Platforms

vfox's OS and architecture are mapped to a .NET runtime identifier (RID) such
as `linux-x64`, `osx-arm64` or `win-x64`, and the matching binaries archive is
installed — `.tar.gz` on Linux and macOS, `.zip` on Windows. See
[versions and names](docs/versions.md#platforms).

## Native hosting files (Unreleased)

`vfox include-path dotnet` and `vfox lib-path dotnet` print the SDK's
`packs/Microsoft.NETCore.App.Host.<rid>/<version>/runtimes/<rid>/native`
folder when `nethost.h` is present. Runtime-only installs report nothing.

## Documentation

**Using the plugin**

- [Versions and names](docs/versions.md): version syntax, distribution variants, installing, using, searching, platforms and checksums
- [Using SDKs already on the machine](docs/detect.md): `vfox link --detect dotnet`
- [Changes](docs/changes.md): what changed in each release

**Working on the plugin**

- [Development](docs/development.md): how the plugin works, the local checks and how to release
- [E2E tests](docs/e2e.md): the Ubuntu and Windows end-to-end tests

## Releasing this plugin

Maintainers can publish from **Actions → Plugin → Run workflow** on the default
branch by entering a stable plugin version without the `v` prefix. The shared
workflow updates `metadata.lua`, creates the version commit and tag, and publishes
the ZIP and manifest in this repository. No local tag or extra release token is
needed. Pull requests run checks only; publication is a manual `workflow_dispatch`.

Existing version-tag pushes are supported when `PLUGIN.version` already matches
the tag. If publication fails, re-run the original failed job to resume it.

The workflow follows the shared `@v1` release-tool version. Updating the tool does
not release this plugin. See the [shared workflow documentation](https://github.com/version-fox/plugin-manifest-action)
for the package contract and first-rollout requirements.

## License

Apache-2.0. See [LICENSE](LICENSE).
