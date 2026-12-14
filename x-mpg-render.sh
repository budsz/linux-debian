#!/usr/bin/dash
# IT Support & Development.
# Copyright (c) 2026, Studio Family Karaoke.
# All rights reserved.
#

WORKDIR="M-ONE"
BASEDIR="/home/`whoami`/$WORKDIR"
FINSDIR="$BASEDIR/Finished/FIN"
LOGODIR="$BASEDIR/logos"
LOGONAME="fin"
FFBIN="/usr/local/ffmpeg/bin/ffmpeg"
FFOPT="-hide_banner -nostdin -y"

# Move to basedir.
if [ ! -d "$BASEDIR" ]; then
    mkdir $BASEDIR
    cd $BASEDIR
else
    cd $BASEDIR
fi

# Check FIN directory.
if [ ! -d "$FINSDIR" ]; then
    mkdir $FINSDIR
fi

# Check logo directory.
if [ ! -d "$LOGODIR" ]; then
    mkdir $LOGODIR
fi

# Built list base on audio files.
IFL="$(find * -type f -name "x-aud-*" | sort -V)"
if [ -z "$IFL" ]; then
    echo "Audio files (x-aud-*) doesn't exists!"
    return 1
fi

# Main process.
echo "${IFL}" | while read -r xfiles
do
    ## Get layout SINGER - TITLE - ANALOG format from audio files.
    xpfiles="${xfiles#x-aud-}"; xffiles="${xpfiles%.*}"

    ## Build list audio/video files except instrument files.
    xafiles="$(find * -type f -name "x-aud-*$xffiles*" \! -iname "*_(Instrumental)*")"
    xvfiles="$(find * -type f -name "x-vid-*$xffiles*")"

    ## Random logo files.
    ranlogo="$(find $LOGODIR -maxdepth 1 -type f -name "$LOGONAME-*.svg" | shuf -n 1)"

    ## Rendering audio + video + logo.
    if [ -n "$xafiles" ] && [ -n "$xvfiles" ]; then
        ## Checking video-width files.
        wvfiles="$(ffprobe -v error -select_streams v:0 -show_entries stream=width -of default=noprint_wrappers=1:nokey=1 -i "$xvfiles" | grep -Eo '[0-9]+')"

        ### Normalisation video-width files.
        vw="$(printf '%s\n' "$wvfiles" | awk  '
        {
            vw = $1
            if (vw > 1280)                          print "70:70"
            else if (vw >= 854 && vw <= 1280 )      print "60:60"
            else                                    print "50:50"
        }')"

        ## Checking frame-rate files.
        frfiles="$(ffprobe -v error -select_streams v:0 -show_entries stream=r_frame_rate -of default=noprint_wrappers=1:nokey=1 -i "$xvfiles")"

        ### Normalisation frame-rate files.
        fr="$(printf '%s\n' "$frfiles" | awk -F'/' '
        {
            num = $1 + 0
            den = ($2 == "" || $2 == 0) ? 1 : $2 + 0
            fps = (num > 0) ? num / den : 25

            if (fps > 23.5 && fps < 23.99)          print "24000/1001"
            else if (fps >= 23.99 && fps < 24.5)    print "24"
            else if (fps >= 24.5 && fps < 27.5)     print "25"
            else if (fps >= 27.5 && fps < 29.99)    print "30000/1001"
            else if (fps >= 29.99 && fps <= 30.5)   print "30"
            else                                    print "25"
        }')"

        ## Render all files.
        $FFBIN $FFOPT -i "$xafiles" -i "$xvfiles" -loop 1 -i "$ranlogo" \
        -filter_complex "[0:a]pan=stereo|c0=c0|c1=c1[audio]; \
                         [1:v]scale=-2:720,format=yuv420p[video]; \
                         [2:v]scale=$vw,format=rgba,split=2[l1][l2]; \
                         [l2]geq=r=255:g=255:b=255:a='alpha(X,Y)*if(lt(mod(T,4),0.8),exp(-pow((X+Y-mod(T,4)*200)/12,2))*0.8,0)'[shimmer]; \
                         [l1][shimmer]overlay=0:0[logo_eff]; \
                         [video][logo_eff]overlay=x=main_w-overlay_w-40:y=40:format=yuv420:shortest=1[outv]" \
        -map "[outv]" -c:v mpeg2video -pix_fmt yuv420p -b:v 2000k -bufsize 3000k -maxrate 6000k -r $fr -qmax 31 -lmax 31*QP2LAMBDA -trellis 1 \
        -map "[audio]" -c:a mp2 -b:a 224k -ar 48000 -muxrate 10080k "$FINSDIR/$xffiles.mpg"
    else
        echo "$xffiles: Audio/video/logo files: NULL -OR- target file already exists."
    fi
done

# CD current directory.
cd
