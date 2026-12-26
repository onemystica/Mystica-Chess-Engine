#!/bin/bash
set -e
cd "$(dirname "$0")"
BIN="$ANDROID_NDK_LATEST_HOME/toolchains/llvm/prebuilt/linux-x86_64/bin"
for pair in arm64-v8a:aarch64-linux-android21 armeabi-v7a:armv7a-linux-androideabi21 x86_64:x86_64-linux-android21; do
  abi="${pair%:*}"; triple="${pair#*:}"
  out="app/src/main/jniLibs/$abi"
  mkdir -p "$out"
  "$BIN/$triple-clang++" -std=c++17 -O3 -fPIE -pie -static-libstdc++ -Wl,-z,max-page-size=16384 engine/mystica.cpp -o "$out/libmystica.so"
  "$BIN/llvm-strip" "$out/libmystica.so"
done
curl -sSfL -o /tmp/gradle.zip https://services.gradle.org/distributions/gradle-8.7-bin.zip
unzip -qo /tmp/gradle.zip -d /tmp
export JAVA_HOME="$JAVA_HOME_17_X64"
/tmp/gradle-8.7/bin/gradle assembleDebug --no-daemon
