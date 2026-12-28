#!/bin/sh
# DbDbDeep 설치와 업데이트 (macOS, Apple Silicon)
# 실행: curl -fsSL https://raw.githubusercontent.com/lima1016/DbDbDeep-releases/main/install.sh | sh
set -eu

fail() { echo "$1" >&2; exit 1; }
get() { curl -fsSL --proto '=https' --retry 2 -o "$2" "$1" || fail "내려받지 못했습니다. 네트워크를 확인한 뒤 다시 실행해 주세요."; }

# 다운로드가 중간에 끊긴 스크립트가 일부만 실행되지 않게 함수 하나로 묶어 마지막 줄에서 부른다.
main() {
  releases='https://github.com/lima1016/DbDbDeep-releases/releases'
  [ "$(uname -s)" = Darwin ] || fail 'macOS에서 실행해 주세요. Windows는 PowerShell 명령을 사용하세요.'
  # Rosetta로 연 터미널은 x86_64라고 답하므로 칩을 직접 묻는다.
  [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = 1 ] || fail 'Apple Silicon 맥에서만 설치할 수 있습니다.'

  apps=/Applications
  [ -w "$apps" ] || { apps="$HOME/Applications"; mkdir -p "$apps"; }
  app="$apps/DbDbDeep.app"
  if pgrep -f 'DbDbDeep\.app/Contents/MacOS/' >/dev/null 2>&1; then
    fail 'DbDbDeep이 켜져 있습니다. 앱을 끈 뒤 다시 실행해 주세요.'
  fi

  # 같은 디스크에서 옮겨야 앱이 반만 복사된 상태로 남지 않는다.
  temp=$(mktemp -d "$apps/.dbdbdeep.XXXXXX")
  trap 'rm -rf "$temp"' EXIT
  trap 'exit 1' HUP INT TERM

  # 받는 도중 새 버전이 나와도 섞이지 않게 버전을 먼저 정한다.
  get "$releases/latest/download/latest.json" "$temp/latest.json"
  version=$(sed -n 's/^ *"version": *"\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)".*/\1/p' "$temp/latest.json" | head -n 1)
  [ -n "$version" ] || fail '최신 버전을 확인하지 못했습니다.'

  echo "DbDbDeep $version 내려받는 중"
  get "$releases/download/v$version/SHA256SUMS.txt" "$temp/SHA256SUMS.txt"
  get "$releases/download/v$version/DbDbDeep.app.tar.gz" "$temp/DbDbDeep.app.tar.gz"
  want=$(sed -n 's/^\([0-9a-f]\{64\}\)  DbDbDeep\.app\.tar\.gz$/\1/p' "$temp/SHA256SUMS.txt")
  have=$(shasum -a 256 "$temp/DbDbDeep.app.tar.gz" | cut -d ' ' -f 1)
  [ -n "$want" ] && [ "$want" = "$have" ] || fail '내려받은 파일이 게시된 파일과 달라 설치하지 않았습니다. 다시 시도해 주세요.'

  echo '설치하는 중'
  mkdir "$temp/new"
  tar -xzf "$temp/DbDbDeep.app.tar.gz" -C "$temp/new"
  codesign --verify --deep --strict "$temp/new/DbDbDeep.app" || fail '앱 파일이 손상되어 설치하지 않았습니다.'
  if [ -e "$app" ]; then mv "$app" "$temp/old.app"; fi
  if ! mv "$temp/new/DbDbDeep.app" "$app"; then
    [ ! -e "$temp/old.app" ] || mv "$temp/old.app" "$app"
    fail '설치를 끝내지 못했습니다.'
  fi
  echo "DbDbDeep $version 설치를 마쳤습니다. 여는 명령: open \"$app\""
}

main
