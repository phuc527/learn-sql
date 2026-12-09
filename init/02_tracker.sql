-- Roadmap + nơi lưu bài làm lab
SET NAMES utf8mb4;
CREATE DATABASE tracker;
USE tracker;

CREATE TABLE roadmap (
  day_no INT PRIMARY KEY,
  week_no INT NOT NULL,
  topic VARCHAR(150) NOT NULL,
  lab TEXT NOT NULL,
  status ENUM('todo','done','skipped') NOT NULL DEFAULT 'todo',
  done_at DATETIME NULL
);

CREATE TABLE submissions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  day_no INT NOT NULL,
  query_text TEXT NOT NULL,
  note VARCHAR(500),
  submitted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (day_no) REFERENCES roadmap(day_no)
);

-- Ngày bắt đầu: 2026-12-09, ngày 59 = 2027-02-05 (trước Tết 06/02/2027)
CREATE VIEW v_plan AS
SELECT day_no, '2026-12-09' + INTERVAL day_no - 1 DAY AS study_date, week_no, topic, lab, status, done_at
FROM roadmap;

CREATE VIEW v_today AS
SELECT * FROM v_plan WHERE study_date = CURDATE();

CREATE VIEW v_progress AS
SELECT week_no,
       COUNT(*) AS total,
       SUM(status = 'done') AS done,
       ROUND(100 * SUM(status = 'done') / COUNT(*)) AS pct,
       SUM(status = 'todo' AND study_date < CURDATE()) AS overdue
FROM v_plan GROUP BY week_no WITH ROLLUP;

DELIMITER //
CREATE PROCEDURE submit(IN p_day INT, IN p_query TEXT, IN p_note VARCHAR(500))
BEGIN
  INSERT INTO submissions (day_no, query_text, note) VALUES (p_day, p_query, p_note);
  UPDATE roadmap SET status = 'done', done_at = NOW() WHERE day_no = p_day;
END //
DELIMITER ;

