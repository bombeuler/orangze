#!/usr/bin/env bash
set -euo pipefail

VERSION="${1:?Usage: $0 <version> [output_path]}"
OUTPUT="${2:-dist/Orangze-${VERSION}-linux-x86_64.AppImage}"
BUNDLE_DIR="build/linux/x64/release/bundle"
APPDIR="$(mktemp -d)/Orangze.AppDir"

if [[ ! -x "${BUNDLE_DIR}/orangze" ]]; then
  echo "Missing Linux release bundle at ${BUNDLE_DIR}/orangze. Run 'flutter build linux --release' first." >&2
  exit 1
fi

mkdir -p \
  "${APPDIR}/usr/lib/orangze" \
  "${APPDIR}/usr/bin" \
  "${APPDIR}/usr/share/applications" \
  "${APPDIR}/usr/share/icons/hicolor/512x512/apps"

cp -a "${BUNDLE_DIR}/." "${APPDIR}/usr/lib/orangze/"
chmod 755 "${APPDIR}/usr/lib/orangze/orangze"
ln -s "../lib/orangze/orangze" "${APPDIR}/usr/bin/orangze"

cp packaging/linux/dev.bombeuler.orangze.desktop "${APPDIR}/dev.bombeuler.orangze.desktop"
cp packaging/linux/dev.bombeuler.orangze.desktop "${APPDIR}/usr/share/applications/dev.bombeuler.orangze.desktop"
cp packaging/linux/dev.bombeuler.orangze.png "${APPDIR}/dev.bombeuler.orangze.png"
cp packaging/linux/dev.bombeuler.orangze.png "${APPDIR}/usr/share/icons/hicolor/512x512/apps/dev.bombeuler.orangze.png"
ln -s "dev.bombeuler.orangze.png" "${APPDIR}/.DirIcon"

cat > "${APPDIR}/AppRun" <<'EOF'
#!/usr/bin/env bash
HERE="$(dirname "$(readlink -f "${0}")")"
export LD_LIBRARY_PATH="${HERE}/usr/lib/orangze/lib:${LD_LIBRARY_PATH:-}"
exec "${HERE}/usr/lib/orangze/orangze" "$@"
EOF
chmod 755 "${APPDIR}/AppRun"

mkdir -p "$(dirname "${OUTPUT}")"
APPIMAGETOOL="${APPIMAGETOOL:-appimagetool}"
ARCH=x86_64 APPIMAGE_EXTRACT_AND_RUN=1 "${APPIMAGETOOL}" "${APPDIR}" "${OUTPUT}"
rm -rf "$(dirname "${APPDIR}")"
echo "Built AppImage: ${OUTPUT}"
