# Kittapat ICT Portfolio — Cloudflare Pages + D1 + R2

```
kittapat-portfolio/
├── index.html                   ← หน้าเว็บ (HTML5 + Tailwind CDN + Vanilla JS)
├── data.json                    ← ข้อมูลที่แสดงบนเว็บ (แก้ผ่านหน้าเว็บได้)
├── profile.jpg / uploads/       ← รูปและ PDF
├── functions/api/[[path]].js    ← Pages Functions: REST API ทั้งหมดใต้ /api/*
├── schema.sql                   ← ตาราง D1 + ข้อมูลเริ่มต้น
└── wrangler.toml                ← การผูก D1 (DB) และ R2 (BUCKET)
```

## ทำงาน 2 โหมดอัตโนมัติ
- **ออฟไลน์** — เปิด `index.html` ตรง ๆ: ข้อมูลเก็บใน localStorage, รูป/PDF เก็บใน IndexedDB ของเบราว์เซอร์นั้น
- **Cloudflare** — เมื่อ `/api/health` ตอบกลับ หน้าเว็บจะใช้ D1 + R2 แทน การแก้ไขทุกอย่างต้องใช้ `ADMIN_TOKEN` (ปุ่ม 🔒 ผู้ดูแล) ผู้เข้าชมทั่วไปดูได้อย่างเดียว

## Deploy
```bash
npx wrangler login
npx wrangler d1 create portfolio-db              # คัดลอก database_id ไปใส่ wrangler.toml
npx wrangler d1 execute portfolio-db --remote --file=./schema.sql
npx wrangler r2 bucket create portfolio-files
npx wrangler pages project create kittapat-portfolio
npx wrangler pages secret put ADMIN_TOKEN        # ตั้งรหัสยาว ๆ ที่เดายาก
npx wrangler pages deploy
```

## รันในเครื่อง
```bash
echo "ADMIN_TOKEN=dev-token" > .dev.vars
npx wrangler d1 execute portfolio-db --local --file=./schema.sql
npx wrangler pages dev
```

## API
| Method | Path | หมายเหตุ |
|---|---|---|
| GET | /api/health, /api/all | สาธารณะ |
| GET | /api/files/{key} | ส่งไฟล์จาก R2 |
| POST | /api/login | ตรวจโทเคน |
| PUT | /api/profile | ต้องใช้โทเคน |
| POST / PUT / DELETE | /api/{skills\|experiences\|projects\|certificates}[/id] | ต้องใช้โทเคน |
| POST | /api/upload (multipart: file, kind=img\|pdf) | ≤ 10 MB, คืน `{url}` |

ไฟล์เก่าใน R2 จะถูกลบอัตโนมัติเมื่อเปลี่ยนรูป/PDF หรือลบรายการ

## ผูกโดเมน kittapat.dev
`.dev` บังคับใช้ HTTPS เสมอ (HSTS preload) — Cloudflare ออกใบรับรอง SSL ให้อัตโนมัติ

1. ตรวจว่าโดเมนว่างและจดทะเบียน: Cloudflare Dashboard → **Domain Registration → Register Domains** → ค้นหา `kittapat.dev`
   (ถ้าจดที่ผู้ให้บริการอื่น ให้ Add site ใน Cloudflare แล้วเปลี่ยน nameserver ตามที่แจ้ง)
2. Deploy ก่อน: `npx wrangler pages deploy`
3. Workers & Pages → **kittapat-portfolio → Custom domains → Set up a custom domain** → ใส่ `kittapat.dev` → Activate
   (Cloudflare สร้าง DNS record ให้เองเมื่อโดเมนอยู่ในบัญชีเดียวกัน)
4. ทำซ้ำข้อ 3 กับ `www.kittapat.dev` แล้วตั้ง Redirect Rule: `www.kittapat.dev/*` → `https://kittapat.dev/${1}` (301)
5. รอ SSL สถานะ Active (ปกติไม่กี่นาที) แล้วเปิด https://kittapat.dev

หน้าเว็บตั้ง canonical / Open Graph เป็น https://kittapat.dev/ ไว้แล้ว

## แก้ไขข้อมูลผ่านหน้าเว็บ (GitHub Pages)
บน `68021656.github.io/kittapat-portfolio` ผู้เข้าชมเห็นแบบอ่านอย่างเดียว เจ้าของเข้าสู่โหมดแก้ไขได้ดังนี้

1. สร้าง token: GitHub → Settings → Developer settings → **Fine-grained tokens** → Generate new token
   - Repository access: **Only select repositories** → `kittapat-portfolio`
   - Permissions → Repository → **Contents: Read and write**
2. เปิดเว็บ → กดปุ่ม **🔒 ผู้ดูแล** มุมขวาบน → วาง token
3. แก้ไข / เพิ่ม / ลบ / อัปโหลดรูปและ PDF ได้ในหน้าเว็บ — ทุกครั้งจะ commit ลง `data.json` และ `uploads/` อัตโนมัติ
   ผู้เข้าชมเห็นการเปลี่ยนแปลงหลัง GitHub Pages deploy เสร็จ (~1 นาที)

token ถูกเก็บไว้เฉพาะในเบราว์เซอร์ที่ล็อกอิน กดปุ่ม 🔓 อีกครั้งเพื่อออกจากระบบ

### เข้าโหมดแก้ไขด้วยรหัสผ่าน
ครั้งแรก: กด 🔒 ผู้ดูแล → ใส่ GitHub token + ตั้งรหัสผ่าน → หน้าเว็บจะเข้ารหัส token (AES-GCM, PBKDF2 600,000 รอบ) แล้วบันทึกเป็น `auth.json`
ครั้งต่อไป (เครื่องไหนก็ได้): ใส่แค่รหัสผ่าน — ตัวรหัสผ่านไม่ถูกเก็บไว้ที่ใดเลย
`auth.json` เป็นไฟล์สาธารณะ จึงควรใช้รหัสผ่านยาวและเดายาก ถ้าสงสัยว่ารั่ว ให้ยกเลิก token ใน GitHub แล้วตั้งใหม่
