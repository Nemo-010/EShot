#!/bin/sh

set -eu

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm --needed \
	base-devel              \
	cmake                   \
	ffmpeg                  \
	git                     \
	gst-libav               \
	gst-plugin-pipewire     \
	gst-plugins-bad         \
	gst-plugins-base        \
	gst-plugins-good        \
	gst-plugins-ugly        \
	gstreamer               \
	libsecret               \
	libxkbcommon-x11        \
	librsvg                 \
	ninja                   \
	pipewire                \
	qt6-base                \
	qt6-svg                 \
	qt6-wayland             \
	tesseract               \
	tesseract-data-eng      \
	tesseract-data-osd      \
	xcb-util-cursor         \
	xcb-util-image          \
	xcb-util-keysyms        \
	xcb-util-renderutil     \
	xcb-util-wm             \
	xorg-server-xvfb

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano ffmpeg-mini

echo "Fetching EShot source..."
echo "---------------------------------------------------------------"
# a clone of our own so the release tags are here even when the workflow
# checked out a branch
git clone "https://github.com/${GITHUB_REPOSITORY}.git" ./source
cd ./source

if [ "${DEVEL_RELEASE-}" = 1 ]; then
	# nightly builds track the default branch, which is what clone checks out
	echo "Building the default branch..."
	git rev-parse --short HEAD > "$HOME/version"
else
	# regular builds always use the newest release tag
	TAG=$(git tag --sort=-v:refname | grep -viE 'rc|alpha|beta' | head -1)
	echo "Building the release tag $TAG..."
	git checkout -q "$TAG"
	VERSION=$(sed -n 's/^project(EShot VERSION \([0-9][0-9.]*\).*/\1/p' CMakeLists.txt | head -n1)
	printf '%s\n' "$VERSION" > "$HOME/version"
fi

echo "Building EShot..."
echo "---------------------------------------------------------------"
cmake -S . -B build -GNinja    \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX=/usr \
	-DBUILD_TESTING=OFF
cmake --build build -j"$(nproc)"
cmake --install build

exit 0
