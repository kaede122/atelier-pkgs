# Integration notes for Atelier Workstation

The `atelier-runit` job is included once in the permanent offline sequence at
`/etc/calamares/settings.conf`. Its shared module configuration is
`/etc/calamares/modules/atelier-runit.conf`.

The LiveFS package list installs `atelier-calamares-runit` instead of
`calamares-extensions`. The package conflicts with and replaces the old Artix
package, so its `calamares-config-switcher` desktop entry, binary and
configuration are not carried into the Atelier Live ISO.

`vendor/artools/lib/iso/calamares.sh` refreshes only the `services` array of
`atelier-runit.conf` from `live-session.services`. Runit service linking is
performed by Calamares in the installed target root; artools continues to
manage LiveFS service linking separately while constructing the ISO.
