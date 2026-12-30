#!/bin/bash
# Archives de sources EXACTES du FFmpeg reduit de Brinkyo : l'arbre compile, sans l'historique git.
set -eo pipefail
P=/travail/publier; mkdir -p /s
faire() { e=$1; n=$2; mkdir -p /s/$n; tar xJf /travail/sources/$e.tar.xz -C /s/$n
  c=$(git -C /s/$n rev-parse HEAD 2>/dev/null || true); find /s/$n -name .git -prune -exec rm -rf {} + ; find /s/$n -name .svn -prune -exec rm -rf {} +
  [ $n = opus ] && rm -f /s/opus/dnn/*_data.c /s/opus/dnn/*_data.h /s/opus/dnn/models/* /s/opus/opus_data-*.tar.gz 2>/dev/null
  tar --sort=name --owner=0 --group=0 --numeric-owner --mtime='2026-12-29 00:00Z' -C /s -cf - $n | xz -T3 -6 > $P/$n-source.tar.xz
  echo "$n|$c|$(stat -c %s $P/$n-source.tar.xz)|$(sha256sum $P/$n-source.tar.xz | cut -d' ' -f1)" >> $P/liste.txt; rm -rf /s/$n; }
git config --global --add safe.directory '*'; rm -f $P/liste.txt
for x in "10-mingw-std-threads mingw-std-threads" "10-mingw mingw-w64" "20-libiconv libiconv" "20-zlib zlib" "50-amf amf" "50-ffnvcodec nv-codec-headers" "50-libmp3lame lame" "50-libopus opus" "50-libvpx libvpx" "50-libzmq libzmq" "50-onevpl libvpl"; do faire $x & done; wait
cat $P/liste.txt
