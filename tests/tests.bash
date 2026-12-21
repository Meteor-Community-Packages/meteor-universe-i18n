#!/bin/bash
set -e

workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT
meteor create --bare "$workdir/test-app"
mkdir -p "$workdir/test-app/packages/meteor-universe-i18n"
cp -R package.js source tests types ATMOSPHERE.md "$workdir/test-app/packages/meteor-universe-i18n/"
cd "$workdir/test-app"

# Meteor's CommonJS test runner cannot load Puppeteer 26.
if [[ -z "${PUPPETEER_EXECUTABLE_PATH:-}" ]] && command -v google-chrome >/dev/null; then
  export PUPPETEER_EXECUTABLE_PATH=$(command -v google-chrome)
fi
# The ip-address 10.7.8 tarball is unavailable from the npm registry.
meteor npm install puppeteer@24.43.1 ip-address@10.7.7

export TEST_BROWSER_DRIVER=puppeteer
export UNIVERSE_I18N_LOCALES=en-US
meteor test-packages universe:i18n --once --driver-package=meteortesting:mocha
