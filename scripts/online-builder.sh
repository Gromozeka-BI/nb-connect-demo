#!/usr/bin/env bash
# Стенд: повторяет договор CrossPlatform с online-builder и кладёт в BUILD_OUT маленькую заглушку
# вместо настоящего установщика. .NET и NSIS не нужны.
set -euo pipefail

: "${BUILD_OUT:?нужен BUILD_OUT}"
platform="${platform:-linux}"
configuration="${configuration:-Release}"
numbers="${registration_numbers:-}"
step_delay="${STEP_DELAY:-1}"

root="$(cd "$(dirname "$0")/.." && pwd)"
version="${BUILD_VERSION:-}"
if [ -z "$version" ]; then
  prefix="$(sed -n 's:.*<VersionPrefix>\(.*\)</VersionPrefix>.*:\1:p' "$root/Directory.Build.props")"
  suffix="$(sed -n 's:.*<VersionSuffix>\(.*\)</VersionSuffix>.*:\1:p' "$root/Directory.Build.props")"
  version="$prefix${suffix:+-$suffix}"
fi

step() {
  echo "$1" >> "$BUILD_OUT/.progress"
  echo "[стенд] $1"
  sleep "$step_delay"
}

case "$platform" in
  linux) tail_name="amd64.deb" ;;
  windows) tail_name="win-x64.exe" ;;
  *) echo "неизвестная платформа: $platform" >&2; exit 2 ;;
esac

list_name=""
if [ -n "$numbers" ]; then
  IFS=',' read -r -a items <<< "$numbers"
  if [ "${#items[@]}" -le 3 ]; then
    list_name="$(IFS='-'; echo "${items[*]}")"
  else
    list_name="custom"
  fi
fi

step restore
step build
step package

name="nebosvod-connect_${version}${list_name:+_$list_name}_${tail_name}"
{
  echo "Nebosvod Connect, стенд online-builder"
  echo "version=$version"
  echo "platform=$platform"
  echo "configuration=$configuration"
  echo "registration_numbers=${numbers:-без ограничений}"
} > "$BUILD_OUT/$name"
echo "[стенд] готово: $name"
