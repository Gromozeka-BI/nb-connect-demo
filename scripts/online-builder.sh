#!/usr/bin/env bash
# Стенд: тот же вход и те же имена, что scripts/online-builder.sh в CrossPlatform,
# но вместо установщика маленькая заглушка. .NET, NSIS и dpkg не нужны.
set -euo pipefail

fail() {
    local code=$1
    shift
    printf '%s\n' "$*" >&2
    exit "$code"
}

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
step_delay=${STEP_DELAY:-1}

out=${BUILD_OUT:-}
[ -n "$out" ] || fail 2 "Не задан BUILD_OUT"
[ -d "$out" ] || fail 2 "BUILD_OUT не является каталогом: $out"

platform=${platform:-}
case "$platform" in
    windows) tail_name=win-x64.exe ;;
    linux) tail_name=amd64.deb ;;
    *) fail 2 "platform должен быть windows или linux, а задан '$platform'" ;;
esac

configuration=${configuration:-}
case "$configuration" in
    Release | Debug) ;;
    *) fail 2 "configuration должен быть Release или Debug, а задан '$configuration'" ;;
esac

count=0
raw_numbers=${registration_numbers:-}
if [ -n "$raw_numbers" ]; then
    IFS=',' read -r -a items <<< "$raw_numbers"
    for number in "${items[@]}"; do
        count=$((count + 1))
        [[ $number =~ ^[A-Z0-9]{7}$ ]] || fail 2 "registration_numbers: номер $count не из 7 заглавных латинских букв и цифр"
    done
fi

prefix=$(sed -n 's:.*<VersionPrefix>\(.*\)</VersionPrefix>.*:\1:p' "$root/Directory.Build.props")
suffix=$(sed -n 's:.*<VersionSuffix>\(.*\)</VersionSuffix>.*:\1:p' "$root/Directory.Build.props")
version="$prefix${suffix:+-$suffix}"
expected=${BUILD_VERSION:-}
if [ -n "$expected" ] && [ "$expected" != "$version" ]; then
    fail 1 "Версия в Directory.Build.props $version, а заказана $expected"
fi
tag=${BUILD_TAG:-}
if [ "$configuration" = Release ] && [ -n "$tag" ] && [ "$tag" != "v$version" ]; then
    fail 1 "Тег $tag не совпадает с версией v$version из Directory.Build.props"
fi

name="nebosvod-connect_$version"
[ "$count" -gt 0 ] && name+=_custom
[ "$configuration" = Debug ] && name+=_debug
name+="_$tail_name"

echo "Сборка $platform $configuration, версия $version, номеров УН: $count"
for step in restore publish package; do
    echo "$step" >> "$out/.progress"
    echo "[стенд] $step"
    sleep "$step_delay"
done

{
    echo "Nebosvod Connect, стенд online-builder"
    echo "version=$version"
    echo "platform=$platform"
    echo "configuration=$configuration"
    echo "registration_numbers=${raw_numbers:-без ограничений}"
} > "$out/$name"
printf '%s\n' "$out/$name"
