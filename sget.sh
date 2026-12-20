#!/usr/bin/dash
# IT Support & Development.
# Copyright (c) 2025, Studio Family Karaoke.
# All rights reserved.
#

WORKDIR="M-ONE"
#WORKDIR="TMP"
BASEDIR="/home/`whoami`/$WORKDIR"
UUIDG="$(uuidgen)"
FFBIN="/usr/local/ffmpeg/bin/ffmpeg"
FFOPT="-hide_banner -loglevel error -y"
RANFN="$(tr -dc '0-9a-z' < /dev/urandom | head -c 7)"
YTOPT="--no-warnings --force-overwrites -4 --cookies-from-browser firefox:~/.mozilla/firefox/"
YTOPS="--no-warnings --force-overwrites -4 --cookies-from-browser firefox:~/.mozilla/firefox/"
_tmpfile="/tmp/$(basename $0 .sh)-$RANFN.tmp"

# Include function.
. "$(dirname $0)/cc-function.sh"       # CC() function include file.

#IDX="$(echo "$1" | sed 's/ /_/g' | tr '[:upper:]' '[:lower:]')"
#IDX="$(echo "$1" | tr '[:upper:]' '[:lower:]' | awk '{for(i=1;i<=NF;i++){ $i=toupper(substr($i,1,1)) substr($i,2) }}1')"
IDX1="$(echo "$1" | iconv -f UTF-8 -t ASCII//TRANSLIT | CC | awk -F ' - ' '{print $1}')"
IDX2="$(echo "$1" | iconv -f UTF-8 -t ASCII//TRANSLIT | CC | awk -F ' - ' '{print $2}')"
IDX3="$(echo "$1" | CC | tr '[:lower:]' '[:upper:]' | awk -F ' - ' '{print $3}')"
IDX="$(echo "${IDX1} - ${IDX2} - ${IDX3}" | sed 's/  */ /g')"

URL="$2"
sublangs="$3"

# Check subtitle args-param ($3).
if [ -z "$sublangs" ]; then
    echo "Subtitle cannot be NULL! -- Please use yt-dlp --list-subs [URL]"
    return 1
fi

# Move to basedir.
if [ ! -d "$BASEDIR" ]; then
    mkdir $BASEDIR
    cd $BASEDIR
else
    cd $BASEDIR
fi

# Grab all available list of audio/video format.
yt-dlp $YTOPT -F "$URL" > $_tmpfile

# Grab audio format base on list.
awebmf="$(grep 'audio only' $_tmpfile | grep 'medium, webm_dash' | tail -n1 | awk '{print $1}')"
am4af="$(grep 'audio only' $_tmpfile | grep 'medium, m4a_dash' | tail -n1 | awk '{print $1}')"

# Grab video format base on list.
vs720p="$(grep 'video only' $_tmpfile | grep -w '720.*, mp4_dash' | awk '{print $1}')"
vs480p="$(grep 'video only' $_tmpfile | grep -w '480.*, mp4_dash' | awk '{print $1}')"
vs360p="$(grep 'video only' $_tmpfile | grep -w '360.*, mp4_dash' | awk '{print $1}')"
vs240p="$(grep 'video only' $_tmpfile | grep -w '240.*, mp4_dash' | awk '{print $1}')"

vs12xx="$(grep '12[0-9][0-9]x' $_tmpfile | grep -w 'mp4' | grep 'https' | awk '{print $1}')"
vs8xx="$(grep '8[0-9][0-9]x' $_tmpfile | grep -w 'mp4' | grep 'https' | awk '{print $1}')"
vs6xx="$(grep '6[0-9][0-9]x' $_tmpfile | grep -w 'mp4' | grep 'https' | awk '{print $1}')"
vs4xx="$(grep '4[0-9][0-9]x' $_tmpfile | grep -w 'mp4' | grep 'https' | awk '{print $1}')"

