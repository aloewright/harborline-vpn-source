# Breakwater VPN 0.4.4 (150)

This snapshot contains the iOS source and the embedded Go core for Breakwater VPN
build 150 under The Harborline Company. The private development repository's
iOS revision is `06307419d0ad039486b3a31b88a8d0a7b0441259`, and the vendored
core is `3727fb719b3d8f2731d91423809bf2be6af1f055`.

The core checkout is included under `netbird-core/`; there are no external
Git submodules to initialize. From the top-level directory, run
`./build-go-lib.sh dev-3727fb7` and build the `NetBird` scheme in Xcode.
The Go module and Swift Package Manager pin record the build dependencies.
App Store signing and release use The Harborline Company's developer team.

The iOS code is provided under GNU GPL version 3. The original iOS source is
at https://github.com/netbirdio/ios-client. See `LICENSE`, the vendored core's
license files, and `NetBirdCore-LICENSE.txt`. Private-host configuration and
CI workflows are omitted from this snapshot.
