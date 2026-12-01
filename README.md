# MiMoCode UI/UX Lab (mimo-v)

Single-file demo — หน้า "AI Code & Termux Dashboard" (`index.html`) รวมสคริปต์ติดตั้ง MiMoCode v0.1.18 บน Termux (aarch64) ไว้ในไฟล์เดียว (`setup.sh`) โดยไม่ต้อง build อะไรเพิ่ม

**🔗 Live Demo:** https://as-ok99.github.io/mimo-v/

<div align="center">
  <svg width="48" height="48" viewBox="0 0 48 48" fill="currentColor" style="margin: 16px auto;">
    <path d="M24 2c1.1 0 2 .9 2 2v20c0 1.1-.9 2-2 2s-2-.9-2-2V4c0-1.1.9-2 2-2zm0 6.5c-1.38 0-2.5 1.12-2.5 2.5s1.12 2.5 2.5 2.5 2.5-1.12 2.5-2.5S25.38 6.5 24 6.5zM24 14.5c-1.38 0-2.5 1.12-2.5 2.5s1.12 2.5 2.5 2.5 2.5-1.12 2.5-2.5S25.38 14.5 24 14.5zM24 22.5c-1.38 0-2.5 1.12-2.5 2.5s1.12 2.5 2.5 2.5 2.5-1.12 2.5-2.5S25.38 22.5 24 22.5zM24 30.5c-1.38 0-2.5 1.12-2.5 2.5s1.12 2.5 2.5 2.5 2.5-1.12 2.5-2.5S25.38 30.5 24 30.5z"/>
  </svg>
</div>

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

## โครงสร้างสถาปัตยกรรมการทำงาน

```text
ผู้ใช้
  │
  ├─ index.html       ← หน้า Gallery/Dashboard (Tailwind CDN, ธีม Dark/Matrix Green)
  │                       • Theme toggle (CSS variable swap)
  │                       • Stat Cards (CPU/Memory/Model สำรอง)
  │                       • Interactive Terminal (typing effect + คำสั่งจำลอง)
  │                       • Task List (add/toggle/delete)
  │                       • Gallery links ไปที่ setup.html / agent.html / skills.html
  │
  ├─ setup.html       ← หน้าติดตั้ง (one-liner commands + การจำลองการทำงาน)
  │                       • ปุ่ม copy one-liner
  │                       • Typing Effect การรันคำสั่ง
  │                       • ยืนยันผลการติดตั้ง (sandbox mode)
  │
  ├─ agent.html       ← หน้า Agent System
  │                       • What are Agents? (Task Runner, Monitor, Reporter, LLM Orchestrator)
  │                       • Quick Commands (mimo agent list/run/add/remove)
  │                       • Config ตัวอย่าง
  │                       • Getting Started
  │
  └─ skills.html      ← หน้า Skill Catalog
                        • 20+ skill categories (Arxiv, Data Analytics, Deep Research, PDF, PPTX,...)
                        • แต่ละ skill มี description สั้นๆ พร้อมไอ콘
                        • เข้าถึงได้จาก Gallery หน้าแรก
```

### ไฟล์ประกอบ

```
mimo-v/
├── index.html        ← หน้าหลัก (Single-file, Zero setup)
├── setup.html        ← หน้าติดตั้ง (Simulated)
├── agent.html        ← หน้า Agent System
├── skills.html       ← หน้า Skill Catalog
├── setup.sh          ← สคริปต์ติดตั้ง (มี MIMO_SKIP_PKG / MIMO_SKIP_LOADER_CHECK)
├── test-setup.sh     ← ทดสอบ sandbox (ไม่กระทบระบบ)
├── README.md         ← เอกสารนี้
└── Screenshot_mimo001.jpg ← ประกอบภาพหน้าจอ
```

---

## flow การทำงาน (แบบสรุป)

```text
ผู้ใช้
  │
  ├─ setup.sh (เมนู / SETUP_STEP)
  │   │
  │   ├─ MIMO_SKIP_PKG=1      → ข้าม pkg install จริง
  │   │
  │   ├─ MIMO_SKIP_LOADER_CHECK=1 → ข้าม glibc loader check
  │   │
  │   ├─ MIMO_INSTALL_DIR → โฟลเดอร์ temp (mktemp -d)
  │   │
  │   ├─ สร้าง bin/mimo (mock binary) + tarball จำลอง
  │   │
  │   └─ พิมพ์ ✅ ติดตั้งเสร็จสิ้น (โดยไม่เปลี่ยนแปลงระบบจริง)
  │
  └─ 
      └─ index.html → หน้า Dashboard (เปิดในเบราว์เซอร์)
              │
              ├─ Theme toggle (Dark ↔ Matrix Green)
              ├─ Terminal (Check System / Run Build / Clear)
              ├─ Task List (add/toggle/delete)
              └─ Gallery links (setup.html / agent.html / skills.html)
```

---

**ผลการใช้งาน**: สคริปต์รันใน sandbox จะเขียน launcher ลงในโฟลเดอร์ชั่วคราวและพิมพ์ `✅ ติดตั้งเสร็จสิ้น` โดยไม่กระทบไฟล์ระบบจริง `$HOME/.mimocode` หรือการ `pkg update` จริงครับ