# Audio function.
GETAUD() {
    if [ -z "$awebmf" -a -n "$am4af" ]; then
        yt-dlp $YTOPT -f $am4af -o "d-aud-$IDX.m4a" "$URL"
        cproc=$?
        if [ "$cproc" -eq 1 ]; then
            ccount=0
            until [ "$cproc" -eq 0 ] || [ "$ccount" -eq 2 ]
            do
                yt-dlp $YTOPT -f $am4af -o "d-aud-$IDX.m4a" "$URL"
                cproc=$?
                ccount=$((ccount + 1))
            done
        fi
    elif [ -n "$awebmf" -a -z "$am4af" ]; then
        yt-dlp $YTOPT -f $awebmf -o "d-aud-$IDX.webm" "$URL"
        cproc=$?
        if [ "$cproc" -eq 1 ]; then
            ccount=0
            until [ "$cproc" -eq 0 ] || [ "$ccount" -eq 2 ]
            do
                yt-dlp $YTOPT -f $awebmf -o "d-aud-$IDX.webm" "$URL"
                cproc=$?
                ccount=$((ccount + 1))
            done
        fi
    elif [ -n "$awebmf" -a -n "$am4af" ]; then
        yt-dlp $YTOPT -f "ba[ext=webm]" -o "d-aud-$IDX.webm" "$URL"
        cproc=$?
        if [ "$cproc" -eq 1 ]; then
            ccount=0
            until [ "$cproc" -eq 0 ] || [ "$ccount" -eq 2 ]
            do
                yt-dlp $YTOPT -f "ba[ext=webm]" -o "d-aud-$IDX.webm" "$URL"
                cproc=$?
                ccount=$((ccount + 1))
            done
        fi
    else
        yt-dlp $YTOPT -x --audio-format mp3 -o "d-aud-$IDX.mp3" "$URL"
        cproc=$?
        if [ "$cproc" -eq 1 ]; then
            ccount=0
            until [ "$cproc" -eq 0 ] || [ "$ccount" -eq 2 ]
            do
                yt-dlp $YTOPT -x --audio-format mp3 -o "d-aud-$IDX.mp3" "$URL"
                cproc=$?
                ccount=$((ccount + 1))
            done
        fi
    fi
}

# Download video clip.
## 720p (1280x720).
if [ -n "$vs720p" -a -z "$vs12xx" ]; then
    echo "$vs720p" | tail -n 1 | while read -r vr720p
    do
        GETAUD
        yt-dlp $YTOPS -o "$UUIDG.%(ext)s" --write-subs --write-auto-subs --sub-langs "$sublangs" --skip-download "$URL"
        yt-dlp $YTOPT -f $vr720p -o "$UUIDG.mp4" "$URL"
        cproc=$?
        if [ "$cproc" -eq 1 ]; then
            ccount=0
            until [ "$cproc" -eq 0 ] || [ "$ccount" -eq 2 ]
            do
                yt-dlp $YTOPT -f $vr720p -o "$UUIDG.mp4" $STOPT "$URL"
                cproc=$?
                ccount=$((ccount + 1))
            done
        fi
    done
elif [ -n "$vs12xx" -a -z "$vs720p" ]; then
    echo "$vs12xx" | tail -n 1 | while read -r vr12xx
    do
        yt-dlp $YTOPS -o "d-aud+d-vid-$UUIDG" --write-subs --write-auto-subs --sub-langs "$sublangs" --skip-download "$URL"
        yt-dlp $YTOPT -f $vr12xx -o "d-aud+d-vid-$UUIDG.mp4" "$URL"
        cproc=$?
        if [ "$cproc" -eq 1 ]; then
            ccount=0
            until [ "$cproc" -eq 0 ] || [ "$ccount" -eq 2 ]
            do
                yt-dlp $YTOPT -f $vr12xx -o "d-aud+d-vid-$UUIDG.mp4" $STOPT "$URL"
                cproc=$?
                ccount=$((ccount + 1))
            done
        fi

        $FFBIN $FFOPT -i "d-aud+d-vid-$UUIDG.mp4" -vn -acodec copy "d-aud-$IDX.m4a"
        echo "Creating d-aud-$IDX.m4a file has been successful."

        $FFBIN $FFOPT -i "d-aud+d-vid-$UUIDG.mp4" -c:v copy -an "$UUIDG.mp4"
        echo "Creating $UUIDG.mp4 file has been successful."
    done
elif [ -n "$vs720p" -a -n "$vs12xx" ]; then
    echo "$vs720p" | tail -n 1 | while read -r vr720p
    do
        GETAUD
        yt-dlp $YTOPS -o "$UUIDG.%(ext)s" --write-subs --write-auto-subs --sub-langs "$sublangs" --skip-download "$URL"
        yt-dlp $YTOPT -f $vr720p -o "$UUIDG.mp4" "$URL"
        cproc=$?
        if [ "$cproc" -eq 1 ]; then
            ccount=0
            until [ "$cproc" -eq 0 ] || [ "$ccount" -eq 2 ]
            do
                yt-dlp $YTOPT -f $vr720p -o "$UUIDG.mp4" $STOPT "$URL"
                cproc=$?
                ccount=$((ccount + 1))
            done
        fi
    done

