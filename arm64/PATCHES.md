# Pinned sources and patch scope

* [MVDSV](https://github.com/QW-Group/mvdsv/tree/3333323a09080a1e181cdddd13fda863f0bf2e6c) uses [qwprot](https://github.com/QW-Group/qwprot/tree/85da0500917d4c7ad02b6fab8fe5c7f16de01f3c). Its native API range is 16 through 17.
* [KTX](https://github.com/QW-Group/ktx/tree/733de9c0c38996543808ad7113355d94d1a08985) uses API 16. The build omits the client-side QuakeC extension. Refresh the two pins together when moving to API 18. A successful compilation alone does not establish compatibility.
* [QTV](https://github.com/QW-Group/qtv/tree/65c05039896e7a94b786481f85aac4c06af154ff) has three independent changes. [Console](patches/qtv-console.patch) treats EOF as normal for headless operation. [UDP](patches/qtv-optional-udp.patch) keeps UDP enabled by default and tests HTTP startup with UDP already occupied when opted out. [Dependencies](patches/qtv-network.patch) raise the Go minimum to 1.27.5 and update golang.org/x/net to 0.65.0 with related modules. Reassess versions against current upstream before submitting.
* [QWFWD](https://github.com/QW-Group/qwfwd/tree/a76190661b612effc137b9b581236991eeea8523) has a [package-specific restriction](patches/qwfwd-local.patch) for one game and UDP-only operation. Keep this change downstream. The address handling differs between Docker and macOS. The build fetches the c-ares release with the hash specified upstream.

## KTX source credits

The [compatibility patch](patches/ktx-hardening.patch) incorporates ten changes already upstream. These are bounds, pointer and formatting fixes. No new vulnerability is claimed.

- [0e9fe85](https://github.com/QW-Group/ktx/commit/0e9fe85586e07105014e60ab0ab6267f38ab2329) Make EDICT_TO_PROG return an int byte offset
- [31190c4](https://github.com/QW-Group/ktx/commit/31190c4033fcf933e7dc558763fe2b5282696a6e) Fix missing null terminators in rpickup team commands
- [4cb626b](https://github.com/QW-Group/ktx/commit/4cb626bac493a01e6c7ecdcc0257bdfb0ee37725) Keep cached extension field references in intptr_t
- [1be0ba5](https://github.com/QW-Group/ktx/commit/1be0ba5a15c89454f889bc4cdef2f9ebe8d295b6) Keep string lengths and indices in size_t
- [05398b5](https://github.com/QW-Group/ktx/commit/05398b5ed54af8c9417f5ed0a419dacf7fc73adc) Check command and score widths before subtracting lengths
- [cfd8793](https://github.com/QW-Group/ktx/commit/cfd8793dc01d6b1b03776580d1b223c3ec8fb306) Share bounded padding for centerprints
- [150db79](https://github.com/QW-Group/ktx/commit/150db792db443283c13e8c1c65442cc492bc3fd7) Fix doubled leading newlines in Rocket Arena stats
- [308b7da](https://github.com/QW-Group/ktx/commit/308b7da4741f9ccd49e672ec51e975557c8a948b) Check edict indices before narrowing them to int
- [d867f80](https://github.com/QW-Group/ktx/commit/d867f800f8cd099683e4eb3c17c50b45c210f88f) Track the playback frame by index
- [0f4cf7a](https://github.com/QW-Group/ktx/commit/0f4cf7a4c15c36675857d90316ba7dfc6606df75) Use size_t for the base map name length
