#!/bin/sh
set -e

FONT_SRC="/usr/share/fonts/truetype/DejaVuSans-Bold.ttf"
if [ ! -f "$FONT_SRC" ]; then
    # Fallback paths for Debian/Ubuntu or openSUSE
    for p in /usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf \
             /usr/share/fonts/dejavu/DejaVuSans-Bold.ttf \
             /usr/share/fonts/TTF/DejaVuSans-Bold.ttf; do
        if [ -f "$p" ]; then
            FONT_SRC="$p"
            break
        fi
    done
fi

MKFONT="grub-mkfont"
if ! command -v "$MKFONT" >/dev/null 2>&1; then
    MKFONT="grub2-mkfont"
fi

echo "Using font source: $FONT_SRC"
echo "Using font compiler: $MKFONT"

# 1. Standard Profile Fonts (1080p / 720p)
echo "Generating standard profile fonts..."
$MKFONT -s 32 -o dejavu-bold-32.pf2 "$FONT_SRC"
$MKFONT -s 24 -o dejavu-bold-24.pf2 "$FONT_SRC"
$MKFONT -s 18 -o dejavu-bold-18.pf2 "$FONT_SRC"

# 2. HiDPI / 4K Profile Fonts (3840x2160 / 2560x1440)
echo "Generating HiDPI / 4K profile fonts..."
$MKFONT -s 64 -o dejavu-bold-64.pf2 "$FONT_SRC"
$MKFONT -s 48 -o dejavu-bold-48.pf2 "$FONT_SRC"
$MKFONT -s 36 -o dejavu-bold-36.pf2 "$FONT_SRC"

# 3. Generate 24-bit Truecolor selection highlight slice
echo "Generating highlight slice..."
if command -v magick >/dev/null 2>&1; then
    magick -size 16x16 xc:"#FFFFFF" png24:select_c.png
elif command -v convert >/dev/null 2>&1; then
    convert -size 16x16 xc:"#FFFFFF" png24:select_c.png
else
    echo "Warning: ImageMagick not found. Please install 'ImageMagick' to generate select_c.png"
fi

echo "All theme assets generated successfully."
