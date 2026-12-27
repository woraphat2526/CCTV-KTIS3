# CCTV & Network Monitoring Database (`monitor.db`)

ฐานข้อมูล SQLite 3 สำหรับเก็บสถานะปัจจุบัน ประวัติการตรวจสอบ เหตุการณ์ `down`/`up` ภาพ/ไฟล์แนบ และเอกสาร JSON ของระบบมอนิเตอร์กล้องวงจรปิดและอุปกรณ์เครือข่าย (ครอบคลุมวง IP เช่น `192.168.x.x` และ `172.23.x.x`)

## โครงสร้างตาราง (`schema.sql`)

* **`state`** — สถานะล่าสุดราย IP (`ip`, `name`, `online`, `ms`, `via`, `checked_at`, `since`, `fails`, `alerted`)
* **`checks`** — ประวัติการเช็ก ping/TCP (`ts`, `ip`, `online`, `ms`) พร้อมดัชนี `ix_checks (ip, ts)`
* **`events`** — บันทึกการเปลี่ยนสถานะ เช่น `down` / `up` (`ts`, `ip`, `name`, `event`)
* **`live`** — ข้อมูล snapshot สถานะล่าสุดแบบ `BLOB` (`ip`, `at`, `data`)
* **`assets`** — ไฟล์ไบนารี เช่น ภาพจากกล้อง (`id`, `ctype`, `data`)
* **`docs`** — เอกสาร JSON แยกตามคอลเลกชัน (`coll`, `id`, `data`) เช่น `cam` (`CAM-*`, `NVR-*`, `WL-*`, `PC-*`, `MAP-*`), `NET` (`camNET-1`), `LOG` (`camLOG-1`)

## วิธีใช้งานเบื้องต้น

```bash
# สร้างหรืออัปเดตโครงสร้างตาราง (คงข้อมูลเดิมไว้)
sqlite3 monitor.db < schema.sql

# สำรองไฟล์ฐานข้อมูลก่อนแก้ไข
sqlite3 monitor.db ".backup monitor_backup.db"

# ดูรายการ IP ที่ออฟไลน์อยู่ปัจจุบัน
sqlite3 -header -column monitor.db \
  "SELECT ip, name, via, fails, since, checked_at FROM state WHERE online = 0 ORDER BY since DESC;"

# ดูเหตุการณ์ down ล่าสุด
sqlite3 -header -column monitor.db \
  "SELECT ts, ip, name, event FROM events WHERE event = 'down' ORDER BY ts DESC LIMIT 50;"
