# atelier-keyring

Public PGP keyring for the Atelier package repository.

## Status

`atelier.gpg` contains the official public key for
`DECA4D40C8F95E7445E061A289775D98EF4A4DA4`. The `PKGBUILD`, `.SRCINFO`
(mirrored as `.SRCINFO.atelier`), and SHA-256 checksums are present, and the
package was built and verified locally (installed key fingerprint, trust list,
revocation list, license, and install scriptlet checked). Version `20261224-1`
was signed with the official key and published to SourceForge
`common/x86_64`; its detached signature and the signed repository database were
verified against the pinned fingerprint. Never substitute a test or replacement
public key here; private keys are never stored in this repository or in built
packages.

## Key

- Primary fingerprint:
  `DECA4D40C8F95E7445E061A289775D98EF4A4DA4`
- Package databases and packages are signed with this key.
- `atelier-trusted` marks the fingerprint as a fully trusted pacman key;
  `atelier-revoked` is intentionally empty.

## Installed files

- `/usr/share/pacman/keyrings/atelier.gpg`
- `/usr/share/pacman/keyrings/atelier-trusted`
- `/usr/share/pacman/keyrings/atelier-revoked`
- `/usr/share/licenses/atelier-keyring/LICENSE`

The `post_install` and `post_upgrade` scriptlets run
`pacman-key --populate atelier`, which imports the keyring and applies its
trust and revocation lists.

## Verification

After installation, verify that the pinned key is present:

```bash
pacman-key --list-keys DECA4D40C8F95E7445E061A289775D98EF4A4DA4
```

For initial bootstrap use `strap.sh` from the `atelier-repo` repository. The
bootstrap fetches the public key over HTTPS, checks the pinned fingerprint,
and installs the signed keyring and mirrorlist packages from SourceForge.
Never store the private signing key in this repository or in a built package.
