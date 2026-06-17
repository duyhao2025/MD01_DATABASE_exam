

CREATE TABLE Students (
	MaHV VARCHAR(10) PRIMARY KEY,
	HoTen VARCHAR(100) NOT NULL,
	Email VARCHAR(100) UNIQUE,
	SDT VARCHAR(15),
	NgaySinh DATE
);

CREATE TABLE Courses(
	MaKH VARCHAR(10) PRIMARY KEY,
	TenKH VARCHAR(100) NOT NULL,
	TheLoai VARCHAR(50),
	HocPhi NUMERIC(12,2) CHECK (HocPhi >= 0),
	SoLuongHV INT DEFAULT 0
);

CREATE TABLE Enrollments(
	MaDK VARCHAR(10) PRIMARY KEY,
	MaHV VARCHAR(10) NOT NULL,
	MaKH VARCHAR(10) NOT NULL,
	NgayDangKy DATE DEFAULT CURRENT_DATE,
	TrangThai VARCHAR(50),
	FOREIGN KEY (MaHV) REFERENCES Students(MaHV),
	FOREIGN KEY (MaKH) REFERENCES Courses(MaKH)
);

CREATE TABLE Payments (
	MaTT VARCHAR(10) PRIMARY KEY,
	MaDK VARCHAR(10) NOT NULL,
	PhuongThuc VARCHAR(50),
	NgayTT DATE,
	SoTien NUMERIC(12,2) CHECK (SoTien >= 0),
	FOREIGN KEY (MaDK) REFERENCES Enrollments(MaDK)
);

INSERT INTO Students(MaHV, HoTen, Email, SDT, NgaySinh) VALUES
('S001','Nguyen Van An','an.n@example.com','0981234567','1999-10-11'),
('S002','Tran Thi Binh','binh.t@example.com','0902345678','1992-01-02'),
('S003','Le Minh Chau','chau.l@example.com','0913456789','2001-11-02'),
('S004','Pham Quoc Dat','dat.p@example.com','0984567890','1998-02-11'),
('S005','Vo Thanh Em','em.v@example.com','0935678901','1998-03-02');

INSERT INTO Courses(MaKH, TenKH, TheLoai, HocPhi) VALUES
('C001','Python Basic','Lập trình','1200000'),
('C002','Digital Mkt','Marketing','850000'),
('C003','Data Analysis','Phân tích dữ liệu','1500000'),
('C004','UI/UX Design','Thiết kế','1000000'),
('C005','Advanced Java','Lập trình','1800000');


INSERT INTO Enrollments(MaDK, MaHV, MaKH, NgayDangKy, TrangThai) VALUES
('EN001','S001','C001','2025-06-01','Đang học'),
('EN002','S002','C002','2025-06-02','Hoàn thành'),
('EN003','S003','C003','2025-06-03','Hoàn thành'),
('EN004','S004','C004','2025-06-04','Đã Huỷ'),
('EN005','S005','C005','2025-06-05','Đang học');

INSERT INTO Payments (MaTT, MaDK, PhuongThuc, NgayTT, SoTien) VALUES
('PA001','EN001','Credit Card','2025-06-01','1200000'),
('PA002','EN002','E-Wallet','2025-06-02','1200000'),
('PA003','EN003','Bank Transfer','2025-06-03','1200000'),
('PA004','EN004','Credit Card','2025-06-04','850000');

--======================================
-- IV. THAO TÁC NGHIỆP VỤ
--======================================
-- 1. Cập nhật học phí
UPDATE Courses 
SET HocPhi = HocPhi * 0.8
WHERE TheLoai = 'Lập trình';

-- 2. Hủy đăng ký học ( Giải quyết lỗi ràng buộc FK bằng cách xóa ở bảng Payments trước)
DELETE FROM Payments
WHERE MaDK IN (SELECT MaDK FROM Enrollments WHERE MaHV = 'S001');

DELETE FROM Enrollments 
WHERE MaHV = 'S001';

-- 3. Báo cáo danh sách đã thanh toán 
SELECT e.MaDK , s.HoTen, c.TenKH , p.NgayTT, p.SoTien
FROM Payments p
JOIN Enrollments e ON p.MaDK = e.MaDK
JOIN Students s ON e.MaHV = s.MaHV
JOIN Courses c ON e.MaKH = c.MaKH
ORDER BY p.NgayTT DESC;

-- 4. Tìm kiếm học viên quên thông tin
SELECT MaHV, HoTen, SDT 
FROM Students
WHERE SDT LIKE '098%' AND EXTRACT(YEAR FROM NgaySinh) = 1998;

-- 5. Hiển thị danh sách lên Web (Phân trang)
SELECT MaKH, TenKH, HocPhi
FROM Courses 
ORDER BY MaKH
OFFSET 2 LIMIT 2;

--======================================
-- V. BÁO CÁO VÀ PHÂN TÍCH NGHIỆP VỤ
--======================================

--1. Xuất biên lai tổng hợp
SELECT s.MaHV , s.HoTen, c.TenKH, COALESCE(p.SoTien, 0) AS SoTien
FROM Enrollments e
JOIN Students s ON e.MaHV = s.MaHV
JOIN Courses c ON e.MaKH = c.MaKH
LEFT JOIN Payments p ON e.MaDK = p.MaDK;

