# RPM packaging

`better-dock.spec` was inherited from the Plasma 6 port of Latte Dock and renamed for Better Dock.
There is no published RPM yet, and this spec has not been built since the rename.

`tools/scripts/make-srpm.sh` packs a source RPM from a checkout, and `.copr/Makefile` calls it from COPR.
