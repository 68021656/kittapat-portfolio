-- D1 schema + seed data for the portfolio
-- Run:  npx wrangler d1 execute portfolio-db --remote --file=./schema.sql
--       (use --local instead of --remote for `wrangler pages dev`)

CREATE TABLE IF NOT EXISTS profile (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  name_th TEXT, name_en TEXT, bio_th TEXT, bio_en TEXT,
  gpax TEXT, email TEXT, phone TEXT, photo TEXT,
  degree_th TEXT, degree_en TEXT, faculty_th TEXT, faculty_en TEXT, level TEXT,
  major_th TEXT, major_en TEXT, uni_th TEXT, uni_en TEXT, years TEXT,
  hs_th TEXT, hs_en TEXT
);

-- skills: cat 'Professional Competencies' and 'Practical Learning' are shown as their own panels
CREATE TABLE IF NOT EXISTS skills (
  id TEXT PRIMARY KEY, cat TEXT NOT NULL, items TEXT,
  sort INTEGER DEFAULT 0, sample INTEGER DEFAULT 0,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS experiences (
  id TEXT PRIMARY KEY, role TEXT NOT NULL, org TEXT, period TEXT,
  type TEXT CHECK (type IN ('work','lead','ops','speak','intern','part','act')) DEFAULT 'work',
  descr TEXT, sort INTEGER DEFAULT 0, sample INTEGER DEFAULT 0,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS projects (
  id TEXT PRIMARY KEY, title TEXT NOT NULL,
  category TEXT CHECK (category IN ('Full-Stack','Frontend','Backend','RF & Hardware')) DEFAULT 'Full-Stack',
  descr TEXT, tech TEXT,
  image TEXT,              -- /api/files/img/<uuid>.jpg (R2)
  link TEXT, sample INTEGER DEFAULT 0,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS certificates (
  id TEXT PRIMARY KEY, title TEXT NOT NULL, issuer TEXT, issued TEXT,
  pdf TEXT,                -- /api/files/pdf/<uuid>.pdf (R2)
  pdf_name TEXT,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP
);

-- ---------- seed (generated from the page's default data) ----------

INSERT OR IGNORE INTO profile (id, name_th, name_en, bio_th, bio_en, gpax, email, phone, photo, degree_th, degree_en, faculty_th, faculty_en, level, major_th, major_en, uni_th, uni_en, years, hs_th, hs_en) VALUES
(1, 'นายกฤตพรรธ จิตตรีงาม', 'Mr. Kittapat Chittringarm', 'นักศึกษาชั้นปีที่ 2 สาขาเทคโนโลยีสารสนเทศและการสื่อสาร (ICT) มหาวิทยาลัยศรีปทุม และประธานชมรมวิทยุสมัครเล่น มีประสบการณ์ด้านการพัฒนาระบบสารสนเทศ การบริหารองค์กรนักศึกษา และการสนับสนุนการสื่อสารในภารกิจฉุกเฉินร่วมกับหน่วยงานภาครัฐ', 'Second-year ICT student at Sripatum University and President of the SPU Amateur Radio & Digital Communications Club, with hands-on experience in IT development, student leadership and emergency communications support alongside government agencies.', '3.86', 'kittapat.chi@spumail.net', '', 'profile.jpg', 'ปริญญาตรี', 'Bachelor''s degree', 'คณะเทคโนโลยีสารสนเทศ', 'Faculty of Information Technology', '2', 'เทคโนโลยีสารสนเทศและการสื่อสาร (ICT)', 'Information and Communication Technology (ICT)', 'มหาวิทยาลัยศรีปทุม', 'Sripatum University', '', 'โรงเรียนดอนเมืองทหารอากาศบำรุง', 'Don Mueang Air Force Bumrung School');

INSERT OR IGNORE INTO skills (id, cat, items, sample, sort) VALUES
('sk1', 'Programming Languages', 'Python, SQL', 0, 1),
('sk2', 'Frontend', 'HTML5, CSS3, Tailwind CSS, JavaScript', 1, 2),
('sk3', 'Backend & Database', 'Python, SQLite, การออกแบบและจัดการฐานข้อมูล', 0, 3),
('sk4', 'Tools', 'Git & GitHub, VS Code, Cloudflare Pages / D1 / R2', 1, 4),
('sk5', 'Professional Competencies', 'Leadership — การบริหารชมรมและทีมงาน, Coordination — การประสานงานหน่วยงานและองค์กร, Radio Communication — การปฏิบัติงานข่ายวิทยุ VHF, Emergency Operations — การสื่อสารสนับสนุนภารกิจฉุกเฉิน, IT Development — การพัฒนาระบบสารสนเทศ, Database — การออกแบบและจัดการฐานข้อมูล, Public Speaking — การบรรยายและถ่ายทอดความรู้, Project Management — การวางแผนและดำเนินโครงการ', 0, 5),
('sk6', 'Practical Learning', 'การบริหารจัดการกิจกรรมและการทำงานเป็นทีม, การประสานงานระหว่างหน่วยงานและองค์กรภายนอก, การปฏิบัติงานวิทยุสมัครเล่น, การสื่อสารผ่านข่ายวิทยุ VHF, ระบบสื่อสารดิจิทัลและ Push-to-Talk over Cellular (PoC), ระบบสื่อสาร APRS, สายอากาศวิทยุสมัครเล่น, การพัฒนาระบบสารสนเทศและฐานข้อมูล, ระบบสื่อสารผ่านเครือข่าย, ระบบสนับสนุนการสื่อสารฉุกเฉิน', 0, 6);

INSERT OR IGNORE INTO experiences (id, role, org, period, type, descr, sample, sort) VALUES
('ex0a', 'พนักงานวิทยุอาสา', 'กองสื่อสารและโทรคมนาคม สำนักงานปลัดกระทรวงดิจิทัลเพื่อเศรษฐกิจและสังคม', 'ธ.ค. 2025 – ก.พ. 2026 (3 เดือน)', 'work', '', 0, 1),
('ex0b', 'RADO COMU', 'หน่วยบริการเทคโนโลยีสารสนเทศและการสื่อสารในสถานการณ์ฉุกเฉิน มหาวิทยาลัยธรรมศาสตร์', 'มี.ค. 2025 – พ.ค. 2025 (3 เดือน)', 'work', '', 0, 2),
('ex1', 'ประธานชมรมวิทยุสมัครเล่น มหาวิทยาลัยศรีปทุม (President — SPU Amateur Radio & Digital Communications Club)', 'สังกัดองค์การบริหารนักศึกษา มหาวิทยาลัยศรีปทุม', 'ปัจจุบัน', 'lead', 'บริหารงานชมรม วางแผนกิจกรรม กำหนดทิศทางการดำเนินงาน ประสานงานกับอาจารย์ที่ปรึกษา หน่วยงานภายใน และองค์กรวิทยุสมัครเล่นภายนอก', 0, 3),
('ex2', 'พนักงานวิทยุข่าย (Radio Network Operator)', 'ข่ายวิทยุสื่อสาร', '', 'lead', 'ปฏิบัติงานด้านการติดต่อสื่อสารผ่านข่ายวิทยุ สนับสนุนการประสานงานและการส่งต่อข้อมูลข่าวสารตามภารกิจที่ได้รับมอบหมาย', 0, 4),
('ex3', 'ผู้สนับสนุนงานด้านการสื่อสารและกิจการนักศึกษา', 'กลุ่มงานกิจการนักศึกษา มหาวิทยาลัยศรีปทุม', '', 'lead', 'นำความรู้ด้านวิทยุสื่อสารและเทคโนโลยีดิจิทัลมาสนับสนุนการประสานงานกิจกรรมและการสื่อสารเพื่อความปลอดภัย', 0, 5),
('ex4', 'การฝึกซ้อมแผนเผชิญเหตุ Tabletop Exercise (TTX)', 'สำนักงาน กสทช. เขต 11 · กรมป้องกันและบรรเทาสาธารณภัย จังหวัดปทุมธานี', '', 'ops', 'มีส่วนร่วมในการฝึกซ้อมด้านการประสานงานและการสื่อสารในสถานการณ์ฉุกเฉินร่วมกับหน่วยงานภาครัฐ', 0, 6),
('ex5', 'ภารกิจสนับสนุนการสื่อสารในกิจกรรมระดมกำลัง', 'พื้นที่กรุงเทพมหานคร', '2568', 'ops', 'ร่วมสนับสนุนภารกิจด้านการสื่อสารและการประสานงาน', 0, 7),
('ex6', 'ภารกิจเหตุอาคารสำนักงานการตรวจเงินแผ่นดินถล่ม', 'สนับสนุนการสื่อสารภาคสนาม', '', 'ops', 'มีส่วนร่วมในภารกิจสนับสนุนการสื่อสาร เพื่อสนับสนุนการประสานงานภาคสนาม', 0, 8),
('ex7', 'การปฏิบัติงานสถานีควบคุมข่ายวิทยุสมัครเล่น', 'VRA · สถานีควบคุมข่าย HS1AB', '', 'ops', 'สนับสนุนการปฏิบัติงานข่ายวิทยุของ VRA มีประสบการณ์เกี่ยวข้องกับสถานีควบคุมข่าย HS1AB และสนับสนุนภารกิจการสื่อสารบริเวณสนามหลวง', 0, 9),
('ex8', 'วิทยากรถ่ายทอดความรู้ด้านเทคโนโลยีและกิจการวิทยุสมัครเล่น', 'โรงเรียนดอนเมืองทหารอากาศบำรุง · โรงเรียนเทพศิรินทร์ นนทบุรี · มหาวิทยาลัยธรรมศาสตร์ ศูนย์รังสิต · โรงเรียนฤทธิยะวรรณาลัย · โรงเรียนรัตนโกสินทร์สมโภช', '', 'speak', 'ร่วมบรรยายและถ่ายทอดความรู้ด้านเทคโนโลยีและวิทยุสมัครเล่นในสถานศึกษา 5 แห่ง', 0, 10);

INSERT OR IGNORE INTO projects (id, title, category, descr, tech, image, link, sample) VALUES
('pr1', 'ระบบรับและจัดเก็บข้อมูล APRS', 'Backend', 'พัฒนาระบบรับข้อมูล APRS และจัดเก็บลงฐานข้อมูลเพื่อนำไปใช้งานต่อ', 'Python, SQLite, APRS', '', '', 0),
('pr2', 'สายอากาศ Yagi 5 Elements ย่าน 145 MHz', 'RF & Hardware', 'ออกแบบและทดลองสายอากาศ Yagi 5 อิลิเมนต์สำหรับย่านความถี่ 145 MHz', 'VHF, Antenna Design', '', '', 0),
('pr3', 'ระบบสนับสนุนการสื่อสารฉุกเฉินภายในมหาวิทยาลัย', 'Full-Stack', 'พัฒนาระบบช่วยสนับสนุนการประสานงานและการสื่อสารในสถานการณ์ฉุกเฉินภายในมหาวิทยาลัย', 'Information System, Database', '', '', 0),
('pr4', 'ระบบฐานข้อมูลและสารสนเทศชมรมวิทยุสมัครเล่น', 'Full-Stack', 'พัฒนาระบบฐานข้อมูลและระบบสารสนเทศสำหรับงานของชมรมวิทยุสมัครเล่น', 'Database, Information System', '', '', 0),
('pr5', 'ระบบฝึกเรียนรู้รหัสมอร์ส (Morse Code Training)', 'Frontend', 'ระบบช่วยฝึกการรับ–ส่งรหัสมอร์สสำหรับผู้เริ่มต้น', 'Morse Code', '', '', 0),
('pr6', 'ศึกษาและทดลองระบบสื่อสาร VHF และ PoC', 'RF & Hardware', 'ศึกษาและทดลองการสื่อสารผ่านข่ายวิทยุ VHF และ Push-to-Talk over Cellular', 'VHF, PoC', '', '', 0),
('pr7', 'เว็บไซต์พอร์ตโฟลิโอส่วนตัว', 'Full-Stack', 'Single-page portfolio สองภาษา พร้อมระบบจัดการผลงานและใบรับรอง รันบน Cloudflare Pages, D1 และ R2', 'HTML5, Tailwind CSS, Vanilla JS, Cloudflare D1, R2', '', '', 0);

INSERT OR IGNORE INTO certificates (id, title, issuer, issued, pdf, pdf_name) VALUES
('ce1', 'ฝึกอบรมพนักงานเจ้าหน้าที่ส่งเสริมความประพฤตินักเรียนและนักศึกษา กระทรวงศึกษาธิการ', 'สำนักงานปลัดกระทรวงศึกษาธิการ', 'มี.ค. 2025 – ปัจจุบัน', '', ''),
('ce2', 'ประกาศนียบัตรพนักงานวิทยุสมัครเล่นขั้นต้น', 'คณะกรรมการกิจการกระจายเสียง กิจการโทรทัศน์ และกิจการโทรคมนาคมแห่งชาติ (กสทช.)', 'พ.ย. 2024 – ปัจจุบัน', '', '');
