#!/bin/bash
# Builds a test app for Android phones: android.sh <godot program> <android template apk> <output.apk> [arm|x86]
# Needs JAVA_HOME (Java 17) and ANDROID_HOME. The app is signed with a throwaway test key, so it is for trying out only:
# the Play Store wants an .aab file signed with your own secret key (see PLAYSTORE.md).
set -e
GODOT="$1"; TPL="$2"; OUT="$3"; KIND="${4:-arm}"; ARGS="${5:-}"; HERE="$(cd "$(dirname "$0")/.." && pwd)"
[ "$KIND" = x86 ] && A=false X=true || { A=true; X=false; }
P="$HERE/../game/export_presets.cfg"; trap 'rm -f "$P"' EXIT
sed "s#^custom_template/debug=\"\"#custom_template/debug=\"$TPL\"#; s#^architectures/armeabi-v7a=.*#architectures/armeabi-v7a=$A#; s#^architectures/arm64-v8a=.*#architectures/arm64-v8a=$A#; s#^command_line/extra_args=.*#command_line/extra_args=\"$ARGS\"#; s#^architectures/x86_64=.*#architectures/x86_64=$X#" "$HERE/export_presets.cfg" > "$P"
"$GODOT" --headless --path "$HERE/../game" --export-debug "Android" "$OUT" 2>&1 | grep -iE "error|fail|signing|warn" | head -12 || true
ls -la "$OUT"
