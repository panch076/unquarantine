#!/bin/zsh
# Builds Unquarantine.app next to this script.
set -e
cd "${0:A:h}"
rm -rf Unquarantine.app build.iconset; mkdir build.iconset
swift icon.swift build.iconset
osacompile -o Unquarantine.app Unquarantine.applescript
R=Unquarantine.app/Contents/Resources; P=Unquarantine.app/Contents/Info.plist
iconutil -c icns build.iconset -o $R/droplet.icns
rm -rf build.iconset $R/Assets.car
plutil -remove CFBundleIconName $P
plutil -replace CFBundleIdentifier -string local.unquarantine $P
plutil -replace CFBundleShortVersionString -string 1.0 $P
# Accept only apps, and never become a default handler.
plutil -replace CFBundleDocumentTypes -json '[{"CFBundleTypeName":"Application","CFBundleTypeRole":"Viewer","LSHandlerRank":"None","LSItemContentTypes":["com.apple.application-bundle"]}]' $P
xattr -cr Unquarantine.app
codesign --force --sign - Unquarantine.app
codesign --verify --strict Unquarantine.app