## 480p (854x480).
elif [ -n "$vs480p" -a -z "$vs8xx" ]; then
    echo "$vs480p" | tail -n 1 | while read -r vr480p
    do
        GETAUD
        yt-dlp $YTOPS -o "$UUIDG.%(ext)s" --write-subs --write-auto-subs --sub-langs "$sublangs" --skip-download "$URL"
        yt-dlp $YTOPT -f $vr480p -o "$UUIDG.mp4" $STOPT "$URL"
        cproc=$?
        if [ "$cproc" -eq 1 ]; then
            ccount=0
            until [ "$cproc" -eq 0 ] || [ "$ccount" -eq 2 ]
            do
                yt-dlp $YTOPT -f $vr480p -o "$UUIDG.mp4" $STOPT "$URL"
                cproc=$?
                ccount=$((ccount + 1))
            done
        fi
    done
elif [ -n "$vs8xx" -a -z "$vs480p" ]; then
    echo "$vs8xx" | tail -n 1 | while read -r vr8xx
    do
        yt-dlp $YTOPS -o "d-aud+d-vid-$UUIDG" --write-subs --write-auto-subs --sub-langs "$sublangs" --skip-download "$URL"
        yt-dlp $YTOPT -f $vr8xx -o "d-aud+d-vid-$UUIDG.mp4" $STOPT "$URL"
        cproc=$?
        if [ "$cproc" -eq 1 ]; then
            ccount=0
            until [ "$cproc" -eq 0 ] || [ "$ccount" -eq 2 ]
            do
                yt-dlp $YTOPT -f $vr8xx -o "d-aud+d-vid-$UUIDG.mp4" $STOPT "$URL"
                cproc=$?
                ccount=$((ccount + 1))
            done
        fi

        $FFBIN $FFOPT -i "d-aud+d-vid-$UUIDG.mp4" -vn -acodec copy "d-aud-$IDX.m4a"
        echo "Creating d-aud-$IDX.m4a file has been successful."

        $FFBIN $FFOPT -i "d-aud+d-vid-$UUIDG.mp4" -c:v copy -an "$UUIDG.mp4"
        echo "Creating $UUIDG.mp4 file has been successful."
    done
elif [ -n "$vs480p" -a -n "$vs8xx" ]; then
    echo "$vs480p" | tail -n 1 | while read -r vr480p
    do
        GETAUD
        yt-dlp $YTOPS -o "$UUIDG.%(ext)s" --write-subs --write-auto-subs --sub-langs "$sublangs" --skip-download "$URL"
        yt-dlp $YTOPT -f $vr480p -o "$UUIDG.mp4" $STOPT "$URL"
        cproc=$?
        if [ "$cproc" -eq 1 ]; then
            ccount=0
            until [ "$cproc" -eq 0 ] || [ "$ccount" -eq 2 ]
            do
                yt-dlp $YTOPT -f $vr480p -o "$UUIDG.mp4" $STOPT "$URL"
                cproc=$?
                ccount=$((ccount + 1))
            done
        fi
    done

## 360p (640x360).
elif [ -n "$vs360p" -a -z "$vs6xx" ]; then
    echo "$vs360p" | tail -n 1 | while read -r vr360p
    do
        GETAUD
        yt-dlp $YTOPS -o "$UUIDG.%(ext)s" --write-subs --write-auto-subs --sub-langs "$sublangs" --skip-download "$URL"
        yt-dlp $YTOPT -f $vr360p -o "$UUIDG.mp4" $STOPT "$URL"
        cproc=$?
        if [ "$cproc" -eq 1 ]; then
            ccount=0
            until [ "$cproc" -eq 0 ] || [ "$ccount" -eq 2 ]
            do
                yt-dlp $YTOPT -f $vr360p -o "$UUIDG.mp4" $STOPT "$URL"
                cproc=$?
                ccount=$((ccount + 1))
            done
        fi
    done
elif [ -n "$vs6xx" -a -z "$vs360p" ]; then
    echo "$vs6xx" | tail -n 1 | while read -r vr6xx
    do
        yt-dlp $YTOPS -o "d-aud+d-vid-$UUIDG" --write-subs --write-auto-subs --sub-langs "$sublangs" --skip-download "$URL"
        yt-dlp $YTOPT -f $vr6xx -o "d-aud+d-vid-$UUIDG.mp4" $STOPT "$URL"
        cproc=$?
        if [ "$cproc" -eq 1 ]; then
            ccount=0
            until [ "$cproc" -eq 0 ] || [ "$ccount" -eq 2 ]
            do
                yt-dlp $YTOPT -f $vr6xx -o "d-aud+d-vid-$UUIDG.mp4" $STOPT "$URL"
                cproc=$?
                ccount=$((ccount + 1))
            done
        fi

        $FFBIN $FFOPT -i "d-aud+d-vid-$UUIDG.mp4" -vn -acodec copy "d-aud-$IDX.m4a"
        echo "Creating d-aud-$IDX.m4a file has been successful."

        $FFBIN $FFOPT -i "d-aud+d-vid-$UUIDG.mp4" -c:v copy -an "$UUIDG.mp4"
        echo "Creating $UUIDG.mp4 file has been successful."
    done
