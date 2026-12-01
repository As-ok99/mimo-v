#!/data/data/com.termux/files/usr/bin/bash
# install-mimo-single.sh — ติดตั้ง MiMoCode บน Termux (aarch64) จบในสคริปต์เดียว
# ใช้ proot + glibc loader + compat symlink (แนวทางจาก web-z README)
set -euo pipefail

MIMO_VERSION="${MIMO_VERSION:-0.1.18}"
MIMO_TARBALL="mimocode-linux-arm64.tar.gz"
MIMO_URL="https://github.com/XiaomiMiMo/MiMo-Code/releases/download/v${MIMO_VERSION}/${MIMO_TARBALL}"
INSTALL_DIR="${MIMO_INSTALL_DIR:-$HOME/.mimocode}"
COMPAT_DIR="${MIMO_COMPAT_DIR:-$PREFIX/share/mimocode/lib/compat}"
LAUNCHER="${MIMO_LAUNCHER:-$PREFIX/bin/mimo}"

echo "=== [1/5] ตรวจสถาปัตยกรรม ==="
ARCH=$(uname -m)
if [ "$ARCH" != "aarch64" ]; then
  echo "ERROR: สคริปต์นี้ออกแบบสำหรับ aarch64 เท่านั้น (พบ: $ARCH)" >&2
  exit 1
fi

if [ "${MIMO_SKIP_PKG:-0}" != "1" ]; then
echo "=== [2/5] ติดตั้งแพ็กเกจที่จำเป็น (idempotent) ==="
pkg update -y

# ติดตั้ง glibc-repo ก่อน แล้ว update เพื่อให้ glibc เข้ามาใน repo
if ! pkg list-installed 2>/dev/null | grep -qx "glibc-repo"; then
  pkg install -y glibc-repo
  pkg update -y
fi

for pkg in glibc openssl-glibc proot curl tar; do
  if ! pkg list-installed 2>/dev/null | grep -qx "$pkg"; then
    pkg install -y "$pkg"
  fi
done
fi

# ตรวจว่า glibc loader มีจริง
LOADER="$PREFIX/glibc/lib/ld-linux-aarch64.so.1"
if [ "${MIMO_SKIP_LOADER_CHECK:-0}" != "1" ] && [ ! -f "$LOADER" ]; then
  echo "ERROR: ไม่พบ glibc loader ที่ $LOADER — glibc-repo ติดตั้งไม่สมบูรณ์" >&2
  exit 1
fi

echo "=== [3/5] ดาวน์โหลดและแตก MiMoCode v${MIMO_VERSION} ==="
mkdir -p "$INSTALL_DIR"
cd "$INSTALL_DIR"

if [ ! -f "$MIMO_TARBALL" ]; then
  echo "กำลังดาวน์โหลด $MIMO_URL ..."
  curl -fL -o "$MIMO_TARBALL" "$MIMO_URL"
fi

tar -xzf "$MIMO_TARBALL"
rm -f "$MIMO_TARBALL"

# หาไบนารีจริง
REAL_BIN=$(find "$INSTALL_DIR" -maxdepth 2 -type f -name "mimo*" -executable 2>/dev/null | head -n1)
if [ -z "$REAL_BIN" ]; then
  echo "ERROR: ไม่พบไบนารี mimo ในไฟล์ที่แตก" >&2
  ls -la "$INSTALL_DIR"
  exit 1
fi
chmod +x "$REAL_BIN"
echo "ไบนารี: $REAL_BIN"

echo "=== [4/5] สร้าง compat symlink สำหรับ libc.so / libm.so ==="
mkdir -p "$COMPAT_DIR"
for lib in libc libm; do
  if [ -f "$PREFIX/glibc/lib/${lib}.so.6" ]; then
    ln -sfn "$PREFIX/glibc/lib/${lib}.so.6" "$COMPAT_DIR/${lib}.so"
  fi
done

echo "=== [5/5] เขียน launcher ==="
cat > "$LAUNCHER" <<'LAUNCHER_EOF'
#!/data/data/com.termux/files/usr/bin/bash
set -uo pipefail
PREFIX=/data/data/com.termux/files/usr
LOADER="$PREFIX/glibc/lib/ld-linux-aarch64.so.1"
GLIBC_LIB="$PREFIX/glibc/lib"
COMPAT="$PREFIX/share/mimocode/lib/compat"
REAL="$HOME/.mimocode/bin/mimo"

# หาไบนารีจริงถ้าชื่อไม่ตรง
if [ ! -x "$REAL" ]; then
  REAL=$(find "$HOME/.mimocode" -maxdepth 2 -type f -name "mimo*" -executable 2>/dev/null | head -n1)
fi
if [ -z "$REAL" ] || [ ! -x "$REAL" ]; then
  echo "mimo: ไม่พบไบนารี" >&2
  exit 1
fi

mkdir -p "$COMPAT"
for n in libc libm; do
  [ -f "$GLIBC_LIB/$n.so.6" ] && ln -sfn "$GLIBC_LIB/$n.so.6" "$COMPAT/$n.so"
done

unset LD_PRELOAD GLIBC_LD_PRELOAD LD_LIBRARY_PATH LD_AUDIT
export SSL_CERT_FILE="$PREFIX/etc/tls/cert.pem"
export TMPDIR="${TMPDIR:-$PREFIX/tmp}"

exec proot -0 "$LOADER" --library-path "$COMPAT:$GLIBC_LIB" "$REAL" "$@"
LAUNCHER_EOF
chmod +x "$LAUNCHER"

echo ""
echo "✅ ติดตั้งเสร็จสิ้น"
echo "ทดสอบ: mimo --version"
echo "เปิดโปรแกรม: mimo"
