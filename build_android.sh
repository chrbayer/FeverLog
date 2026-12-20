#!/usr/bin/env bash
# Build the FeverLog APK.
#
#   ./build_android.sh           release, signed with the release key
#   ./build_android.sh --debug   "FeverLog Dev", installs next to the release
#
# Release signing:
#   FEVERLOG_KEYSTORE_PATH    path to the keystore
#   FEVERLOG_KEYSTORE_PASS    keystore and key password
#   FEVERLOG_KEYSTORE_ALIAS   key alias (default: feverlog)
#
# There is no release without the key: Android only updates an app signed with
# the same one. Anything else would have to be uninstalled first, and the
# measurements with it.

set -euo pipefail
cd "$(dirname "$0")"

fail() { echo "FEHLER: $*" >&2; exit 1; }

MODE=release
case "${1:-}" in
    "") ;;
    --debug) MODE=debug ;;
    *) fail "Unbekannte Option: $1" ;;
esac

VERSION=$(sed -n 's/^version: *\([^+]*\)+.*/\1/p' pubspec.yaml)
WANT=$(tr -d '[:space:]' < .flutter-version)
HAVE=$(flutter --version --machine | sed -n 's/.*"frameworkVersion": *"\([^"]*\)".*/\1/p')
[[ "$HAVE" == "$WANT" ]] || echo "WARNUNG: Flutter $HAVE installiert, .flutter-version nennt $WANT." >&2

OUT=build/app/outputs/flutter-apk
if [[ $MODE == release ]]; then
    [[ -n "${FEVERLOG_KEYSTORE_PASS:-}" && -f "${FEVERLOG_KEYSTORE_PATH:-}" ]] \
        || fail "FEVERLOG_KEYSTORE_PATH und FEVERLOG_KEYSTORE_PASS müssen gesetzt sein (siehe README.md)."
    trap 'rm -f android/key.properties' EXIT
    (umask 077; cat > android/key.properties <<PROPS
storePassword=$FEVERLOG_KEYSTORE_PASS
keyPassword=$FEVERLOG_KEYSTORE_PASS
keyAlias=${FEVERLOG_KEYSTORE_ALIAS:-feverlog}
storeFile=$(realpath "$FEVERLOG_KEYSTORE_PATH")
PROPS
    )
fi

flutter build apk "--$MODE" --dart-define=FEVERLOG_VERSION="$VERSION"
APK="$OUT/feverlog-$VERSION$([[ $MODE == debug ]] && echo -debug || true).apk"
cp -f "$OUT/app-$MODE.apk" "$APK"
echo "Fertig: $PWD/$APK"
