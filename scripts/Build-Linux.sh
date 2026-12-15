#!/usr/bin/env bash
# Build in a private directory so Linux never consumes desktop build caches
# from a different operating system. Run on a native or emulated target.
set -euo pipefail
export CI=true FLUTTER_SUPPRESS_ANALYTICS=true
root=$(cd "$(dirname "$0")/.." && pwd)
out=${1:-"$root/dist"}
mkdir -p "$out"
out=$(cd "$out" && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
id=io.github.chatgptopenaiagi.lo_shu_calculator
case $(uname -m) in
  x86_64)
    arch=x86_64; target=x64
    pdf_hash=d9a0530e58ba813240eb699ad47c1c699e4dd6f967941b4a76ca1e9e61f38d89 ;;
  aarch64|arm64)
    arch=arm64; target=arm64
    pdf_hash=f45c3e58b3d1a478533ac19fd8a508e19c6bb847a98de6b320c0e51b14628971 ;;
  *) echo "Unsupported build host" >&2; exit 1 ;;
esac
pkg=Lo-Shu-Calculator-1.0.0-Linux-$arch
cd "$root"
tar --exclude=ephemeral --exclude=.dart_tool --exclude=__pycache__ \
    -cf - app/lib app/linux app/assets app/pubspec.yaml app/pubspec.lock shared |
    tar -xf - -C "$work"
cd "$work/app"
flutter pub get --enforce-lockfile
flutter build linux --release --no-pub
build=$work/app/build/linux/$target/release
tgz=$build/pdfium-download/pdfium-download-prefix/src/pdfium-linux-$target.tgz
echo "$pdf_hash  $tgz" | sha256sum -c -
cd "$work"
cp -R "$build/bundle" "$pkg"
app=$work/$pkg
chmod 755 "$app/lo_shu_calculator"
install -m 755 "$root/scripts/AppRun" "$app/AppRun"
install -m 644 "$root/scripts/$id.desktop" "$app/$id.desktop"
desktop-file-validate "$app/$id.desktop"
install -m 644 "$root/app/assets/icons/logo.png" "$app/$id.png"
ln -s "$id.png" "$app/.DirIcon"
install -Dm644 "$app/$id.png" "$app/usr/share/icons/hicolor/512x512/apps/$id.png"
mkdir "$app/Licenses"
cp "$root/LICENSE" "$root/THIRD_PARTY_NOTICES.md" "$root"/assets/licenses/* "$app/Licenses"
cp "$build/pdfium-src/LICENSE" "$app/Licenses/PDFium.txt"
cp -R "$build/pdfium-src/licenses" "$app/Licenses/PDFium"
file "$app/lo_shu_calculator"
if ldd "$app/lo_shu_calculator" | grep 'not found'; then
  echo 'Missing runtime dependency' >&2
  exit 1
fi
for plugin in "$app"/lib/*plugin.so; do
  readelf -d "$plugin" | grep -F '[$ORIGIN]' >/dev/null
done
tar --owner=0 --group=0 -czf "$out/$pkg.tar.gz" "$pkg"
if [[ $arch == arm64 ]]; then exit 0; fi

# A per-distribution system package with GTK 3 and graphics dependencies.
mkdir -p deb/DEBIAN deb/opt deb/usr/bin deb/usr/share/applications deb/usr/share/doc/lo-shu-calculator
cp -R "$app" deb/opt/lo-shu-calculator
ln -s /opt/lo-shu-calculator/AppRun deb/usr/bin/lo-shu-calculator
cp "$app/$id.desktop" deb/usr/share/applications
cp -R "$app/usr/share/icons" deb/usr/share/
cp "$root/LICENSE" deb/usr/share/doc/lo-shu-calculator/copyright
cat > deb/DEBIAN/control <<EOF
Package: lo-shu-calculator
Version: 1.0.0
Section: education
Priority: optional
Architecture: amd64
Maintainer: Lo Shu Calculator contributors <207417324+chatgptopenaiagi@users.noreply.github.com>
Homepage: https://github.com/chatgptopenaiagi/Lo-Shu-Calculator
Installed-Size: $(du -sk deb/opt | cut -f1)
Depends: libgtk-3-0t64 | libgtk-3-0, libglib2.0-0t64 | libglib2.0-0, libc6 (>= 2.39), libstdc++6, libegl1, libgl1, libgles2, libepoxy0, libfontconfig1, libwayland-egl1, zlib1g
Description: Offline Nine Star Ki and Lo Shu calculator
 Explore signed integer years, compare profiles and study a magic square.
EOF
dpkg-deb --build --root-owner-group deb "$out/lo-shu-calculator_1.0.0_amd64.deb"

# Pin the runtime by content. The upstream continuous tag can move.
# A local archive directory allows rebuilding if that happens.
fetch() {
  local name=$1 hash=$2 url=$3
  if [[ -n ${LO_SHU_INPUTS:-} && -f $LO_SHU_INPUTS/$name ]]; then
    cp "$LO_SHU_INPUTS/$name" "$name"
  else
    curl -fsSL --retry 4 --proto '=https' "$url" -o "$name"
  fi
  echo "$hash  $name" | sha256sum -c -
}
fetch runtime-x86_64 617aa77314d57c8b8e4fae9c3f0b35af7b30d5529cb69e98f64f92510ed98a46 \
  https://github.com/AppImage/type2-runtime/releases/download/continuous/runtime-x86_64
mkdir "$app/Licenses/AppImage"
cd "$app/Licenses/AppImage"
fetch type2-src.tar.gz e27ea3c837e9c660e1a9a2993b673ae93bbb53077330efba8654031e302d4e8e \
  https://codeload.github.com/AppImage/type2-runtime/tar.gz/fedfad51acc2860b2916a1eef32ba4a500ff31ef
fetch fuse-3.15.0.tar.xz 70589cfd5e1cff7ccd6ac91c86c01be340b227285c5e200baa284e401eea2ca0 \
  https://github.com/libfuse/libfuse/releases/download/fuse-3.15.0/fuse-3.15.0.tar.xz
fetch squashfuse-0.5.2.tar.gz db0238c5981dabbd80ee09ae15387f390091668ca060a7bc38047912491443d3 \
  https://github.com/vasi/squashfuse/archive/0.5.2.tar.gz
fetch musl.txt f9bc4423732350eb0b3f7ed7e91d530298476f8fec0c6c427a1c04ade22655af \
  https://raw.githubusercontent.com/ifduyue/musl/v1.2.5/COPYRIGHT
fetch zstd.txt 7055266497633c9025b777c78eb7235af13922117480ed5c674677adc381c9d8 \
  https://raw.githubusercontent.com/facebook/zstd/v1.5.7/LICENSE
fetch zlib.txt 845efc77857d485d91fb3e0b884aaa929368c717ae8186b66fe1ed2495753243 \
  https://raw.githubusercontent.com/madler/zlib/v1.3.1/LICENSE
tar -xOf fuse-3.15.0.tar.xz fuse-3.15.0/LGPL2.txt > LGPL2.txt
tar -xOf squashfuse-0.5.2.tar.gz squashfuse-0.5.2/LICENSE > squashfuse.txt
cd "$work"
sed -i 's/^Exec=.*/Exec=AppRun/' "$app/$id.desktop"
mksquashfs "$app" filesystem.squashfs -noappend -all-root -comp gzip -no-progress
cat runtime-x86_64 filesystem.squashfs > "$out/$pkg.AppImage"
chmod 755 "$out/$pkg.AppImage"
