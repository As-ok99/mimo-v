# MiMoCode UI/UX Lab (mimo-v)

Single-file demo — หน้า "AI Code & Termux Dashboard" (`index.html`) รวมสคริปต์ติดตั้ง MiMoCode v0.1.18 บน Termux (aarch64) ไว้ในไฟล์เดียว (`setup.sh`) โดยไม่ต้อง build อะไรเพิ่ม

**🔗 Live Demo:** https://as-ok99.github.io/mimo-v/

![MiMoCode UI/UX Lab — Screenshot](Screenshot_mimo001.jpg)

---

## 1) ติดตั้งแบบ one-liner (Termux / aarch64)

รันคำสั่งใดคำสั่งหนึ่งด้านล่างใน Termux:

### แบบ A — bash -c + curl
```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/<owner>/mimo-v/main/setup.sh)"
```

### แบบ B — curl | bash
```bash
curl -fsSL https://raw.githubusercontent.com/<owner>/mimo-v/main/setup.sh | bash
```

> **ข้อควรทราบ**
> - ต้องเป็นสถาปัตยกรรม **aarch64** (Termux บน ARM64)
> - ต้องมี `pkg` (ตัวจัดการแพ็กเกจของ Termux) อยู่แล้ว
> - สคริปต์จะติดตั้ง `glibc-repo`, `glibc`, `openssl-glibc`, `proot`, `curl`, `tar` อัตโนมัติ
> - หลังติดตั้งเสร็จให้พิมพ์ `mimo --version` หรือ `mimo` เพื่อเปิดโปรแกรม

<owner> แทนที่ด้วยชื่อผู้ใช้หรือองค์กรของคุณบน GitHub (เช่น `As-ok99`) เมื่อพร้อมจะแชร์จริง

---

## 2) สร้าง repo ชื่อ mimo-v บน GitHub ด้วย `gh`

หลังจากที่คุณมีไฟล์ `index.html`, `setup.sh`, `README.md`, และ `test-setup.sh` ในเครื่องแล้ว:

```bash
# สร้าง git repository ในเครื่อง (ถ้ายังไม่มี)
git init
git add .
git commit -m "feat: initial commit — MiMoCode UI/UX Lab single-file demo"

# สร้าง repo บน GitHub และเชื่อม remote แล้ว push
gh repo create mimo-v --public --source=. --remote=origin --push
```

คำสั่ง `gh repo create` ต้องการสิทธิ์ `repo` (token ปัจจุบันมีอยู่แล้ว ตามผล `gh auth status` ด้านล่าง) หลังจากนั้นไฟล์ทั้งหมดจะอยู่ที่:

```
https://github.com/<owner>/mimo-v
```

และ one-liner ติดตั้งจะชี้ไปที่ raw URL ของ `setup.sh` ใน repo นี้

> หมายเหตุ: ไม่มีคำสั่ง `mimo gh` โดยตรงใน MiMoCode CLI (v0.1.18) — ให้ใช้ `gh` CLI คู่กับ `mimo github` สำหรับจัดการ GitHub agent ตามต้องการ

---

## 3) ทดสอบ setup.sh แบบไม่กระทบระบบ (sandbox)

ไม่อยากให้สคริปต์แก้ระบบจริง (ไม่ต้อง `pkg update`, ไม่ลงแพ็กเกจจริง, ไม่เขียนลง `$HOME/.mimocode`):

```bash
# ให้รันจากโฟลเดอร์ mimo-v
bash test-setup.sh
```

`test-setup.sh` จะ:
- คัดลอก `setup.sh` ไปยังโฟลเดอร์ชั่วคราว (`mktemp -d`)
- ตั้ง `MIMO_SKIP_PKG=1` → ข้ามการติดตั้งแพ็กเกจ (ไม่กระทบระบบ)
- ตั้ง `MIMO_SKIP_LOADER_CHECK=1` → ข้ามการตรวจ glibc loader
- ตั้ง `MIMO_INSTALL_DIR`, `MIMO_COMPAT_DIR`, `MIMO_LAUNCHER` ให้ชี้ไปยังโฟลเดอร์ชั่วคราวทั้งหมด
- สร้างไบนารีจำลอง (`bin/mimo`) + tarball จำลองให้สคริปต์เจอและแตกไฟล์ได้
- ลบโฟลเดอร์ชั่วคราวเมื่อเสร็จ

ผลลัพธ์ที่คาดหวัง: สคริปต์เขียน launcher ลงใน sandbox แล้วพิมพ์ `✅ ติดตั้งเสร็จสิ้น` โดยไม่เปลี่ยนแปลงระบบจริง

---

## 4) โครงสร้างไฟล์ใน repo

```
mimo-v/
├── index.html        # Single-file dashboard (Tailwind CDN, ฟอนต์ Prompt, JetBrains Mono)
├── setup.sh          # สคริปต์ติดตั้ง MiMoCode v0.1.18 บน Termux (aarch64)
├── test-setup.sh     # รันทดสอบ setup.sh ใน sandbox (ไม่กระทบระบบ)
├── README.md         # เอกสารนี้
└── .mimocode/        # คอนฟิกเดิมของโปรเจกต์ (ไม่ต้อง commit node_modules ฯลฯ)
```

---

### ผลตรวจเครื่องมือ (ล่าสุด)

```
$ gh auth status
github.com
  ✓ Logged in to github.com account As-ok99
  - Active account: true
  - Git operations protocol: https
  - Token scopes: 'gist', 'read:org', 'repo', 'workflow'

$ git config --list
user.name=As-ok99
user.email=asok99.ok@my.com
credential.https://github.com.helper=...gh auth git-credential
credential.https://gist.github.com.helper=...gh auth git-credential

$ git status (ใน mimo-v)
fatal: not a git repository   ← ยังไม่ได้ init git ในเครื่องนี้
```

> เครื่องมือครบแล้ว: `git`, `gh`, `curl`, `proot`, `tar`, `pkg` พร้อมใช้งาน (ยกเว้น `openssl` ที่ยังไม่ติดตั้งในระบบ)
