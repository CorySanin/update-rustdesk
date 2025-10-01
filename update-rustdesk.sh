#!/usr/bin/env bash

mkdir -p ~/.config/update-rustdesk/ || exit 1
rm -rf ~/.config/update-rustdesk/pkg/ || echo "pkg dir doesn't exist."
mkdir -p ~/.config/update-rustdesk/pkg/ || exit 1
touch ~/.config/update-rustdesk/version.txt
CURRENT=`head ~/.config/update-rustdesk/version.txt -n 1`

resp=$(curl -s -w '\n%{http_code}' "https://api.github.com/repos/rustdesk/rustdesk/releases/latest") || exit 2
body=${resp%$'\n'*}
status=${resp##*$'\n'}

if [[ $status -eq 200 ]]; then
    VERSION=$(jq -r '.tag_name' <<<"$body") || exit 4
else
    echo "api response code: $status"
    exit 3
fi

if [[ ! -z "$VERSION" && "$VERSION" != "$CURRENT" ]]
then
    echo "installing RustDesk $VERSION"
    LATEST_URL="https://github.com/rustdesk/rustdesk/releases/download/$VERSION/rustdesk-$VERSION-0-x86_64.pkg.tar.zst"
    wget "$LATEST_URL" -P ~/.config/update-rustdesk/pkg/ || exit 5
    mv ~/.config/update-rustdesk/pkg/rustdesk-$VERSION-0-x86_64.pkg.tar.zst ~/.config/update-rustdesk/pkg/rustdesk-latest.pkg.tar.zst
    sudo pacman -U --noconfirm ~/.config/update-rustdesk/pkg/rustdesk-latest.pkg.tar.zst || exit 6
    echo $VERSION > ~/.config/update-rustdesk/version.txt
fi
