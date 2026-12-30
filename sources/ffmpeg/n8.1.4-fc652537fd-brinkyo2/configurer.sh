#!/bin/bash
# Liste BLANCHE : --disable-everything puis seulement les composants employes (inventaire du code, 29/12/2026).
set -e
v() { local IFS=,; echo "$*"; }
ENC=$(v h264_nvenc h264_qsv h264_amf h264_mf libmp3lame libopus libvpx_vp8 rawvideo wrapped_avframe pcm_s16le pcm_f32le pcm_alaw pcm_mulaw adpcm_g722)
DEC=$(v rawvideo wrapped_avframe bmp mjpeg mp3 mp3float libopus libvpx_vp8 pcm_u8 pcm_s16le pcm_s24le pcm_s32le pcm_f32le pcm_alaw pcm_mulaw adpcm_g722)
MUX=$(v matroska mp4 mov hls mpegts ogg null rawvideo framecrc pcm_s16le pcm_f32le)
DEM=$(v matroska mov concat rawvideo pcm_s16le pcm_f32le)
FIL=$(v ddagrab gfxcapture hwdownload hwupload format aformat scale color testsrc2 sine anullsrc setpts asetpts fps drawbox streamselect zmq aresample null anull split overlay pad crop trim atrim setsar settb select)
./configure --prefix=/ff/prefix --pkg-config-flags=--static $FFBUILD_TARGET_FLAGS \
  --enable-version3 --disable-debug --enable-shared --disable-static --disable-doc --disable-ffplay --disable-ffprobe \
  --disable-autodetect --disable-everything --enable-w32threads --enable-d3d11va --enable-dxva2 --enable-mediafoundation \
  --enable-zlib --enable-amf --enable-ffnvcodec --enable-nvenc --enable-libvpl --enable-libmp3lame --enable-libopus --enable-libvpx --enable-libzmq \
  --enable-encoder="$ENC" --enable-decoder="$DEC" --enable-muxer="$MUX" --enable-demuxer="$DEM" --enable-filter="$FIL" \
  --enable-parser=h264,mpegaudio,opus,vp8 --enable-bsf=h264_mp4toannexb,extract_extradata,null --enable-protocol=file,pipe,tcp \
  --enable-indev=lavfi,gdigrab,dshow \
  --cc="$CC" --cxx="$CXX" --ar="$AR" --ranlib="$RANLIB" --nm="$NM" --extra-version="brinkyo-20261230" || { tail -30 ffbuild/config.log; exit 1; }
