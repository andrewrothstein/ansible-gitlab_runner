#!/usr/bin/env sh
set -e
MIRROR=https://gitlab-runner-downloads.s3.amazonaws.com
APP=gitlab-runner

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

dl()
{
    ver=$1
    lsums=$2
    os=$3
    arch=$4
    dotexe=${5:-}
    platform="${os}-${arch}"
    file="binaries/${APP}-${platform}${dotexe}"
    url="${MIRROR}/v${ver}/${file}"
    sum=$(awk -v f="$file" '$2 == f || $2 == "*" f {print $1}' "$lsums")
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "no valid sha256 for ${file} in ${MIRROR}/v${ver}/release.sha256" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dlver () {
    ver=$1
    url="${MIRROR}/v${ver}/release.sha256"
    lsums="${TMP}/${APP}-${ver}-release.sha256"
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lsums" "$url"
    printf "  # %s\n" "$url"
    printf "  '%s':\n" "$ver"
    dl "$ver" "$lsums" linux amd64
    dl "$ver" "$lsums" linux 386
    dl "$ver" "$lsums" linux arm
    dl "$ver" "$lsums" linux arm64
    dl "$ver" "$lsums" darwin amd64
    dl "$ver" "$lsums" darwin arm64
    dl "$ver" "$lsums" windows amd64 .exe
}

for v in "${@:-19.6.1}"; do
    dlver "$v"
done
