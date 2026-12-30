#!/bin/bash
# Copies the mp3s from Documents/dbv_archive into this site's audio folder under their release codes,
# then lists them in data.js. The originals are not touched. Safe to run again.
# Another place for the mp3s?  bash add-mp3s.sh "/path/to/folder"

SITE="$(cd "$(dirname "$0")" && pwd)"
FROM="${1:-$HOME/Documents/dbv_archive}"
[ -d "$FROM" ] || { echo "I can't find $FROM"; exit 1; }
[ -f "$SITE/data.js" ] || { echo "Keep this script in the site folder, next to data.js."; exit 1; }
mkdir -p "$SITE/audio"

FOUND=""; MISSING=""; ODD=""; COUNT=0

add() {   # code, file name (* stands for anything), length of the video in seconds
  local file; file="$(find "$FROM" -maxdepth 1 -type f -name "$2" | sort | head -1)"
  if [ -z "$file" ]; then MISSING="$MISSING $1"; return; fi
  cp "$file" "$SITE/audio/$1.mp3" || { echo "could not copy $file"; MISSING="$MISSING $1"; return; }
  FOUND="$FOUND $1"; COUNT=$((COUNT + 1))
  printf '%-5s <- %s\n' "$1" "$(basename "$file")"
  if command -v afinfo >/dev/null; then
    local s; s="$(afinfo "$file" 2>/dev/null | awk '/estimated duration/{print int($3)}')"
    if [ -n "$s" ] && { [ $((s - $3)) -gt 4 ] || [ $(($3 - s)) -gt 4 ]; }; then ODD="$ODD
  $1: mp3 is $((s / 60))m$((s % 60))s, video is $(($3 / 60))m$(($3 % 60))s"; fi
  fi
}

add 33  "dean blunt vibes 33[ .]*mp3" 813
add 32  "dean blunt vibes 32[ .]*mp3" 899
add 31  "dean blunt vibes 31[ .]*mp3" 858
add 30  "dean blunt vibes 30[ .]*mp3" 473
add 29  "dean blunt vibes 29[ .]*mp3" 899
add 28  "dean blunt vibes 28[ .]*mp3" 512
add L18 "I still cry for you*.mp3" 282
add Q3  "questions of snarks and generations*.mp3" 835
add B2  "drakemink bootleg*.mp3" 760
add L17 "n.mp3" 625
add L16 "Die On Me (praying).mp3" 86
add 27  "dean blunt vibes 27[ .]*mp3" 577
add L15 "mantra*.mp3" 345
add 26  "dean blunt vibes 26[ .]*mp3" 709
add 25  "dean blunt vibes 25[ .]*mp3" 749
add 24  "dean blunt vibes 24[ .]*mp3" 862
add 23  "dean blunt vibes 23[ .]*mp3" 836
add L14 "Dean Blunt Vybz 1*.mp3" 257
add 22  "dean blunt vibes 22[ .]*mp3" 894
add 21  "dean blunt vibes 21[ .]*mp3" 886
add L13 "*🚁*.mp3" 263
add 20  "dean blunt vibes 20[ .]*mp3" 643
add B1  "untitled (halo)*.mp3" 689
add 19  "dean blunt vibes 19[ .]*mp3" 698
add 18  "dean blunt vibes 18[ .]*mp3" 538
add 17  "dean blunt vibes 17[ .]*mp3" 831
add 16  "dean blunt vibes 16[ .]*mp3" 695
add 15  "dean blunt vibes 15[ .]*mp3" 845
add Q2  "questions of hope and despair*.mp3" 900
add Q1  "questions of hope and desire*.mp3" 500
add R1  "REDACTED 1*.mp3" 898
add R2  "REDACTED 2*.mp3" 750
add R3  "REDACTED 3*.mp3" 590
add R4  "REDACTED 4*.mp3" 632
add R5  "REDACTED 5*.mp3" 639
add 14  "dean blunt vibes 14[ .]*mp3" 541
add L12 "04_05.mp3" 248
add L11 "TREMBLING @ SAKS 5TH*.mp3" 186
add L10 "Trailer of the Film*.mp3" 205
add L9  "*🧃*.mp3" 384
add 13  "dean blunt vibes 13[ .]*mp3" 855
add L8  "HOLLYWOOD*.mp3" 365
add L7  "cn.mp3" 687
add 12  "dean blunt vibes 12[ .]*mp3" 759
add 11  "dean blunt vibes 11[ .]*mp3" 854
add 10  "dean blunt vibes 10[ .]*mp3" 568
add 9   "dean blunt vibes 9[ .]*mp3" 693
add 8   "dean blunt vibes 8[ .]*mp3" 59
add L6  "Uptown flipping tulips crack and trading companies*.mp3" 253
add L5  "I*ve been buying Books*.mp3" 475
add L4  "All the time so let me tell you one more time*.mp3" 376
add 7   "dean blunt vibes 7[ .]*mp3" 627
add 6   "dean blunt vibes 6[ .]*mp3" 431
add 5   "dean blunt vibes 5[ .]*mp3" 704
add 4   "dean blunt vibes 4[ .]*mp3" 644
add 3   "dean blunt vibes 3[ .]*mp3" 549
add L3  "Allah Bless the opps Souls*.mp3" 213
add L2  "train music*.mp3" 133
add 2   "dean blunt vibes 2[ .]*mp3" 637
add 1   "dean blunt vibes 1[ .]*mp3" 460
add L1  "I need that shit*.mp3" 120

perl -pi -e "s/^const HAVE_MP3 = .*/const HAVE_MP3 = \"${FOUND# }\";/" "$SITE/data.js"

echo
echo "$COUNT mp3s are in $SITE/audio ($(du -sh "$SITE/audio" | cut -f1 | tr -d ' ')), and data.js lists them."
[ -n "$MISSING" ] && echo "No mp3 for:$MISSING. These keep their YouTube sound."
[ -n "$ODD" ] && echo "Lengths that don't match the video:$ODD"
exit 0
