# atelier-calamares-runit

First Atelier-owned Calamares extension for **Artix Linux + runit**.

## Scope

Version `0.1.0` replaces the Artix `calamares-extensions` package in the Atelier
Live ISO and introduces one explicit Runit Calamares job:

- `atelier-runit` enables or disables target-system services by managing
  symlinks inside `/etc/runit/runsvdir/default/`.
- It operates directly on Calamares' mounted `rootMountPoint`; it does not run
  service commands against the Live ISO and does not need `artix-service`.
- Existing correct package-provided service links are left intact.
- Stale symlinks for a selected service name are repaired, and non-symlink
  collisions are never overwritten.
- Missing services are warnings by default; set `mandatory: true` to make a
  missing service fatal.
- Repeating the job is safe (idempotent).

This first package intentionally does **not** ship the old `basestrap`,
`postcfg`, `services-artix`, or `calamares-config-switcher` components. The
current Atelier installer uses Unpackfs to deploy the two prebuilt offline
image layers. It does not use the `packages` or `netinstall` modules, nor the
`basestrap` backend. The old `postcfg` module in
the supplied `calamares-extensions 0.16-8` package handles OpenRC and Dinit
user-service layouts but has no Runit implementation.

## Calamares integration

In the single `/etc/calamares/settings.conf` execution sequence, replace the old
Artix service/post-configuration job pair:

```yaml
- services-artix
...
- postcfg
```

with one entry:

```yaml
- atelier-runit
```

Use `/etc/calamares/modules/atelier-runit.conf` (or the packaged default at
`/usr/share/calamares/modules/atelier-runit.conf`). The initial configuration
is included beside this README. Its service list mirrors the current Atelier
Runit Live profile; the build-time configurator should refresh the `services`
array from `live-session.services`.

The matching `artools` configurator should update only the new file:

```bash
if [[ -f "$mods/atelier-runit.conf" ]]; then
    local svc
    svc=$(yaml_array "${SERVICES[@]}") \
        yq -P 'with(.; .services = env(svc))' -i "$mods/atelier-runit.conf"
fi
```

Remove the old `services-artix.conf` and `postcfg.conf` overlay files, and
replace `calamares-extensions` with `atelier-calamares-runit` in the LiveFS
package list. The new package conflicts with/replaces `calamares-extensions`,
which removes the unwanted `Install Artix` / `calamares-config-switcher`
launcher together with the old modules.

## Build

This is an Arch/Artix `PKGBUILD` source tree. The project build orchestrator runs
`scripts/build-local-packages.sh` as the unprivileged project owner. That
helper runs the fake-root tests, builds this PKGBUILD with `makepkg`, and
stages the archive in `packages/local/x86_64/` for Atelier Engine Repo
creation. To build this package manually for inspection, from this directory
on an Artix or compatible host:

```bash
makepkg --nodeps --force --clean --noconfirm
```

Do not install the resulting package into your running workstation during
development; it is intended for the Atelier ISO build root/repository.

## Test

The job logic can be unit-tested without a running Calamares session:

```bash
python -m unittest discover -s tests -v
```

The tests use a temporary fake target root and stub `libcalamares`; they do not
mount disks, invoke `pacman`, or enable services on the current host.

## Runit path model

Artix Runit uses service definitions under `/etc/runit/sv/` and a default
runlevel at `/etc/runit/runsvdir/default/`. The installed target is not booted
during installation, so the module creates links in the default runlevel
rather than `/run/runit/service/`.

## Status

This is the first implementation milestone. It has not yet been tested inside
a real Calamares UI or a booted installed target. Before release, test the
single offline two-layer installation in a disposable VM and verify that the
Runit service links and boot sequence work as expected.