elif [ -n "$vs360p" -a -n "$vs6xx" ]; then
    echo "$vs360p" | tail -n 1 | while read -r vr360p
    do
        GETAUD
        yt-dlp $YTOPS -o "$UUIDG.%(ext)s" --write-subs --write-auto-subs --sub-langs "$sublangs" --skip-download "$URL"
        yt-dlp $YTOPT -f $vr360p -o "$UUIDG.mp4" $STOPT "$URL"
        cproc=$?
        if [ "$cproc" -eq 1 ]; then
            ccount=0
            until [ "$cproc" -eq 0 ] || [ "$ccount" -eq 2 ]
            do
                yt-dlp $YTOPT -f $vr360p -o "$UUIDG.mp4" $STOPT "$URL"
                cproc=$?
                ccount=$((ccount + 1))
            done
        fi
    done

## 240p (426×240).
elif [ -n "$vs240p" -a -z "$vs4xx" ]; then
    echo "$vs240p" | tail -n 1 | while read -r vr240p
    do
        GETAUD
        yt-dlp $YTOPS -o "$UUIDG.%(ext)s" --write-subs --write-auto-subs --sub-langs "$sublangs" --skip-download "$URL"
        yt-dlp $YTOPT -f $vr240p -o "$UUIDG.mp4" $STOPT "$URL"
        cproc=$?
        if [ "$cproc" -eq 1 ]; then
            ccount=0
            until [ "$cproc" -eq 0 ] || [ "$ccount" -eq 2 ]
            do
                yt-dlp $YTOPT -f $vr240p -o "$UUIDG.mp4" $STOPT "$URL"
                cproc=$?
                ccount=$((ccount + 1))
            done
        fi
    done
elif [ -n "$vs4xx" -a -z "$vs240p" ]; then
    echo "$vs4xx" | tail -n 1 | while read -r vr3xx
    do
        yt-dlp $YTOPS -o "d-aud+d-vid-$UUIDG" --write-subs --write-auto-subs --sub-langs "$sublangs" --skip-download "$URL"
        yt-dlp $YTOPT -f $vr3xx -o "d-aud+d-vid-$UUIDG.mp4" $STOPT "$URL"
        cproc=$?
        if [ "$cproc" -eq 1 ]; then
            ccount=0
            until [ "$cproc" -eq 0 ] || [ "$ccount" -eq 2 ]
            do
                yt-dlp $YTOPT -f $vr3xx -o "d-aud+d-vid-$UUIDG.mp4" $STOPT "$URL"
                cproc=$?
                ccount=$((ccount + 1))
            done
        fi

        $FFBIN $FFOPT -i "d-aud+d-vid-$UUIDG.mp4" -vn -acodec copy "d-aud-$IDX.m4a"
        echo "Creating d-aud-$IDX.m4a file has been successful."

        $FFBIN $FFOPT -i "d-aud+d-vid-$UUIDG.mp4" -c:v copy -an "$UUIDG.mp4"
        echo "Creating $UUIDG.mp4 file has been successful."
    done
elif [ -n "$vs240p" -a -n "$vs4xx" ]; then
    echo "$vs240p" | tail -n 1 | while read -r vr240p
    do
        GETAUD
        yt-dlp $YTOPS -o "$UUIDG.%(ext)s" --write-subs --write-auto-subs --sub-langs "$sublangs" --skip-download "$URL"
        yt-dlp $YTOPT -f $vr240p -o "$UUIDG.mp4" $STOPT "$URL"
        cproc=$?
        if [ "$cproc" -eq 1 ]; then
            ccount=0
            until [ "$cproc" -eq 0 ] || [ "$ccount" -eq 2 ]
            do
                yt-dlp $YTOPT -f $vr240p -o "$UUIDG.mp4" $STOPT "$URL"
                cproc=$?
                ccount=$((ccount + 1))
            done
        fi
    done
else
    echo "Video format not available!"
fi

