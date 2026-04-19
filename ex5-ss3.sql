CREATE TABLE CART_ITEMS (
    CartItemID INT PRIMARY KEY AUTO_INCREMENT,
    UserID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    AddedDate DATETIME DEFAULT CURRENT_TIMESTAMP,

    -- Mỗi sản phẩm chỉ tồn tại 1 lần trong 1 giỏ
    CONSTRAINT uq_user_product UNIQUE (UserID, ProductID),

    -- Không cho quantity âm hoặc = 0
    CONSTRAINT chk_quantity CHECK (Quantity > 0)
);


/* Tối ưu truy vấn mở giỏ hàng */
CREATE INDEX idx_cart_user ON CART_ITEMS(UserID);


-- User 101 đã có sẵn 1 sản phẩm trong giỏ
INSERT INTO CART_ITEMS (UserID, ProductID, Quantity)
VALUES (101, 1, 2);



/* =========================================================
1) Nếu user nhập Quantity âm:
   → CHECK constraint sẽ chặn ngay tại DB.

2) Nếu user add sản phẩm đã tồn tại:
   → Không insert dòng mới
   → Tăng số lượng (UPSERT)
========================================================= */



--    1) ADD TO CART
--    Thêm sản phẩm vào giỏ hoặc tăng số lượng nếu đã tồn tại

-- User 101 thêm Product 5 với số lượng 1
INSERT INTO CART_ITEMS (UserID, ProductID, Quantity)
VALUES (101, 5, 1)

ON DUPLICATE KEY UPDATE
    Quantity = Quantity + VALUES(Quantity),
    AddedDate = CURRENT_TIMESTAMP;

--    2) VIEW CART
--    Xem toàn bộ sản phẩm trong giỏ của user
SELECT *
FROM CART_ITEMS
WHERE UserID = 101;

--    3) UPDATE QUANTITY
--    Đổi số lượng sản phẩm trong giỏ
-- Đổi Product 5 từ 1 → 5
UPDATE CART_ITEMS
SET Quantity = 5
WHERE UserID = 101
AND ProductID = 5;

--    4) REMOVE ITEM
--    Xóa sản phẩm khỏi giỏ
DELETE FROM CART_ITEMS
WHERE UserID = 101
AND ProductID = 5;


-- B1: User thêm sản phẩm 3 vào giỏ
INSERT INTO CART_ITEMS (UserID, ProductID, Quantity)
VALUES (101, 3, 1)
ON DUPLICATE KEY UPDATE Quantity = Quantity + 1;

-- B2: User mở giỏ xem sản phẩm
SELECT * FROM CART_ITEMS WHERE UserID = 101;

-- B3: User đổi ý tăng số lượng sản phẩm 3 lên 4
UPDATE CART_ITEMS
SET Quantity = 4
WHERE UserID = 101 AND ProductID = 3;

-- B4: User xóa sản phẩm 3 khỏi giỏ
DELETE FROM CART_ITEMS
WHERE UserID = 101 AND ProductID = 3;
