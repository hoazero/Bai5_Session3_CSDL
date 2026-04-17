/*
	Thiết kế luồng xử lý "Bẫy dữ liệu" (Edge Cases)
	Trường hợp 1: Khách hàng nhập số lượng âm (Quantity < 0)
Vấn đề: Nếu hệ thống chấp nhận số âm, tổng tiền sẽ bị trừ đi, khách hàng có thể "hack" hệ thống để được trả thêm tiền.
Giải pháp: * Tầng Ứng dụng: Kiểm tra dữ liệu đầu vào (Validation) trước khi gửi về Database.
Tầng Database: Sử dụng ràng buộc CHECK (Quantity > 0) khi khởi tạo bảng hoặc kiểm tra trong lệnh UPDATE/INSERT. 
Nếu người dùng cố tình cập nhật số lượng về 0, hệ thống nên coi đó là lệnh Remove Item.

	Trường hợp 2: Thêm mặt hàng đã có sẵn trong giỏ
Vấn đề: Nếu dùng INSERT thuần túy, giỏ hàng sẽ có nhiều dòng cho cùng một sản phẩm, gây khó khăn khi hiển thị và tính toán.
Giải pháp: Sử dụng cơ chế Upsert (Update if exist, Insert if not).
Trong MySQL, ta dùng lệnh: INSERT ... ON DUPLICATE KEY UPDATE.
Logic: Nếu cặp (UserID, ProductID) đã tồn tại, ta chỉ cộng dồn Quantity. 
(Lưu ý: Cần tạo UNIQUE INDEX trên cặp cột này để lệnh hoạt động).
*/

CREATE TABLE CART_ITEMS (
	CartItemID INT PRIMARY KEY AUTO_INCREMENT,
	UserID INT,
	ProductID INT,
	Quantity INT,
	AddedDate DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Thêm sản phẩm (ID: 101) vào giỏ của User (ID: 5) với số lượng 1
INSERT INTO CART_ITEMS (UserID, ProductID, Quantity)
VALUES (5, 101, 1)
ON DUPLICATE KEY UPDATE 
    Quantity = Quantity + 1;
    
-- Xem tất cả mặt hàng trong giỏ của User 5
SELECT ProductID, Quantity, AddedDate 
FROM CART_ITEMS 
WHERE UserID = 5 
ORDER BY AddedDate DESC;

-- User 5 đổi số lượng sản phẩm 101 thành 5 lốc
UPDATE CART_ITEMS 
SET Quantity = 5 
WHERE UserID = 5 
  AND ProductID = 101 
  AND 5 > 0; -- Chốt chặn số lượng phải dương
  
-- User 5 xóa sản phẩm 101 khỏi giỏ hàng
DELETE FROM CART_ITEMS 
WHERE UserID = 5 
  AND ProductID = 101;