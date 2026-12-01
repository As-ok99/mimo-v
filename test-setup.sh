#!/usr/bin/env bash
# test-setup.sh — ทดสอบ setup.sh ของ MiMoCode v0.1.18 ใน sandbox
# ไม่ติดตั้งบนระบบจริง (skips pkg, glibc loader check, download & extract)
# ใช้เมื่อไม่อยากให้สคริปต์แก้ environment หรือระบบ Termux
set -euo pipefail

TMP=$(mktemp -d -t mimo-test.XXXXXX)
trap 'rm -rf "$TMP"' EXIT

INSTALL="$TMP/install"
PREFIX="$TMP/prefix"
mkdir -p "$INSTALL/bin" "$PREFIX/share/mimocode/lib/compat" "$PREFIX/bin"

# ไบนารีจำลอง (ไม่ต้อง compile จริง)
cat > "$INSTALL/bin/mimo" <<'EOF'
#!/bin/sh
echo "mimo test binary (sandbox)"
EOF
chmod +x "$INSTALL/bin/mimo"

# tarball จำลองวางใน $INSTALL_dir เพื่อให้ setup.sh ไม่ต้องดาวน์โหลดจริง
tar -czf "$INSTALL/mimocode-linux-arm64.tar.gz" -C "$INSTALL" bin/mimo

# คัดลอก setup.sh ไปยัง sandbox
cp /data/data/com.termux/files/home/mimo-v/setup.sh "$TMP/setup.sh"

export PREFIX="$PREFIX"
export MIMO_INSTALL_DIR="$INSTALL"
export MIMO_SKIP_PKG=1
export MIMO_SKIP_LOADER_CHECK=1
export MIMO_COMPAT_DIR="$PREFIX/share/mimocode/lib/compat"
export MIMO_LAUNCHER="$PREFIX/bin/mimo"

bash "$TMP/setup.sh"

echo ""
echo "=== sandbox result ==="
ls -la "$INSTALL"
echo "--- launcher written to ---"
cat "$PREFIX/bin/mimo"
echo "--- end ---"
