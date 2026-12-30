#!/bin/bash
# FFmpeg LGPL REDUIT de Brinkyo (29/12/2026) : seulement ce que l'application emploie, aucun encodeur ni decodeur AAC,
# HEVC, VVC, AC-3, AMR, et aucun encodeur ni decodeur H.264 propre (l'encodage H.264 est celui de Windows ou du pilote
# de la carte graphique). Recette publique BtbN/FFmpeg-Builds au commit 0b392d46, memes versions epinglees.
# Usage (dans l'image de compilation) : construire_ffmpeg_brinkyo.sh   — /recette (ro), /sources, /sortie montes.
set -eo pipefail
export TARGET=win64 VARIANT=lgpl-shared ADDINS_STR=8.1 FFVER=801 REPO=btbn/ffmpeg-builds
FF_COMMIT=fc652537fd46691a7f29c9dcd2de4aaca45cec6f
ETAPES="10-mingw 10-mingw-std-threads 20-libiconv 20-zlib 50-amf 50-ffnvcodec 50-libmp3lame 50-libopus 50-libvpx 50-libzmq 50-onevpl"
cp -r /recette /r && cd /r && chmod +x util/*.sh && cp util/run_stage.sh /usr/bin/run_stage && chmod +x /usr/bin/run_stage
# libvpx : VP8 seul (VP9 inutilise)
sed -i 's/--enable-vp9-highbitdepth/--disable-vp9/' scripts.d/50-libvpx.sh
source util/dl_functions.sh
ffbuild_ffver() { echo 801; }; export -f ffbuild_ffver
telecharger() { ( e="$1"; f="/sources/$e.tar.xz"; [ -s "$f" ] && exit 0
  set -e; shopt -s dotglob; source /r/util/dl_functions.sh; export STAGENAME=$e; source "/r/scripts.d/$e.sh"
  cmd="$(ffbuild_dockerdl)"; mkdir -p "/dl/$e"; cd "/dl/$e"; eval "set -e; $cmd" > "/sortie/dl_$e.log" 2>&1
  tar -I 'xz -T4 -1' -cpf "$f.tmp" . ; mv "$f.tmp" "$f" ); }
echo "== telechargements $(date +%T)"; for e in $ETAPES; do telecharger $e & done
( [ -s /sources/ffmpeg.tar.xz ] || { git clone -q --filter=blob:none --branch=release/8.1 https://github.com/FFmpeg/FFmpeg.git /dl/ffmpeg && cd /dl/ffmpeg && git checkout -q $FF_COMMIT && ffbuild/version.sh . > VERSION_BRINKYO && tar -I 'xz -T4 -1' -cf /sources/ffmpeg.tar.xz . ; } ) &
wait; for e in $ETAPES ffmpeg; do [ -s /sources/$e.tar.xz ] || { echo "SOURCE ABSENTE $e"; tail -5 /sortie/dl_$e.log; exit 1; }; done
for e in $ETAPES; do echo "== $e $(date +%T)"; ln -sf /sources/$e.tar.xz /cache.tar.xz
  STAGENAME=$e SELF=scripts.d/$e.sh run_stage "/r/scripts.d/$e.sh" > "/sortie/etape_$e.log" 2>&1 || { tail -15 "/sortie/etape_$e.log"; exit 1; }
  [ -d "$FFBUILD_DESTDIR" ] && cp -a "$FFBUILD_DESTDIR"/. / && rm -rf "$FFBUILD_DESTDIR"; done
echo "== ffmpeg $(date +%T)"; mkdir -p /ff && cd /ff && tar xaf /sources/ffmpeg.tar.xz && git config --global --add safe.directory /ff
bash /outils/configurer.sh 2>&1 | tee /sortie/configure.log | tail -5
make -j"${COEURS:-12}" > /sortie/make.log 2>&1 || { tail -20 /sortie/make.log; exit 1; }
make install > /sortie/install.log 2>&1
rm -rf /sortie/bin; mkdir -p /sortie/bin; cp /ff/prefix/bin/*.dll /ff/prefix/bin/ffmpeg.exe /sortie/bin/; cp COPYING.LGPLv3 /sortie/bin/ffmpeg-LICENSE.txt
cp config.h config_components.h ffbuild/config.mak /sortie/ ; echo "== FINI $(date +%T)"; ls -la /sortie/bin
