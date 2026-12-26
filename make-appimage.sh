#!/bin/sh

set -eu
if [ "$BUILD_NB" -eq 1 ]; then
	ARCH=$(uname -m)-nb-qemu
else 
	ARCH=$(uname -m)
fi
export ARCH
export OUTPATH=./dist
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export DEPLOY_OPENGL=1
export DEPLOY_GSTREAMER=1
export DEPLOY_PIPEWIRE=1
export ICON="https://gitlab.com/android_translation_layer/android_translation_layer/-/raw/master/doc/logo.svg"

# extra atl libs for libnb-qemu.so (just to fix lookup)
export SHARUN_FALLBACK_LIBRARY_PATH='/usr/lib/art'
export SHARUN_EXTRA_LIBRARY_PATH='/usr/lib/art'
export LD_LIBRARY_PATH='/usr/lib/art'

# Deploy dependencies
if [ "$BUILD_NB" -eq 1 ]; then
	quick-sharun \
		/usr/bin/android-translation-layer \
		/usr/bin/android-translation-layer-bin \
		/usr/bin/addr2line                 \
		/usr/bin/dex2oat                   \
		/usr/bin/dalvikvm                  \
		/usr/bin/dx                        \
		/usr/lib/libOpenSLES.so*           \
		/usr/lib/java                      \
		/usr/lib/art                       \
		/usr/share/atl                     \
		/usr/lib/libnb-qemu.so*            \
		/usr/lib/libnb-qemu-thunks         \
		/usr/share/libnb-qemu-guest
else
	quick-sharun \
		/usr/bin/android-translation-layer \
		/usr/bin/addr2line                 \
		/usr/bin/dex2oat                   \
		/usr/bin/dalvikvm                  \
		/usr/bin/dx                        \
		/usr/lib/libOpenSLES.so*           \
		/usr/lib/java                      \
		/usr/lib/art                       \
		/usr/share/atl
fi

echo 'ATL_APP_LAUNCHER=$APPIMAGE' >> ./AppDir/.env

# Turn AppDir into AppImage
quick-sharun --make-appimage