# Checking exist or not for subtitle files.
vtten="$(ls *$UUIDG.en*.vtt 2> /dev/null)"
vttid="$(ls *$UUIDG.id*.vtt 2> /dev/null)"
vttja="$(ls *$UUIDG.ja*.vtt 2> /dev/null)"
vttjv="$(ls *$UUIDG.jv*.vtt 2> /dev/null)"
vttms="$(ls *$UUIDG.ms*.vtt 2> /dev/null)"
vttsu="$(ls *$UUIDG.su*.vtt 2> /dev/null)"
vttth="$(ls *$UUIDG.th*.vtt 2> /dev/null)"
vttst="$(ls st.vtt 2> /dev/null)"

# Ass's substitle style.
#sub_ass_style="subtitles=${UUIDG}.ass:force_style='FontName=Anton,FontSize=30,BorderStyle=4,OutlineColour=&H80000000&,Outline=10'"
sub_ass_style="subtitles=${UUIDG}.ass:force_style='FontName=Anton,FontSize=30,BorderStyle=4,BackColour=&H80000000,Outline=0,Shadow=0"

# Burning subtitle to video.
if [ -f "$UUIDG.mp4" ] && [ -f "$vtten" ]; then
    $FFBIN $FFOPT -i "$vtten" $UUIDG.ass
    $FFBIN $FFOPT -i "$UUIDG.mp4" -vf "$sub_ass_style" "d-vid-$IDX.mp4"

    # Extract audio from video.
    #$FFBIN $FFOPT -i "sub-d-vid-$IDX.mp4" -map 0:a -b:a 192K "d-aud-$IDX.mp3"

    # Remove all audio from video.
    #$FFBIN $FFOPT -i "sub-d-vid-$IDX.mp4" -c copy -an "vid-noaudio-$IDX.mp4"
elif [ -f "$UUIDG.mp4" ] && [ -f "$vttid" ]; then
    $FFBIN $FFOPT -i "$vttid" $UUIDG.ass
    $FFBIN $FFOPT -i "$UUIDG.mp4" -vf "$sub_ass_style" "d-vid-$IDX.mp4"
    echo "Creating d-vid-$IDX.mp4 file has been successful."
elif [ -f "$UUIDG.mp4" ] && [ -f "$vttja" ]; then
    $FFBIN $FFOPT -i "$vttja" $UUIDG.ass
    $FFBIN $FFOPT -i "$UUIDG.mp4" -vf "$sub_ass_style" "d-vid-$IDX.mp4"
    echo "Creating d-vid-$IDX.mp4 file has been successful."
elif [ -f "$UUIDG.mp4" ] && [ -f "$vttjv" ]; then
    $FFBIN $FFOPT -i "$vttjv" $UUIDG.ass
    $FFBIN $FFOPT -i "$UUIDG.mp4" -vf "$sub_ass_style" "d-vid-$IDX.mp4"
    echo "Creating d-vid-$IDX.mp4 file has been successful."
elif [ -f "$UUIDG.mp4" ] && [ -f "$vttms" ]; then
    $FFBIN $FFOPT -i "$vttms" $UUIDG.ass
    $FFBIN $FFOPT -i "$UUIDG.mp4" -vf "$sub_ass_style" "d-vid-$IDX.mp4"
    echo "Creating d-vid-$IDX.mp4 file has been successful."
elif [ -f "$UUIDG.mp4" ] && [ -f "$vttsu" ]; then
    $FFBIN $FFOPT -i "$vttsu" $UUIDG.ass
    $FFBIN $FFOPT -i "$UUIDG.mp4" -vf "$sub_ass_style" "d-vid-$IDX.mp4"
    echo "Creating d-vid-$IDX.mp4 file has been successful."
elif [ -f "$UUIDG.mp4" ] && [ -f "$vttth" ]; then
    $FFBIN $FFOPT -i "$vttth" $UUIDG.ass
    $FFBIN $FFOPT -i "$UUIDG.mp4" -vf "$sub_ass_style" "d-vid-$IDX.mp4"
    echo "Creating d-vid-$IDX.mp4 file has been successful."
elif [ -f "$UUIDG.mp4" ] && [ -f "$vttst" ]; then
    $FFBIN $FFOPT -i "$vttst" $UUIDG.ass
    $FFBIN $FFOPT -i "$UUIDG.mp4" -vf "$sub_ass_style" "d-vid-$IDX.mp4"
    echo "Creating d-vid-$IDX.mp4 file has been successful."
else
    echo "Subtitle files not found!"
fi

# Remove ${_tmpfile}, *"$UUIDG"*.
rm -f $_tmpfile *${UUIDG}* st.vtt

# CD current directory.
cd

# Line Separator.
echo " "