INSERT INTO roadmap (day_no, week_no, topic, lab) VALUES
-- Tuần 1: Nền tảng truy vấn
(1,1,'Setup Docker + client, SHOW/DESCRIBE','Kết nối DB shop. Liệt kê các bảng, DESCRIBE từng bảng, đếm số dòng mỗi bảng (gợi ý: information_schema.tables).'),
(2,1,'SELECT, alias, DISTINCT','Lấy full_name, email của khách (đặt alias tiếng Việt). Liệt kê các thành phố khác nhau, các status đơn khác nhau.'),
(3,1,'WHERE: AND/OR, IN, BETWEEN, LIKE','SP giá 100k-500k thuộc category 1 hoặc 3. Khách dùng gmail ở Hà Nội. SP có tên chứa "mẫu 1".'),
(4,1,'NULL, IS NULL, COALESCE, IFNULL','Khách không có phone (hiển thị "N/A"). Đơn chưa giao (shipped_date NULL) và không bị cancelled. Vì sao "phone = NULL" ra 0 dòng?'),
(5,1,'ORDER BY, LIMIT/OFFSET','Top 10 SP đắt nhất. Trang 3 (10 dòng/trang) danh sách khách theo tên A-Z, cùng tên thì theo id.'),
(6,1,'Hàm chuỗi & số','Tách domain email, đếm khách theo domain. Viết tên khách in hoa. Giá SP format "1.250.000 đ" (FORMAT/CONCAT).'),
(7,1,'Hàm ngày giờ','Đơn tháng 11/2026. Số ngày từ đặt đến giao (DATEDIFF). Đơn đặt vào cuối tuần. Đơn đặt sau 22h.'),
-- Tuần 2: Tổng hợp & JOIN
(8,2,'Ôn tập tuần 1','Tự viết 10 câu hỏi về bảng orders/customers và trả lời bằng SQL. Lưu cả 10 vào submissions.'),
(9,2,'COUNT/SUM/AVG/MIN/MAX','Tổng doanh thu (quantity*unit_price). Giá TB, min, max SP. COUNT(*) vs COUNT(phone) khác gì?'),
(10,2,'GROUP BY','Doanh thu theo tháng (2025-2026). Số đơn theo status. Số SP và giá TB theo category_id.'),
(11,2,'HAVING, WHERE vs HAVING','Khách có > 120 đơn. Tháng có doanh thu > TB. Giải thích thứ tự thực thi logic của SELECT.'),
(12,2,'INNER JOIN','Đơn kèm tên khách và tên nhân viên. Doanh thu theo tên category. Top 10 khách chi nhiều nhất.'),
(13,2,'LEFT/RIGHT JOIN, anti-join','Khách chưa từng mua (kỳ vọng 50). SP chưa bán được (kỳ vọng 10). Viết 2 cách: LEFT JOIN ... IS NULL và NOT EXISTS.'),
(14,2,'Self join, JOIN nhiều bảng','Nhân viên kèm tên quản lý. Nhân viên lương cao hơn quản lý? Chuỗi orders→order_items→products→categories.'),
-- Tuần 3: Subquery, CTE, CASE
(15,3,'Ôn tập: mini báo cáo','Báo cáo: mỗi tháng năm 2026, top 3 category theo doanh thu (chưa dùng window, dùng GROUP BY + JOIN).'),
(16,3,'Subquery scalar & IN','SP giá > giá TB toàn bộ. Khách ở thành phố có nhiều khách nhất.'),
(17,3,'Correlated subquery, EXISTS','SP đắt nhất mỗi category. Khách có ít nhất 1 đơn returned. So sánh IN vs EXISTS.'),
(18,3,'Derived table','Số đơn TB mỗi khách. Phân phối: bao nhiêu khách có 0-50, 51-100, >100 đơn.'),
(19,3,'CTE (WITH)','Viết lại bài ngày 17-18 bằng CTE. Dùng nhiều CTE nối tiếp để tính doanh thu khách → hạng.'),
(20,3,'Recursive CTE','Cây tổ chức nhân viên kèm level và đường dẫn "CEO > ... > X". Sinh lịch từng ngày tháng 12/2026 và đếm đơn mỗi ngày (kể cả ngày 0 đơn).'),
(21,3,'CASE WHEN, UNION/UNION ALL','Phân hạng khách VIP/Gold/Normal theo tổng chi. Pivot doanh thu theo status thành cột. UNION danh sách liên hệ khách + nhân viên.'),
-- Tuần 4: Window functions
(22,4,'Ôn tập: cohort cơ bản','Nhóm khách theo tháng mua đầu tiên, đếm còn mua lại sau 1, 2, 3 tháng.'),
(23,4,'ROW_NUMBER, RANK, DENSE_RANK','Top 3 SP bán chạy mỗi category. Khác biệt 3 hàm khi có đồng hạng. Lấy đơn mới nhất của mỗi khách.'),
(24,4,'Aggregate window, PARTITION BY','Mỗi đơn: giá trị đơn, TB của khách đó, % so với tổng chi của khách. Không dùng GROUP BY.'),
(25,4,'Running total, frame ROWS BETWEEN','Doanh thu lũy kế theo ngày năm 2026. Moving average 7 ngày. ROWS vs RANGE khác gì?'),
(26,4,'LAG / LEAD','Tăng trưởng doanh thu MoM (%). Số ngày giữa 2 lần mua liên tiếp của mỗi khách; TB toàn bộ.'),
(27,4,'NTILE, FIRST_VALUE, LAST_VALUE','Phân 4 nhóm khách theo chi tiêu. Mini RFM: Recency/Frequency/Monetary, mỗi chiều NTILE(5).'),
(28,4,'Gaps & islands','Tìm chuỗi ngày liên tiếp dài nhất mà 1 khách có mua hàng. Tìm các ngày không có đơn nào.'),
-- Tuần 5: Thiết kế & DDL
(29,5,'Ôn tập: 5 câu phỏng vấn window','Lương cao thứ 2; top N mỗi nhóm; xóa trùng giữ 1 dòng; running total; tỉ lệ khách quay lại.'),
(30,5,'DDL: CREATE/ALTER/DROP, kiểu dữ liệu','Trong DB lab: tạo bảng blog (users, posts, comments). Chọn kiểu đúng: DECIMAL vs FLOAT, DATETIME vs TIMESTAMP, VARCHAR size.'),
(31,5,'Constraints: PK, FK, UNIQUE, CHECK, DEFAULT','Thêm constraint vào schema blog. Cố tình insert vi phạm từng loại, ghi lại lỗi. Thử ON DELETE CASCADE vs RESTRICT.'),
(32,5,'INSERT/UPDATE/DELETE, UPSERT','Seed blog. INSERT ... SELECT. UPDATE có JOIN. INSERT ... ON DUPLICATE KEY UPDATE để cộng dồn stock.'),
(33,5,'Normalization 1NF→3NF','Chuẩn hóa bảng shop.raw_sales thành các bảng 3NF trong DB lab, viết SQL chuyển dữ liệu sang.'),
(34,5,'Thiết kế ERD','Thiết kế DB đặt vé xem phim (rạp, phòng, ghế, suất chiếu, vé, khách). Vẽ ERD (dbdiagram.io) và ghi chú quyết định.'),
(35,5,'Hiện thực thiết kế','Tạo schema đặt vé, seed dữ liệu, chặn 2 người đặt cùng ghế cùng suất bằng UNIQUE.'),
-- Tuần 6: Index & tối ưu
(36,6,'Ôn tập: denormalization trade-off','Khi nào nên lưu orders.total_amount? Thêm cột đó, cập nhật từ order_items, viết lý do vào note.'),
(37,6,'Index B-Tree cơ bản','Đo thời gian WHERE order_date BETWEEN ... trên orders trước/sau CREATE INDEX. SHOW INDEX FROM orders.'),
(38,6,'EXPLAIN / EXPLAIN ANALYZE','Đọc plan 5 query của tuần 2-4: type (ALL/ref/range), rows, Extra (Using filesort/temporary).'),
(39,6,'Composite & covering index','Index (status, order_date) vs (order_date, status) cho cùng query. Leftmost prefix. Covering index "Using index".'),
(40,6,'Query không sargable','Sửa: YEAR(order_date)=2026, LIKE "%gmail", so sánh số với chuỗi, OR giữa 2 cột. So sánh EXPLAIN trước/sau.'),
(41,6,'Tối ưu JOIN, phân trang keyset','So sánh LIMIT 10 OFFSET 90000 vs keyset (WHERE id > ?). Tối ưu query top khách ngày 12.'),
(42,6,'Slow query log, performance_schema','Bật slow_query_log (long_query_time=0.1), chạy vài query nặng, tìm top query chậm qua sys.statements_with_runtimes_in_95th_percentile.'),
-- Tuần 7: Transaction & lập trình trong DB
(43,7,'Ôn tập: tối ưu 5 query chậm','Chọn 5 query chậm nhất bạn đã viết, tối ưu mỗi cái, ghi thời gian trước/sau vào note.'),
(44,7,'Transaction, ACID','Chuyển 1 triệu từ Phúc sang Lan trong transaction. Thử chuyển quá số dư (CHECK fail) → ROLLBACK.'),
(45,7,'Isolation levels','Mở 2 session: tái hiện dirty read (READ UNCOMMITTED), non-repeatable read, phantom. Default REPEATABLE READ xử lý thế nào?'),
(46,7,'Locks, FOR UPDATE, deadlock','Tạo deadlock bằng 2 session, đọc SHOW ENGINE INNODB STATUS. Cách tránh: thứ tự lock cố định.'),
(47,7,'Views','Tạo view doanh thu theo tháng/category. View có update được không? WITH CHECK OPTION.'),
(48,7,'Stored procedure, biến, IF/LOOP','Proc get_customer_report(customer_id) trả về tổng đơn, tổng chi, hạng.'),
(49,7,'Function & Trigger','Function tính hạng khách. Trigger ghi audit log khi update products.price (giá cũ, giá mới, thời điểm).'),
-- Tuần 8: Vận hành & nâng cao
(50,8,'Ôn tập: proc place_order','Proc place_order: tạo đơn + items + trừ stock trong 1 transaction, hết hàng thì SIGNAL lỗi và rollback.'),
(51,8,'User & phân quyền','Tạo user report_ro chỉ SELECT trên shop, user app chỉ DML. Test quyền bị từ chối. REVOKE.'),
(52,8,'Backup & restore','mysqldump DB shop ra file, DROP 1 bảng, restore. Thử backup chỉ schema (--no-data).'),
(53,8,'JSON trong MySQL','Thêm cột attrs JSON cho products (màu, size). Truy vấn JSON_EXTRACT/->>, index qua generated column.'),
(54,8,'Full-text search, generated columns','FULLTEXT index trên products.description, tìm "quà Tết" với MATCH AGAINST. So với LIKE.'),
(55,8,'Partitioning & archiving','Tạo bản sao orders partition theo năm, EXPLAIN xem partition pruning. Archive đơn 2025 sang bảng khác.'),
(56,8,'Capstone 1: thiết kế','App quản lý chi tiêu Tết (ví, danh mục, giao dịch, lì xì nhận/cho, ngân sách). ERD + DDL trong DB lab.'),
-- Tuần 9: Capstone & tổng kết
(57,9,'Capstone 2: báo cáo','Seed dữ liệu, viết 8 báo cáo (chi theo danh mục, vượt ngân sách, lũy kế, top người lì xì...) + index phù hợp.'),
(58,9,'Capstone 3: logic & tối ưu','Proc thêm giao dịch có kiểm tra ngân sách (transaction), trigger cập nhật số dư ví, EXPLAIN mọi báo cáo.'),
(59,9,'Tổng kết + mock interview','Tự trả lời 20 câu phỏng vấn SQL. Xem lại submissions, chọn 5 bài muốn làm lại. Chúc mừng năm mới!');
