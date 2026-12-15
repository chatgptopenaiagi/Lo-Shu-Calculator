#!/usr/bin/env bash
# Run in a disposable, offline Linux container. Does not install on the host.
set -euo pipefail
out=$(cd "$1" && pwd)
proof=${2:-}
if [[ -n $proof ]]; then
  mkdir -p "$proof"
  proof=$(cd "$proof" && pwd)
fi
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd "$work"
arch=$(uname -m)
if [[ $arch == aarch64 ]]; then arch=arm64; fi
pkg=Lo-Shu-Calculator-1.0.0-Linux-$arch
export LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe LP_NUM_THREADS=2
run() {
  timeout 480s xvfb-run -a -s '-screen 0 1440x960x24' dbus-run-session -- "$@" --self-test
  echo "PASS $1 first frame, local resources, six exports and PDF rasterization"
}
tar xzf "$out/$pkg.tar.gz"
desktop-file-validate "$pkg"/*.desktop
test -x "$pkg/AppRun"
test -x "$pkg/lo_shu_calculator"
ldd "$pkg/lo_shu_calculator" > deps
if grep 'not found' deps; then exit 1; fi
run "$work/$pkg/AppRun"

if [[ $arch == x86_64 ]]; then
  cp "$out/$pkg.AppImage" .
  chmod 755 "$pkg.AppImage"
  "./$pkg.AppImage" --appimage-extract >/dev/null
  cmp "$pkg/lo_shu_calculator" squashfs-root/lo_shu_calculator
  test -s squashfs-root/Licenses/AppImage/LGPL2.txt
  APPIMAGE_EXTRACT_AND_RUN=1 run "$work/$pkg.AppImage"
  package=$out/lo-shu-calculator_1.0.0_amd64.deb
  dpkg-deb --info "$package" >/dev/null
  if [[ -f /.dockerenv && ${LO_SHU_DISPOSABLE:-} == yes ]]; then
    dpkg -i "$package"
    run /usr/bin/lo-shu-calculator
  else
    dpkg-deb -x "$package" unpacked
    run "$work/unpacked/opt/lo-shu-calculator/AppRun"
  fi
fi
if [[ -n $proof ]]; then
  # A separate, ordinary startup in the private X server, without any customer data.
  export TARGET="$work/$pkg/AppRun" SCREEN="$proof/$arch.png"
  timeout 420s xvfb-run -a -s '-screen 0 1440x960x24' dbus-run-session -- bash -euc '
    "$TARGET" &
    pid=$!
    trap "kill $pid 2>/dev/null || true" EXIT
    for i in {1..180}; do
      kill -0 "$pid"
      if xdotool search --onlyvisible --name "^Lo Shu Calculator$" >/dev/null 2>&1; then
        import -window "Lo Shu Calculator" "$SCREEN"
        # Wait for the landscape to decode before accepting the screenshot.
        colors=$(convert "$SCREEN" -crop 400x280+110+150 -format "%k" info:)
        if (( colors > 2500 )); then
          identify "$SCREEN"
          echo "PASS ordinary startup with decoded landscape"
          exit 0
        fi
      fi
      sleep 2
    done
    exit 1'
fi
