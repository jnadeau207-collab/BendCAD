#!/bin/bash
set -eo pipefail
here=$(cd "$(dirname "$0")" && pwd)
out=${1:-$HOME/bc/bendcad}
src=${2:-src/c06/cli.bend}
cin=${3:-}
host=$(df -BG --output=avail /mnt/c 2>/dev/null | tail -1 | tr -dc 0-9)
if [ -n "$host" ] && [ "$host" -lt "${MIN_HOST_GB:-30}" ]; then echo "refusing to build: C: has ${host} GB free" >&2; exit 3; fi
tmp=$(mktemp -d /var/tmp/fastbuild.XXXXXX)
trap 'rm -rf "$tmp"' EXIT
export ZIG_GLOBAL_CACHE_DIR=$tmp/zig ZIG_LOCAL_CACHE_DIR=$tmp/zig
Z=$HOME/.zig/zig/zig
SR=/home/jesse/sysroot/usr
TGT=${TARGET:-}
if [ -z "$TGT" ]; then
  case "$out" in
    *.exe) TGT=windows ;;
    *)
      case "$(uname -s 2>/dev/null || echo Linux)" in
        Darwin) TGT=macos ;;
        *)      TGT=linux ;;
      esac ;;
  esac
fi

GPU_CFLAGS=""
GPU_LDFLAGS=""
GPU_ENABLED=0
if [ "$TGT" = "windows" ]; then
  if [ -z "$CC" ]; then
    CC="$Z cc -target x86_64-windows-gnu"
  fi
  if [ "${CUDA:-1}" != "0" ]; then
    GPU_CFLAGS="-DBEND_CUDA=1"
    GPU_ENABLED=1
  fi
  SYS_LIBS="-lws2_32 -lm"
  LD_EXTRA="-Wl,--stack,268435456"
elif [ "$TGT" = "macos" ]; then
  CC=${CC:-clang}
  if [ "${METAL:-1}" != "0" ]; then
    GPU_CFLAGS="-DBEND_METAL=1"
    GPU_LDFLAGS="-framework Metal -framework Foundation"
    GPU_ENABLED=1
  fi
  SYS_LIBS="-lpthread -lm"
  LD_EXTRA=""
else
  if [ -z "$CC" ]; then
    if [ -x "$HOME/bin/clang" ]; then
      CC="$HOME/bin/clang"
    elif [ -x "$Z" ] && [ -d "$SR" ]; then
      CC="$Z cc -I$SR/include"
      LDX="-L$SR/lib/x86_64-linux-gnu -Wl,--allow-shlib-undefined -Wl,-rpath,$SR/lib/x86_64-linux-gnu"
    else
      CC=clang
    fi
  fi
  if [ "${CUDA:-1}" != "0" ]; then
    CUDA_DIR=""
    for d in "${CUDA_HOME:-}" "${CUDA_PATH:-}" "$HOME/cuda/12.9" /usr/local/cuda /opt/cuda; do
      if [ -n "$d" ] && [ -f "$d/include/nvrtc.h" ]; then CUDA_DIR="$d"; break; fi
    done
    if [ -n "$CUDA_DIR" ]; then
      GPU_CFLAGS="-DBEND_CUDA=1 -I$CUDA_DIR/include"
      GPU_LDFLAGS="-Wl,--disable-new-dtags -L$CUDA_DIR/lib64 -L$CUDA_DIR/lib -Wl,-rpath,$CUDA_DIR/lib64 -Wl,-rpath,$CUDA_DIR/lib"
      if [ -d /usr/lib/wsl/lib ]; then
        GPU_LDFLAGS="-Wl,--disable-new-dtags -L/usr/lib/wsl/lib -Wl,-rpath,/usr/lib/wsl/lib -L$CUDA_DIR/lib64 -L$CUDA_DIR/lib -Wl,-rpath,$CUDA_DIR/lib64 -Wl,-rpath,$CUDA_DIR/lib"
      elif [ -d "$CUDA_DIR/lib64/stubs" ]; then
        GPU_LDFLAGS="$GPU_LDFLAGS -L$CUDA_DIR/lib64/stubs"
      fi
      GPU_LDFLAGS="$GPU_LDFLAGS -lcuda -lnvrtc"
      GPU_ENABLED=1
    fi
  fi
  SYS_LIBS="-lpthread -lm"
  LD_EXTRA="-Wl,--build-id=none"
