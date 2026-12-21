#!/usr/bin/env bash
#
# Fetch this PKGBUILD's remote sources with mirror fallbacks and sha256
# verification. Versions, filenames, URLs and checksums are all read straight
# from PKGBUILD (source[] / sha256sums[]), so a pkgver bump needs no edits here.
# Files are written next to this script (makepkg's SRCDEST default), so a later
# `makepkg` will reuse them without downloading.
#
# curl honours https_proxy / all_proxy from the environment.
#
set -euo pipefail
cd "$(dirname "$0")"

# Pull source[] and sha256sums[] out of the PKGBUILD. Sourcing it in a subshell
# only evaluates the assignment section; the rest is function definitions.
eval "$(bash -c '
  source ./PKGBUILD >/dev/null
  printf "sources=(%s)\n" "$(printf "%q " "${source[@]}")"
  printf "sums=(%s)\n"    "$(printf "%q " "${sha256sums[@]}")"
')"

if [[ ${#sources[@]} -ne ${#sums[@]} ]]; then
  printf 'PKGBUILD: source[] (%d) and sha256sums[] (%d) length mismatch\n' \
    "${#sources[@]}" "${#sums[@]}" >&2
  exit 1
fi

# Expand one upstream URL into a list of mirrors to try, in order.
mirrors() {
  local url=$1 rest proj path user repo ref m

  printf '%s\n' "$url"

  case $url in
    https://cdn.kernel.org/*)
      printf '%s\n' "${url/cdn.kernel.org/mirrors.edge.kernel.org}"
      ;;
    https://downloads.sourceforge.net/project/*)
      rest=${url#https://downloads.sourceforge.net/project/}
      proj=${rest%%/*}
      path=${rest#*/}
      for m in master netix versaweb cytranet; do
        printf 'https://%s.dl.sourceforge.net/project/%s\n' "$m" "$rest"
      done
      printf 'https://sourceforge.net/projects/%s/files/%s/download\n' "$proj" "$path"
      ;;
    https://raw.githubusercontent.com/*)
      rest=${url#https://raw.githubusercontent.com/}
      user=${rest%%/*}; rest=${rest#*/}
      repo=${rest%%/*}; rest=${rest#*/}
      ref=${rest%%/*};  path=${rest#*/}
      printf 'https://github.com/%s/%s/raw/%s/%s\n' "$user" "$repo" "$ref" "$path"
      printf 'https://cdn.jsdelivr.net/gh/%s/%s@%s/%s\n' "$user" "$repo" "$ref" "$path"
      ;;
  esac
}

for i in "${!sources[@]}"; do
  entry=${sources[i]}
  want=${sums[i]}

  if [[ $entry == *::* ]]; then
    name=${entry%%::*}
    url=${entry#*::}
  else
    name=${entry##*/}
    url=$entry
  fi

  # local sources (e.g. choose-gcc-optimization.sh) and PGP-only entries
  # (sha256sums=SKIP) are not something curl can verify
  [[ $want == SKIP ]] && continue
  [[ $url == http* ]] || continue

  dest="./$name"

  if [[ -f $dest && "$(sha256sum "$dest" | cut -d' ' -f1)" == "$want" ]]; then
    printf 'ok   %-44s (cached)\n' "$name"
    continue
  fi

  # offline fallback: backup/ survives `make purge` and is sha256-verified too
  if [[ -f "backup/$name" && "$(sha256sum "backup/$name" | cut -d' ' -f1)" == "$want" ]]; then
    cp -f "backup/$name" "$dest"
    printf 'ok   %-44s (restored from backup/)\n' "$name"
    continue
  fi

  tmp=$(mktemp)
  got_ok=0
  while IFS= read -r u; do
    printf 'try  %-44s <- %s\n' "$name" "$u"
    if curl -fSL --retry 3 --retry-delay 2 --connect-timeout 20 -o "$tmp" "$u" 2>/dev/null; then
      got=$(sha256sum "$tmp" | cut -d' ' -f1)
      if [[ $got == "$want" ]]; then
        mv -f "$tmp" "$dest"
        printf 'ok   %-44s\n' "$name"
        got_ok=1
        break
      fi
      printf 'warn %-44s sha mismatch: %s\n' "$name" "$got"
    fi
  done < <(mirrors "$url")

  if [[ $got_ok -ne 1 ]]; then
    rm -f "$tmp"
    printf 'FAIL %-44s (all mirrors failed)\n' "$name" >&2
    exit 1
  fi
done

printf '\nAll sources verified.\n'
