#!/usr/bin/env bash
# Builds AnyLens for the testers, in a checkout of its code: the APK for an emulator (x86_64), and
# the PC app for Linux. The testers' phone is "plugged in" to that PC app (start.sh), because
# without a PC most of the phone's screens stay closed. Changes only this checkout.
set -euo pipefail
NDK=${ANDROID_NDK_LATEST_HOME:-${ANDROID_NDK_HOME:?no Android NDK on this machine}}
rustup target add x86_64-linux-android
export CARGO_TARGET_X86_64_LINUX_ANDROID_LINKER="$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin/x86_64-linux-android26-clang"
(cd android/rust && cargo build --release --locked --target x86_64-linux-android)
install -D android/rust/target/x86_64-linux-android/release/libanylens.so android/app/src/main/jniLibs/x86_64/libanylens.so

# The repository holds the settings of the PC it is written on: another SDK folder, and real phones only
echo "sdk.dir=$ANDROID_HOME" > android/local.properties
sed -i "s/^\( *abiFilters\) .*/\1 'x86_64'/" android/app/build.gradle
grep -q "abiFilters 'x86_64'" android/app/build.gradle
# The Gradle that docs/DEVELOPMENT.md names: the runner's own can be too new for the Android plugin
W=$(mktemp -d); touch "$W/settings.gradle"
(cd "$W" && gradle -q wrapper --gradle-version 8.7)
"$W/gradlew" -p android assembleDebug

cargo build --release --locked -p windows-app
cp target/release/anylens "$GITHUB_WORKSPACE/companion"