fi

t0=$(date +%s)
if [ -n "$cin" ]; then cp "$cin" $tmp/cli.c; else
ulimit -s unlimited; export BUN_JSC_maxPerThreadStackUsage=1073741824
for try in 1 2 3 4 5; do
  rc=0
  BEND_NO_TELEMETRY=1 $HOME/.bend/bin/bend "$src" -o $tmp/cli.c || rc=$?
  [ "$rc" -eq 0 ] && break
  [ "$rc" -lt 128 ] && exit "$rc"
done; fi
test -s $tmp/cli.c
if [ -n "$KEEPC" ]; then cp $tmp/cli.c "$KEEPC"; fi
t1=$(date +%s)
python3 "$here/csplit.py" $tmp/cli.c $tmp ${UNITS:-32} > /dev/null
t2=$(date +%s)
export LC_ALL=C
DBG="${DEBUG:+-g}"
DBG="${DBG:--g0}"
LTO="${LTO--flto=thin}"
INL="${INL:-}"
if [ "$TGT" = "macos" ] && [ "$GPU_ENABLED" = "1" ]; then
  (cd "$tmp" && $CC -x objective-c -fobjc-arc -fmodules -O3 -ffp-contract=off $DBG $LTO $INL $GPU_CFLAGS -ffunction-sections -fdata-sections -ffile-prefix-map=$tmp=. ${XCFLAGS:-} -c tu0.c -o tu0.c.o)
  (cd "$tmp" && ls tu*.c | grep -v '^tu0\.c$' | sort | xargs -P ${JOBS:-$(nproc)} -I{} $CC -std=c11 -O3 -ffp-contract=off $DBG $LTO $INL $GPU_CFLAGS -ffunction-sections -fdata-sections -ffile-prefix-map=$tmp=. ${XCFLAGS:-} -c {} -o {}.o)
else
  (cd "$tmp" && ls tu*.c | sort | xargs -P ${JOBS:-$(nproc)} -I{} $CC -std=c11 -O3 -ffp-contract=off $DBG $LTO $INL $GPU_CFLAGS -ffunction-sections -fdata-sections -ffile-prefix-map=$tmp=. ${XCFLAGS:-} -c {} -o {}.o)
fi
t3=$(date +%s)
LTO_LD=""
if [ -n "$LTO" ]; then LTO_LD="$LTO"; fi
GC_FLAG="-Wl,--gc-sections"
if [ "$TGT" = "macos" ]; then GC_FLAG="-Wl,-dead_strip"; fi
(cd "$tmp" && $CC ${LDX:-} $LTO_LD $GC_FLAG $LD_EXTRA $(ls tu*.c.o | sort) -o "$tmp/bendcad" $GPU_LDFLAGS $SYS_LIBS)
if [ -z "${DEBUG:-}" ] && [ "$TGT" = "linux" ] && command -v strip >/dev/null 2>&1; then
  strip --strip-debug $tmp/bendcad
fi
mkdir -p "$(dirname "$out")"
mv $tmp/bendcad "$out"
if [ "$TGT" = "linux" ] && [ "$GPU_ENABLED" = "1" ] && [ "${GPU_PREBUILD:-1}" != "0" ]; then
  LD_LIBRARY_PATH="/usr/lib/wsl/lib:${CUDA_DIR}/lib64:${LD_LIBRARY_PATH:-}" BENDRTS="" "$out" +RTS --gpu-build -RTS || true
fi
if [ "${UPDATE_DEFAULT:-0}" = "1" ] && [ "$out" != "$HOME/bc/bendcad" ]; then
  ln -sfn "$out" "$HOME/bc/bendcad"
  if [ -f "${out}.gpu" ]; then
    ln -sfn "${out}.gpu" "$HOME/bc/bendcad.gpu"
  fi
fi
echo "gen $((t1-t0))s split $((t2-t1))s cc $((t3-t2))s link $(($(date +%s)-t3))s target=$TGT gpu=$GPU_ENABLED"
sha256sum "$out"
