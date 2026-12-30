#!/bin/bash
# Reconstruit ffmpeg.exe et ses 7 DLL a partir des SEULES archives de ce dossier (aucun reseau necessaire).
#   docker run --rm --network none -v "$PWD:/archives:ro" -v "$PWD/../resultat:/sortie" \
#     ghcr.io/btbn/ffmpeg-builds/base-win64@sha256:4e953757f189eca1bd70a29831af35a0d7b6f5c783939179fabafff64ea82f0d \
#     bash /archives/reconstruire_depuis_archives.sh
# Chaque archive est remise a la forme attendue par construire_ffmpeg_brinkyo.sh (contenu a la racine).
set -eo pipefail
cd /archives && sha256sum -c --quiet SHA256SUMS
mkdir -p /sources /recette /outils /x
tar xzf /archives/ffmpeg-builds-recette-0b392d46.tar.gz -C /recette --strip-components=1
cp /archives/construire_ffmpeg_brinkyo.sh /archives/configurer.sh /outils/
refaire() { mkdir -p "/x/$2"; tar xf "/archives/$1" -C "/x/$2" --strip-components=1
  if [ "$2" = ffmpeg ]; then echo n8.1.4-43-gfc652537fd > /x/ffmpeg/VERSION; fi
  tar -I 'xz -T4 -0' -C "/x/$2" -cf "/sources/$2.tar.xz" . ; rm -rf "/x/$2"; }
while read -r archive etape; do refaire "$archive" "$etape" & done <<'L'
mingw-w64-source.tar.xz 10-mingw
mingw-std-threads-source.tar.xz 10-mingw-std-threads
libiconv-source.tar.xz 20-libiconv
zlib-source.tar.xz 20-zlib
amf-source.tar.xz 50-amf
nv-codec-headers-source.tar.xz 50-ffnvcodec
lame-source.tar.xz 50-libmp3lame
opus-source.tar.xz 50-libopus
libvpx-source.tar.xz 50-libvpx
libzmq-source.tar.xz 50-libzmq
libvpl-source.tar.xz 50-onevpl
ffmpeg-n8.1.4-fc652537fd-source.tar.gz ffmpeg
L
wait
# LAME inscrit dans sa version le numero de revision lu par svnversion, et la date du jour. L'archive n'a pas l'historique
# Subversion : on rend ici la revision des sources livrees et la date de fabrication, pour retrouver exactement les memes octets.
printf '#!/bin/sh\necho 7153M\n' > /usr/local/bin/svnversion && chmod +x /usr/local/bin/svnversion
export SOURCE_DATE_EPOCH=1798588800   # 30/12/2026 00:00 UTC
exec bash /outils/construire_ffmpeg_brinkyo.sh
