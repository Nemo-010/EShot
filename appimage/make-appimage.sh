#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(cat "$HOME/version")
export ARCH VERSION
export OUTPATH=./dist
export OUTNAME=EShot-v"$VERSION"-anylinux-"$ARCH".AppImage
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON="$PWD/appimage/EShot.png"
export DESKTOP="$PWD/appimage/EShot.desktop"
export DEPLOY_QT=1
export DEPLOY_OPENGL=1
export DEPLOY_GSTREAMER=1
export DEPLOY_PIPEWIRE=1

rsvg-convert -w 256 -h 256 -o "$ICON" ./packaging/linux/io.github.benoks.EShot.svg

# EShot runs these itself: tesseract for OCR, ffmpeg for GIF encoding and
# gst-launch-1.0/gst-inspect-1.0 for portal recording
quick-sharun /usr/bin/EShot       \
	/usr/bin/ffmpeg           \
	/usr/bin/gst-inspect-1.0  \
	/usr/bin/gst-launch-1.0   \
	/usr/bin/tesseract

# OcrEngine::tessdataDir() falls back to QStandardPaths, and sharun puts
# $APPDIR/share in XDG_DATA_DIRS
mkdir -p ./AppDir/share/tessdata
cp /usr/share/tessdata/eng.traineddata \
	/usr/share/tessdata/osd.traineddata \
	./AppDir/share/tessdata

# eshot-launcher cannot run from inside the AppImage, so the platform
# selection it does is replicated with a hook
cp ./appimage/eshot-platform.hook ./AppDir/bin/05-eshot-platform.hook

# the first-run wizard has nothing to install here, so skip it entirely
cp ./appimage/no-first-run-wizard.hook ./AppDir/bin/05-no-first-run-wizard.hook

quick-sharun --make-appimage
quick-sharun --test ./dist/*.AppImage

rm -f "$ICON"

exit 0
