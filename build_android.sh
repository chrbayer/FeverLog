#!/usr/bin/env bash
# Build the FeverLog APK.
#
#   ./build_android.sh           release, signed with the release key
#   ./build_android.sh --debug   "FeverLog Dev", installs next to the release
#   ./build_android.sh --arm64   release for arm64 phones only, to try it out:
#                                the APKs per ABI have higher version codes,
#                                so the one for all does not install over them
#   ./build_android.sh --github  release, plus one APK per ABI built the way
#                                F-Droid builds them; all four become the
#                                GitHub release v<version> (see RELEASE.md)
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
DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR"

fail() { echo "FEHLER: $*" >&2; exit 1; }

MODE=release
GITHUB=false
ARM64=false
for arg in "$@"; do
    case "$arg" in
        --debug)  MODE=debug ;;
        --arm64)  ARM64=true ;;
        --github) GITHUB=true ;;
        *) fail "Unbekannte Option: $arg" ;;
    esac
done

VERSION=$(sed -n 's/^version: *\([^+]*\)+.*/\1/p' pubspec.yaml)
CODE=$(sed -n 's/^version: *[^+]*+\([0-9]*\).*/\1/p' pubspec.yaml)
TAG="v$VERSION"

# F-Droid builds with exactly the Flutter in .flutter-version. For a GitHub
# release a different one is an error: F-Droid only accepts the signature if
# its build matches every byte, and with another Flutter it never does.
WANT=$(tr -d '[:space:]' < .flutter-version)
HAVE=$(flutter --version --machine | sed -n 's/.*"frameworkVersion": *"\([^"]*\)".*/\1/p')
if [[ "$HAVE" != "$WANT" ]]; then
    $GITHUB && fail "Flutter $HAVE installiert, .flutter-version nennt $WANT."
    echo "WARNUNG: Flutter $HAVE installiert, .flutter-version nennt $WANT." >&2
fi

# The F-Droid recipe moves the source to this path before building, because
# Flutter writes the project path into the app. Built anywhere else, the
# APKs differ from F-Droid's in that one string.
FDROID_DIR=/home/chrbayer/FeverLog

$GITHUB && $ARM64 && fail "--github baut arm64 schon mit."

if $GITHUB; then
    # Everything is checked before the first build: finding out after ten
    # minutes of Gradle that the tag is missing helps nobody.
    [[ $MODE == release ]] || fail "--github baut Release-APKs und passt nicht zu --debug."
    [[ "$DIR" == "$FDROID_DIR" ]] \
        || fail "Das Release muss in $FDROID_DIR gebaut werden, dem Pfad der F-Droid-Recipe."
    command -v gh >/dev/null || fail "gh (GitHub CLI) ist nicht installiert."
    # F-Droid builds the tagged commit; an APK from anything else never
    # matches its build.
    [[ -z "$(git status --porcelain --untracked-files=no)" ]] \
        || fail "Es gibt nicht committete Änderungen. Das Release muss genau aus $TAG gebaut werden."
    TAG_COMMIT=$(git rev-parse -q --verify "$TAG^{commit}" || true)
    [[ -n "$TAG_COMMIT" ]] || fail "Den Tag $TAG gibt es nicht."
    [[ "$(git rev-parse HEAD)" == "$TAG_COMMIT" ]] \
        || fail "HEAD ist nicht $TAG. Erst 'git checkout $TAG' oder den Tag auf den richtigen Commit setzen."
    git ls-remote --exit-code --tags origin "refs/tags/$TAG" >/dev/null \
        || fail "$TAG ist noch nicht auf GitHub. Erst 'git push origin $TAG'."
    # F-Droid shows changelogs/<n>.txt only where n is a versionCode it
    # publishes: the per-ABI codes. flutter test checks this before tagging.
    for lang in de-DE en-US; do
        for abi in 1 2 3; do
            [[ -f "fastlane/metadata/android/$lang/changelogs/$CODE$abi.txt" ]] \
                || fail "Änderungshinweis fehlt: $lang/changelogs/$CODE$abi.txt (siehe RELEASE.md, Schritt 2)."
        done
    done
    # Where F-Droid keeps the pub cache, for its scanner. Its path ends up in
    # the build, so ours has to be the same.
    export PUB_CACHE="$DIR/.pub-cache"
    flutter pub get --enforce-lockfile
