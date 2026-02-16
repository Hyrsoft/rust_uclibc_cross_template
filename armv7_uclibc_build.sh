#!/bin/bash
set -e

# 1. 基础路径配置
SDK_PATH="/home/hao/projects/luckfox-pico/tools/linux/toolchain/arm-rockchip830-linux-uclibcgnueabihf"
SYSROOT="$SDK_PATH/arm-rockchip830-linux-uclibcgnueabihf/sysroot"
TARGET=armv7-unknown-linux-uclibceabihf

CROSS_GCC="$SDK_PATH/bin/arm-rockchip830-linux-uclibcgnueabihf-gcc"
AR="$SDK_PATH/bin/arm-rockchip830-linux-uclibcgnueabihf-ar"

STUB_DIR="$(pwd)/uclibc_stub"

echo "=== Step 1: build auxval stub ==="

mkdir -p "$STUB_DIR"

# 编译 stub
$CROSS_GCC -c auxval_stub.c -o "$STUB_DIR/auxval_stub.o"

# 生成静态库
$AR rcs "$STUB_DIR/libauxval_stub.a" "$STUB_DIR/auxval_stub.o"

echo "Stub library built at $STUB_DIR/libauxval_stub.a"

echo "=== Step 2: setup environment ==="

export CC_armv7_unknown_linux_uclibceabihf="$CROSS_GCC"
export CXX_armv7_unknown_linux_uclibceabihf="$SDK_PATH/bin/arm-rockchip830-linux-uclibcgnueabihf-g++"

export PKG_CONFIG_ALLOW_CROSS=1
export PKG_CONFIG_PATH=""
export PKG_CONFIG_LIBDIR="$SYSROOT/usr/lib/pkgconfig:$SYSROOT/usr/share/pkgconfig"
export PKG_CONFIG_SYSROOT_DIR="$SYSROOT"

echo "=== Step 3: build Rust project ==="

cargo +nightly build \
    -Z build-std=std,panic_abort \
    --target $TARGET
