# SQL Roadmap: 09/12/2026 → Tết (06/02/2027)

59 ngày, mỗi ngày 1 chủ đề + 1 lab. Roadmap và bài làm được lưu trong MySQL.

## Chạy

```bash
docker compose up -d        # lần đầu mất ~30-60s để sinh dữ liệu
docker exec -it sql-learn mysql -uroot -proot
```

Client GUI (DBeaver / MySQL Workbench): `localhost:3307`, user `root` / pass `root`.

| DB        | Dùng để                                                        |
| --------- | -------------------------------------------------------------- |
| `shop`    | Dữ liệu mẫu: 1k khách, 200 SP, 100k đơn, ~200k dòng chi tiết đơn |
| `lab`     | Sân chơi cho các lab DDL/thiết kế                              |
| `tracker` | Roadmap, tiến độ, bài đã nộp                                   |

## Mỗi ngày

```sql
SELECT * FROM tracker.v_today;          -- bài hôm nay
-- ... làm lab trên DB shop / lab ...
CALL tracker.submit(1, 'SELECT ...', 'ghi chú: điều học được');  -- nộp bài + đánh dấu done
SELECT * FROM tracker.v_progress;       -- tiến độ theo tuần, số bài trễ hạn
SELECT * FROM tracker.v_plan;           -- toàn bộ lộ trình
```

## Lộ trình

| Tuần | Ngày  | Chủ đề                                         |
| ---- | ----- | ---------------------------------------------- |
| 1    | 1-7   | SELECT, WHERE, NULL, ORDER, hàm chuỗi/ngày     |
| 2    | 8-14  | Aggregate, GROUP BY, HAVING, mọi loại JOIN     |
| 3    | 15-21 | Subquery, EXISTS, CTE, recursive CTE, CASE     |
| 4    | 22-28 | Window functions, gaps & islands               |
| 5    | 29-35 | DDL, constraints, DML, chuẩn hóa, ERD          |
| 6    | 36-42 | Index, EXPLAIN, sargable, keyset, slow log     |
| 7    | 43-49 | Transaction, isolation, lock, view, proc, trigger |
| 8    | 50-56 | Phân quyền, backup, JSON, full-text, partition |
| 9    | 57-59 | Capstone: app quản lý chi tiêu Tết + mock interview |

Mỗi ngày ~1-1.5h: 20' đọc lý thuyết (docs MySQL 8.4), phần còn lại làm lab.
Ngày ôn tập (8, 15, 22, 29, 36, 43, 50) là lúc bù bài nếu trễ.

Muốn reset sạch: `docker compose down -v && docker compose up -d`.