fi

# The NDK from build.gradle.kts for everything native. Gradle uses it for the
# plugins; Flutter's build hooks (SQLite) take ANDROID_NDK_HOME, or else the
# newest NDK installed, which F-Droid's build server does not have.
NDK_VERSION=$(sed -n 's/^ *ndkVersion = "\(.*\)"/\1/p' android/app/build.gradle.kts)
SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
export ANDROID_NDK_HOME="$SDK/ndk/$NDK_VERSION"
[[ -d "$ANDROID_NDK_HOME" ]] \
    || fail "NDK $NDK_VERSION fehlt. Installieren: sdkmanager 'ndk;$NDK_VERSION'"
if $GITHUB; then
    # A library a hook built with another NDK must not be reused.
    rm -rf .dart_tool/hooks_runner
fi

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

if $ARM64; then
    flutter build apk "--$MODE" --split-per-abi --target-platform=android-arm64 \
        --dart-define=FEVERLOG_VERSION="$VERSION"
    APK="$OUT/feverlog-$VERSION-arm64-v8a$([[ $MODE == debug ]] && echo -debug || true).apk"
    cp -f "$OUT/app-arm64-v8a-$MODE.apk" "$APK"
    echo "Fertig: $PWD/$APK"
    exit 0
fi

flutter build apk "--$MODE" --dart-define=FEVERLOG_VERSION="$VERSION"
APK="$OUT/feverlog-$VERSION$([[ $MODE == debug ]] && echo -debug || true).apk"
cp -f "$OUT/app-$MODE.apk" "$APK"
echo "Fertig: $PWD/$APK"

$GITHUB || exit 0

# One APK per ABI with exactly the arguments of the F-Droid recipe. Any
# difference is a byte F-Droid's build does not reproduce.
ASSETS=("$APK")
for pair in armeabi-v7a:android-arm arm64-v8a:android-arm64 x86_64:android-x64; do
    abi="${pair%%:*}"
    echo "Baue $abi…"
    flutter build apk --release --split-per-abi --target-platform="${pair##*:}" \
        --dart-define=FEVERLOG_VERSION="$VERSION"
    asset="$OUT/feverlog-$VERSION-$abi.apk"
    cp -f "$OUT/app-$abi-release.apk" "$asset"
    ASSETS+=("$asset")
done

# A release signed with the debug key, or not at all, would be public before
# anyone noticed. Without apksigner the check cannot happen, so stop.
APKSIGNER=$(find "$SDK/build-tools" -mindepth 2 -maxdepth 2 -name apksigner -type f 2>/dev/null | sort -V | tail -1 || true)
[[ -n "$APKSIGNER" ]] || fail "apksigner nicht gefunden, die Signatur lässt sich nicht prüfen."
for asset in "${ASSETS[@]}"; do
    signer=$("$APKSIGNER" verify --print-certs "$asset" | sed -n 's/.*certificate DN: //p' | head -1)
    [[ -n "$signer" && "$signer" != *"Android Debug"* ]] \
        || fail "$(basename "$asset") ist nicht mit dem Release-Schlüssel signiert."
    echo "$(basename "$asset"): $signer"
done

NOTES="fastlane/metadata/android/de-DE/changelogs/${CODE}1.txt"
if gh release view "$TAG" >/dev/null 2>&1; then
    echo "Release $TAG gibt es schon, es kommen nur die APKs dazu."
else
    gh release create "$TAG" --verify-tag --title "FeverLog $VERSION" --notes-file "$NOTES"
fi

# Deliberately no --clobber: F-Droid copies the signature from these exact
# files, and a file replaced after its check would be one nobody compared. To
# redo an upload, delete the asset by hand.
gh release upload "$TAG" "${ASSETS[@]}"

REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)
echo
echo "Release: https://github.com/$REPO/releases/tag/$TAG"