--2. Tính KPI & Khóa học "Best-seller"
SELECT c.MaKH, c.TenKH , COUNT(e.MaDK) AS LuotDangKy, COALESCE(SUM(p.SoTien), 0) AS TongDoanhThu
FROM Courses c
JOIN Enrollments e ON c.MaKH = e.MaKH
LEFT JOIN Payments p ON e.MaDK = p.MaDK
GROUP BY c.MaKH, c.TenKH
HAVING COUNT(e.MaDK) >= 2;

--3. Thanh tra học phí (Nợ cước)
SELECT e.MaDK, s.MaHV, s.HoTen, e.NgayDangKy
FROM Enrollments e
JOIN Students s ON e.MaHV = s.MaHV
LEFT JOIN Payments p ON e.MaDK = p.MaDK
WHERE p.MaTT IS NULL;

--4. Phân tích khách hàng thân thiết (VIP)
SELECT s.MaHV , s.HoTen, s.Email, SUM(p.SoTien) AS TongTienDaTra
FROM Students s
JOIN Enrollments e ON s.MaHV = e.MaHV
JOIN Payments p ON e.MaDK = p.MaDK
GROUP BY s.MaHV, s.HoTen, s.Email
HAVING SUM(p.SoTien) >= 1000000;

--======================================
-- VI. VIEW, TRIGGER, FUNCTION/PROCEDURE
--======================================

--1. View: Khóa học mới ghi danh
CREATE OR REPLACE VIEW vw_RecentEnrollments AS
SELECT s.HoTen, c.TenKH, e.NgayDangKy, e.TrangThai
FROM Enrollments e
JOIN Students s ON e.MaHV = s.MaHV
JOIN Courses c ON e.MaKH = c.MaKH
WHERE e.NgayDangKy >= '2025-06-01'
ORDER BY e.NgayDangKy DESC;

--2. View: Doanh thu khóa học cao
CREATE OR REPLACE VIEW vw_HighRevenueCourses AS 
SELECT c.TenKH , c.TheLoai, SUM(p.SoTien) AS TongDoanhThu
FROM Courses c
JOIN Enrollments e ON c.MaKH =e.MaKH
JOIN Payments p ON e.MaDK = p.MaDK
GROUP BY c.MaKH, c.TenKH, c.TheLoai
HAVING SUM(p.SoTien) > 1000000; 


--3. Trigger: Kiểm tra logic ngày thanh toán
CREATE OR REPLACE FUNCTION fn_check_payment_date()
RETURNS TRIGGER AS $$
DECLARE 
	v_ngaydangky DATE;
BEGIN
	SELECT NgayDangKy INTO v_ngaydangky FROM Enrollments WHERE MaDK = NEW.MaDK;
	IF NEW.NgayTT < v_ngaydangky THEN
		RAISE EXCEPTION 'Ngày thanh toán không được nhỏ hơn ngày đăng ký.';
	END IF;
	RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_check_payment_date
BEFORE INSERT OR UPDATE ON Payments
FOR EACH ROW EXECUTE FUNCTION fn_check_payment_date()

--4. Trigger: Cập nhật sĩ số lớp học
CREATE OR REPLACE FUNCTION fn_update_student_count()
RETURNS TRIGGER AS $$
BEGIN
	UPDATE Courses SET SoLuongHV = SoLuongHV + 1 WHERE MaKH =NEW.MaKH;
	RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_update_student_count
AFTER INSERT ON Enrollments
FOR EACH ROW EXECUTE FUNCTION fn_update_student_count()


--5. Procedure: Thêm khóa học mới
CREATE OR REPLACE PROCEDURE sp_add_course(
	p_MaKH VARCHAR(10),
	p_TenKH VARCHAR(100),
	p_TheLoai VARCHAR(50),
	p_HocPhi NUMERIC(12,2)
)
LANGUAGE plpgsql AS $$
BEGIN
	INSERT INTO Courses (MaKH, TenKH, TheLoai, HocPhi, SoLuongHV)
	VALUES  (p_MaKH, p_TenKH, p_TheLoai, p_HocPhi, 0);
END;
$$;

--6. Procedure: Chuyển đổi khóa học
CREATE OR REPLACE PROCEDURE sp_switch_course(
	p_MaDK VARCHAR(10),
	p_MaKH_Moi VARCHAR(10)
)
LANGUAGE plpgsql AS $$
DECLARE
	v_maKH_cu VARCHAR(10);
BEGIN 
	--Lấy mã khóa học cũ 
	SELECT MaKH INTO v_MaKH_Cu FROM Enrollments WHERE MaDK = p_MaDK;
	
	--Update bảng Enrollments
	UPDATE Enrollments SET MaKH = p_MaKH_Moi WHERE MaDK = p_MaDK;

	--Điều chỉnh sĩ số
	UPDATE Courses SET SoLuongHV = SoLuongHV - 1 WHERE MaKH = v_MaKH_Cu;
	UPDATE Courses SET SoLuongHV = SoLuongHV + 1 WHERE MaKH = v_MaKH_Moi;
END;
$$;





