#!/bin/sh
set -eu
test "$(uname -m)" = aarch64
fetch() {
    git init -q "$1"
    git -C "$1" fetch -q --depth=1 "https://github.com/QW-Group/$1.git" "$2"
    git -C "$1" checkout -q --detach FETCH_HEAD
    test "$(git -C "$1" rev-parse HEAD)" = "$2"
}
build() {
    project=$1
    target=$2
    shift 2
    cmake -S "$project" -B "build-$project" -DCMAKE_BUILD_TYPE=Release "$@"
    cmake --build "build-$project" --target "$target" --parallel 4
}
mkdir -p /out
case "$1" in
    mvdsv)
        fetch mvdsv 3333323a09080a1e181cdddd13fda863f0bf2e6c
        fetch qwprot 85da0500917d4c7ad02b6fab8fe5c7f16de01f3c
        rmdir mvdsv/src/qwprot
        mv qwprot mvdsv/src/qwprot
        fetch ktx 733de9c0c38996543808ad7113355d94d1a08985
        git -C ktx apply /src/patches/ktx-hardening.patch
        mod=$(awk '$2=="GAME_API_VERSION"{print $3; exit}' ktx/include/g_public.h)
        max=$(awk '$2=="GAME_API_VERSION"{print $3; exit}' mvdsv/src/g_public.h)
        min=$(awk '$2=="GAME_API_VERSION_MIN"{print $3; exit}' mvdsv/src/pr2_exec.c)
        echo "KTX API $mod, MVDSV accepts $min through $max"
        test "$mod" -ge "$min"
        test "$mod" -le "$max"
        build mvdsv mvdsv -DGIT_SUBMODULE=OFF -DMVDSV_WITH_ZIP=OFF -DCMAKE_DISABLE_FIND_PACKAGE_CURL=ON
        build ktx qwprogs -DCSQC_SUPPORT=OFF -DBUILD_CSPROGS=OFF -DBOT_SUPPORT=ON
        cp build-mvdsv/mvdsv build-ktx/qwprogs.so /out/
        cp ktx/resources/example-configs/ktx/bots/maps/dm4.bot /out/
        cp mvdsv/LICENSE.md /out/MVDSV-LICENSE
        cp ktx/LICENSE.md /out/KTX-LICENSE
        ;;
    qtv)
        fetch qtv 65c05039896e7a94b786481f85aac4c06af154ff
        cd qtv
        git apply /src/patches/qtv-*.patch
        export GOTOOLCHAIN=local CGO_ENABLED=0
        go mod download
        go mod verify
        go test -count=1 -p 4 -mod=readonly ./...
        go build -p 4 -mod=readonly -trimpath -o /out/qtv ./cmd/qtv
        cp LICENSE /out/QTV-LICENSE
        mkdir /out/web
        cp resources/*.css resources/*.js resources/*.png /out/web/
        ;;
    qwfwd)
        fetch qwfwd a76190661b612effc137b9b581236991eeea8523
        git -C qwfwd apply /src/patches/qwfwd-local.patch
        build qwfwd qwfwd
        cp build-qwfwd/qwfwd build-qwfwd/c-ares-LICENSE.md /out/
        cp qwfwd/LICENSE.md /out/QWFWD-LICENSE
        ;;
    *) exit 2 ;;
esac
