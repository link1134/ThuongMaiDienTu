IF
DB_ID(N'MangaZ') IS NULL
BEGIN
        CREATE
DATABASE MangaZ;
END
GO
USE MangaZ;
GO

IF OBJECT_ID(N'dbo.PasswordResetTokens', N'U') IS NOT NULL
DROP TABLE dbo.PasswordResetTokens;
IF
OBJECT_ID(N'dbo.EmailVerificationTokens', N'U') IS NOT NULL
DROP TABLE dbo.EmailVerificationTokens;
IF
OBJECT_ID(N'dbo.Users', N'U') IS NOT NULL
DROP TABLE dbo.Users;
IF
OBJECT_ID(N'dbo.ProductTypePublishers', N'U') IS NOT NULL
DROP TABLE dbo.ProductTypePublishers;
IF
OBJECT_ID(N'dbo.ProductTypePublisher', N'U') IS NOT NULL
DROP TABLE dbo.ProductTypePublisher;
IF
OBJECT_ID(N'dbo.ProductType', N'U') IS NOT NULL
DROP TABLE dbo.ProductType;
IF
OBJECT_ID(N'dbo.Publishers', N'U') IS NOT NULL
DROP TABLE dbo.Publishers;
IF
OBJECT_ID(N'dbo.ComicFormats', N'U') IS NOT NULL
DROP TABLE dbo.ComicFormats;
IF
OBJECT_ID(N'dbo.GradingStandards', N'U') IS NOT NULL
DROP TABLE dbo.GradingStandards;
IF
OBJECT_ID(N'dbo.Conditions', N'U') IS NOT NULL
DROP TABLE dbo.Conditions;
GO
GO

CREATE TABLE dbo.Users
(
    Id            INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Users PRIMARY KEY,
    Username      NVARCHAR(50) NOT NULL CONSTRAINT UQ_Users_Username UNIQUE,
    Email         NVARCHAR(255) NOT NULL CONSTRAINT UQ_Users_Email UNIQUE,
    Password      NVARCHAR(255) NOT NULL,
    FullName      NVARCHAR(100) NULL,
    EmailVerified BIT       NOT NULL CONSTRAINT DF_Users_EmailVerified DEFAULT 0,
    Enabled       BIT       NOT NULL CONSTRAINT DF_Users_Enabled DEFAULT 1,
    CreatedAt     DATETIME2 NOT NULL CONSTRAINT DF_Users_CreatedAt DEFAULT SYSDATETIME(),
    AvatarUrl     NVARCHAR(500) NULL,
    PhoneNumber   NVARCHAR(20) NULL,
    DateOfBirth   DATE NULL,
    Gender        NVARCHAR(20) NULL,
    UpdatedAt     DATETIME2 NULL,
    Role          NVARCHAR(10) NOT NULL DEFAULT N'User'
);
ALTER TABLE Users
    ADD CONSTRAINT CK_Users_Role
        CHECK (Role IN (N'Admin', N'User'));
GO
CREATE TABLE dbo.EmailVerificationTokens
(
    Id        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_EmailVerificationTokens PRIMARY KEY,
    UserId    INT       NOT NULL,
    Token     NVARCHAR(255) NOT NULL CONSTRAINT UQ_EmailVerificationTokens_Token UNIQUE,
    ExpiresAt DATETIME2 NOT NULL,
    CONSTRAINT FK_EmailVerificationTokens_Users FOREIGN KEY (UserId) REFERENCES dbo.Users (Id) ON DELETE CASCADE
);
GO
CREATE TABLE dbo.PasswordResetTokens
(
    Id        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_PasswordResetTokens PRIMARY KEY,
    UserId    INT       NOT NULL,
    Token     NVARCHAR(255) NOT NULL CONSTRAINT UQ_PasswordResetTokens_Token UNIQUE,
    ExpiresAt DATETIME2 NOT NULL,
    CONSTRAINT FK_PasswordResetTokens_Users FOREIGN KEY (UserId) REFERENCES dbo.Users (Id) ON DELETE CASCADE
);
GO
CREATE INDEX IX_EmailVerificationTokens_UserId ON dbo.EmailVerificationTokens (UserId);
CREATE INDEX IX_PasswordResetTokens_UserId ON dbo.PasswordResetTokens (UserId);
GO

CREATE TABLE DeliveryAddresses
(
    Id            INT IDENTITY(1,1) PRIMARY KEY,
    UserId        INT NOT NULL,
    RecipientName NVARCHAR(100) NOT NULL,
    PhoneNumber   NVARCHAR(20) NOT NULL,
    ProvinceCode  INT NULL,
    CityProvince  NVARCHAR(100) NOT NULL,
    WardCode      INT NULL,
    Ward          NVARCHAR(100) NOT NULL,
    AddressDetail NVARCHAR(500) NOT NULL,
    IsDefault     BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_DeliveryAddresses_Users
        FOREIGN KEY (UserId) REFERENCES Users (Id)
);


-- 1. Loai san pham
CREATE TABLE dbo.ProductType
(
    ProductTypeId   INT IDENTITY(1,1) PRIMARY KEY,
    ProductTypeName NVARCHAR(100) NOT NULL UNIQUE,
    Description     NVARCHAR(500) NULL,
    IsActive        BIT       NOT NULL DEFAULT 1,
    CreatedAt       DATETIME2 NOT NULL CONSTRAINT DF_ProductType_CreatedAt DEFAULT SYSDATETIME(),
    UpdatedAt       DATETIME2 NULL,
);
GO

-- 2. Dinh nghia thuoc tinh
CREATE TABLE dbo.AttributeDefinitions
(
    AttributeId   INT IDENTITY(1,1) PRIMARY KEY,
    AttributeName NVARCHAR(100) NOT NULL,
    DataType      VARCHAR(20) NOT NULL,
    Unit          NVARCHAR(30) NULL,
    Description   NVARCHAR(500) NULL,
    IsActive      BIT         NOT NULL DEFAULT 1,
    CONSTRAINT CK_AttributeDefinitions_DataType
        CHECK (DataType IN ('Text', 'Number', 'Boolean', 'Date'))
);
GO

-- 3. Thuoc tinh ap dung cho tung loai san pham
CREATE TABLE dbo.ProductTypeAttributes
(
    ProductTypeId INT NOT NULL,
    AttributeId   INT NOT NULL,
    IsRequired    BIT NOT NULL DEFAULT 0,
    DisplayOrder  INT NOT NULL DEFAULT 0,
    CONSTRAINT PK_ProductTypeAttributes
        PRIMARY KEY (ProductTypeId, AttributeId),
    CONSTRAINT FK_ProductTypeAttributes_ProductType
        FOREIGN KEY (ProductTypeId)
            REFERENCES dbo.ProductType (ProductTypeId),
    CONSTRAINT FK_ProductTypeAttributes_AttributeDefinitions
        FOREIGN KEY (AttributeId)
            REFERENCES dbo.AttributeDefinitions (AttributeId)
);
GO

-- 4. Bai dang san pham
CREATE TABLE dbo.Listings
(
    ListingId        INT IDENTITY(1,1) PRIMARY KEY,
    ListingCode      VARCHAR(30) NOT NULL UNIQUE,
    SellerId         INT         NOT NULL,
    ProductTypeId    INT         NOT NULL,
    Title            NVARCHAR(200) NOT NULL,
    Description      NVARCHAR(MAX) NULL,
    ShortDescription NVARCHAR(500) NULL,
    Price            DECIMAL(18, 2) NULL,
    OriginalPrice    DECIMAL(18, 2) NULL,
    Quantity         INT         NOT NULL DEFAULT 1,
    ListingType      VARCHAR(20) NOT NULL DEFAULT 'Sale',
    Status           VARCHAR(20) NOT NULL DEFAULT 'Draft',
    CreatedAt        DATETIME2   NOT NULL DEFAULT SYSDATETIME(),
    UpdatedAt        DATETIME2   NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Listings_Users
        FOREIGN KEY (SellerId)
            REFERENCES dbo.Users (Id),
    CONSTRAINT FK_Listings_ProductType
        FOREIGN KEY (ProductTypeId)
            REFERENCES dbo.ProductType (ProductTypeId),
    CONSTRAINT CK_Listings_Price
        CHECK (Price IS NULL OR Price >= 0),
    CONSTRAINT CK_Listings_OriginalPrice
        CHECK (OriginalPrice IS NULL OR OriginalPrice >= 0),
    CONSTRAINT CK_Listings_Quantity
        CHECK (Quantity > 0),
    CONSTRAINT CK_Listings_ListingType
        CHECK (ListingType IN ('Sale', 'Auction', 'Trade')),
    CONSTRAINT CK_Listings_Status
        CHECK (Status IN (
                          'Draft',
                          'Pending',
                          'Active',
                          'Rejected',
                          'Hidden',
                          'Sold',
                          'Cancelled'
            ))
);
GO


-- 5. Gia tri thuoc tinh cua tung bai dang
CREATE TABLE dbo.ListingAttributeValues
(
    ListingId   INT NOT NULL,
    AttributeId INT NOT NULL,
    ValueText   NVARCHAR(MAX) NOT NULL,
    CONSTRAINT PK_ListingAttributeValues
        PRIMARY KEY (ListingId, AttributeId),
    CONSTRAINT FK_ListingAttributeValues_Listings
        FOREIGN KEY (ListingId)
            REFERENCES dbo.Listings (ListingId),
    CONSTRAINT FK_ListingAttributeValues_Attributes
        FOREIGN KEY (AttributeId)
            REFERENCES dbo.AttributeDefinitions (AttributeId)
);
GO

-- 6. Anh san pham
CREATE TABLE dbo.ListingImages
(
    ImageId      INT IDENTITY(1,1) PRIMARY KEY,
    ListingId    INT NOT NULL,
    ImageUrl     NVARCHAR(500) NOT NULL,
    DisplayOrder INT NOT NULL DEFAULT 0,
    IsPrimary    BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_ListingImages_Listings
        FOREIGN KEY (ListingId)
            REFERENCES dbo.Listings (ListingId),
    CONSTRAINT CK_ListingImages_DisplayOrder
        CHECK (DisplayOrder >= 0)
);
GO

-- Index ho tro truy van danh sach bai dang
CREATE INDEX IX_Listings_ProductType_Status
    ON dbo.Listings (ProductTypeId, Status);
CREATE INDEX IX_Listings_Seller_CreatedAt
    ON dbo.Listings (SellerId, CreatedAt DESC);
CREATE INDEX IX_ListingAttributeValues_AttributeId
    ON dbo.ListingAttributeValues (AttributeId);
CREATE INDEX IX_ListingImages_ListingId
    ON dbo.ListingImages (ListingId);
GO
USE MangaZ;
GO

--Carts: Mỗi User có 1 giỏ hàng duy nhất đang active
CREATE TABLE dbo.Carts
(
    CartId    INT IDENTITY(1,1) PRIMARY KEY,
    UserId    INT       NOT NULL UNIQUE, -- Đảm bảo quan hệ 1-1 giữa User và Cart hiện tại
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    UpdatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Carts_Users FOREIGN KEY (UserId) REFERENCES dbo.Users (Id) ON DELETE CASCADE
);
GO

-- Bảng CartItems: Chứa các sản phẩm trong giỏ hàng
CREATE TABLE dbo.CartItems
(
    CartItemId INT IDENTITY(1,1) PRIMARY KEY,
    CartId     INT       NOT NULL,
    ListingId  INT       NOT NULL,
    Quantity   INT       NOT NULL DEFAULT 1,
    AddedAt    DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_CartItems_Carts FOREIGN KEY (CartId) REFERENCES dbo.Carts (CartId) ON DELETE CASCADE,
    CONSTRAINT FK_CartItems_Listings FOREIGN KEY (ListingId) REFERENCES dbo.Listings (ListingId) ON DELETE CASCADE,
    CONSTRAINT UQ_CartItems_Cart_Listing UNIQUE (CartId, ListingId), -- Tránh trùng lặp 1 sản phẩm trong 1 giỏ
    CONSTRAINT CK_CartItems_Quantity CHECK (Quantity > 0)
);
GO
CREATE TABLE dbo.Orders
(
    OrderId         INT IDENTITY(1,1) PRIMARY KEY,
    UserId          INT            NOT NULL,
    RecipientName   NVARCHAR(100) NOT NULL,
    PhoneNumber     NVARCHAR(20) NOT NULL,
    ShippingAddress NVARCHAR(500) NOT NULL,
    ShippingFee     DECIMAL(18, 2) NOT NULL DEFAULT 0,
    TotalAmount     DECIMAL(18, 2) NOT NULL,
    PaymentMethod   NVARCHAR(50) NOT NULL DEFAULT N'COD',
    DeliveryMethod  NVARCHAR(100) NOT NULL DEFAULT N'Vận chuyển nhanh',
    Status          NVARCHAR(30) NOT NULL DEFAULT N'Pending', -- Pending, Processing, Shipping, Completed, Cancelled
    CreatedAt       DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    UpdatedAt       DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Orders_Users FOREIGN KEY (UserId) REFERENCES dbo.Users (Id)
);
GO

-- Bảng OrderDetails: Lưu từng chi tiết sản phẩm trong đơn hàng
CREATE TABLE dbo.OrderDetails
(
    OrderDetailId INT IDENTITY(1,1) PRIMARY KEY,
    OrderId       INT            NOT NULL,
    ListingId     INT            NOT NULL,
    Quantity      INT            NOT NULL DEFAULT 1,
    Price         DECIMAL(18, 2) NOT NULL, -- Giá tại thời điểm mua
    CONSTRAINT FK_OrderDetails_Orders FOREIGN KEY (OrderId) REFERENCES dbo.Orders (OrderId) ON DELETE CASCADE,
    CONSTRAINT FK_OrderDetails_Listings FOREIGN KEY (ListingId) REFERENCES dbo.Listings (ListingId)
);
GO

BEGIN TRY
BEGIN
TRANSACTION;

    DECLARE
@SellerId INT;
    DECLARE
@ProductTypeId INT;
    DECLARE
@ListingId INT;

    -- 1. Tìm người bán có sẵn
SELECT TOP 1 @SellerId = Id
FROM dbo.Users
ORDER BY Id;

-- Nếu chưa có người dùng, tạo tài khoản mẫu
IF
@SellerId IS NULL
BEGIN
INSERT INTO dbo.Users
    (Username, Email, Password, FullName, EmailVerified, Enabled)
VALUES (N'test_manga_seller',
        N'test_manga_seller@example.com',
        N'test-password-not-for-login',
        N'Người bán thử nghiệm',
        1,
        1);

SET
@SellerId = SCOPE_IDENTITY();
END;

    -- 2. Tìm danh mục có sẵn
SELECT TOP 1 @ProductTypeId = ProductTypeId
FROM dbo.ProductType
ORDER BY ProductTypeId;

-- Nếu chưa có danh mục, tạo danh mục mẫu
IF
@ProductTypeId IS NULL
BEGIN
INSERT INTO dbo.ProductType
    (ProductTypeName, Description, IsActive)
VALUES (N'Manga', N'Danh mục manga dùng để kiểm thử', 1);

SET
@ProductTypeId = SCOPE_IDENTITY();
END;

    -- 3. Tìm bài đăng mẫu nếu đã tạo trước đó
SELECT @ListingId = ListingId
FROM dbo.Listings
WHERE ListingCode = 'TEST-MANGA-001';

-- Nếu chưa có thì tạo bài đăng
IF
@ListingId IS NULL
BEGIN
INSERT INTO dbo.Listings
(ListingCode,
 SellerId,
 ProductTypeId,
 Title,
 Description,
 Price,
 OriginalPrice,
 Quantity,
 ListingType,
 Status)
VALUES ('TEST-MANGA-001',
        @SellerId,
        @ProductTypeId,
        N'Chuyển Sinh Thành Slime - Tập 1',
        N'Manga còn đẹp, gáy sách nguyên vẹn, trang giấy sạch và không bị rách. Phù hợp cho người sưu tầm hoặc đọc giải trí.',
        65000,
        85000,
        5,
        'Sale',
        'Active');

SET
@ListingId = SCOPE_IDENTITY();
END;

    -- 4. Thêm ảnh mẫu nếu bài đăng chưa có ảnh
    IF
NOT EXISTS (
        SELECT 1
        FROM dbo.ListingImages
        WHERE ListingId = @ListingId
    )
BEGIN
INSERT INTO dbo.ListingImages
    (ListingId, ImageUrl, DisplayOrder, IsPrimary)
VALUES (@ListingId, N'/ThuongMaiDienTu/images/products/5Z6uRBNOaa6oUzQ3uD1XQLnvvQv.jpg', 0, 1),
       (@ListingId, N'/ThuongMaiDienTu/images/products/OIP.jpg', 1, 0),
       (@ListingId, N'/ThuongMaiDienTu/images/products/OIP (1).jpg', 2, 0);
END;
COMMIT TRANSACTION;
-- Hiển thị ID để bạn mở trang chi tiết
SELECT @ListingId                             AS ListingId,
       N'Chuyển Sinh Thành Slime - Tập 1'     AS ProductTitle,
       N'http://localhost:8080/ThuongMaiDienTu/product-detail?id='
           + CAST(@ListingId AS NVARCHAR(20)) AS TestUrl;

END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO


USE MangaZ;
GO

-- Lấy một người dùng có sẵn để làm người bán
DECLARE
@SellerId INT;
DECLARE
@ProductTypeId INT;

SELECT TOP 1 @SellerId = Id
FROM dbo.Users
ORDER BY Id;

SELECT TOP 1 @ProductTypeId = ProductTypeId
FROM dbo.ProductType
ORDER BY ProductTypeId;

-- Kiểm tra dữ liệu khóa ngoại
IF
@SellerId IS NULL OR @ProductTypeId IS NULL
BEGIN
    THROW
50001,
        N'Cần có ít nhất một User và một ProductType trước khi thêm listing.',
        1;
END;

-- Dữ liệu mẫu và URL ảnh minh họa
DECLARE
@Seed TABLE (
    ListingCode NVARCHAR(50),
    Title NVARCHAR(255),
    ShortDescription NVARCHAR(500),
    Description NVARCHAR(MAX),
    Price DECIMAL(18,2),
    OriginalPrice DECIMAL(18,2),
    Quantity INT,
    ListingType NVARCHAR(20),
    ImageUrl NVARCHAR(1000)
);

INSERT INTO @Seed
VALUES ('TEST-MANGA-002',
        N'Doraemon tập 2 - còn đẹp',
        N'Truyện được bảo quản cẩn thận.',
        N'Doraemon tập 2, ruột sách sạch, gáy còn chắc chắn.',
        18000, 20000, 1, 'Sale',
        'https://picsum.photos/seed/mangaz02/400/600'),
       ('TEST-MANGA-003',
        N'Doraemon tuyển tập truyện ngắn',
        N'Tuyển tập truyện ngắn dành cho người sưu tầm.',
        N'Tuyển tập Doraemon, phù hợp để đọc giải trí hoặc bổ sung bộ sưu tập.',
        45000, 55000, 1, 'Sale',
        'https://picsum.photos/seed/mangaz03/400/600'),
       ('TEST-MANGA-004',
        N'One Piece tập 10',
        N'Truyện One Piece đã qua sử dụng.',
        N'Tập 10 của One Piece. Tình trạng tốt, có thể có dấu hiệu sử dụng nhẹ.',
        22000, 25000, 1, 'Sale',
        'https://picsum.photos/seed/mangaz04/400/600'),
       ('TEST-MANGA-005',
        N'One Piece tập 20 - đấu giá',
        N'Bài đăng đấu giá thử nghiệm.',
        N'Phiên đấu giá thử nghiệm cho One Piece tập 20. Thông tin giá dùng để kiểm tra giao diện.',
        30000, 35000, 1, 'Auction',
        'https://picsum.photos/seed/mangaz05/400/600'),
       ('TEST-MANGA-006',
        N'Naruto tập 5',
        N'Manga Naruto, tình trạng khá tốt.',
        N'Naruto tập 5. Bìa còn nguyên, các trang không bị thiếu.',
        20000, 25000, 1, 'Sale',
        'https://picsum.photos/seed/mangaz06/400/600'),
       ('TEST-MANGA-007',
        N'Naruto tập 10 - muốn trao đổi',
        N'Bài đăng trao đổi truyện.',
        N'Muốn trao đổi Naruto tập 10 với manga khác có tình trạng tương đương.',
        25000, 25000, 1, 'Trade',
        'https://picsum.photos/seed/mangaz07/400/600'),
       ('TEST-MANGA-008',
        N'Conan tập 15',
        N'Truyện trinh thám đã qua sử dụng.',
        N'Tập 15 của Thám tử lừng danh Conan. Sách được giữ gìn tương đối tốt.',
        18000, 22000, 1, 'Sale',
        'https://picsum.photos/seed/mangaz08/400/600'),
       ('TEST-MANGA-009',
        N'Bộ truyện Dragon Ball',
        N'Bộ truyện dành cho người yêu thích manga hành động.',
        N'Bài đăng bộ Dragon Ball để kiểm tra tìm kiếm các từ khóa khác nhau.',
        120000, 150000, 1, 'Sale',
        'https://picsum.photos/seed/mangaz09/400/600'),
       ('TEST-MANGA-010',
        N'Doraemon tập đặc biệt - đấu giá',
        N'Bài đăng đấu giá Doraemon.',
        N'Một bài đăng Doraemon khác để kiểm tra tìm kiếm nhiều kết quả cùng từ khóa.',
        40000, 45000, 1, 'Auction',
        'https://picsum.photos/seed/mangaz10/400/600');

-- Lưu ID của những listing vừa tạo
DECLARE
@Inserted TABLE (
    ListingId INT,
    ListingCode NVARCHAR(50),
    ImageUrl NVARCHAR(1000)
);

INSERT INTO dbo.Listings (ListingCode,
                          SellerId,
                          ProductTypeId,
                          Title,
                          ShortDescription,
                          Description,
                          Price,
                          OriginalPrice,
                          Quantity,
                          ListingType,
                          Status)
    OUTPUT inserted.ListingId,
    inserted.ListingCode
INTO @Inserted (ListingId, ListingCode)
SELECT s.ListingCode,
       @SellerId,
       @ProductTypeId,
       s.Title,
       s.ShortDescription,
       s.Description,
       s.Price,
       s.OriginalPrice,
       s.Quantity,
       s.ListingType,
       'Active'
FROM @Seed s;

-- Gắn ảnh cho từng listing vừa tạo
UPDATE i
SET i.ImageUrl = s.ImageUrl FROM @Inserted i
JOIN @Seed s
ON s.ListingCode = i.ListingCode;

INSERT INTO dbo.ListingImages (ListingId,
                               ImageUrl,
                               DisplayOrder,
                               IsPrimary)
SELECT i.ListingId,
       i.ImageUrl,
       1,
       1
FROM @Inserted i;

-- Xem kết quả
SELECT l.ListingId,
       l.ListingCode,
       l.Title,
       l.Price,
       l.ListingType,
       l.Status,
       li.ImageUrl
FROM dbo.Listings l
         JOIN @Inserted i ON i.ListingId = l.ListingId
         LEFT JOIN dbo.ListingImages li
                   ON li.ListingId = l.ListingId
                       AND li.IsPrimary = 1
ORDER BY l.ListingId;
GO
IF OBJECT_ID('dbo.Tags', 'U') IS NULL
BEGIN
CREATE TABLE dbo.Tags
(
    TagId     INT IDENTITY(1,1) PRIMARY KEY,
    TagName   NVARCHAR(100) NOT NULL UNIQUE,
    Slug      VARCHAR(100) NOT NULL UNIQUE,
    TagType   NVARCHAR(30) NOT NULL,
    CreatedAt DATETIME2    NOT NULL DEFAULT SYSDATETIME()
);
END;
GO
IF OBJECT_ID('dbo.ListingTags', 'U') IS NULL
BEGIN
CREATE TABLE dbo.ListingTags
(
    ListingId INT NOT NULL,
    TagId     INT NOT NULL,

    CONSTRAINT PK_ListingTags
        PRIMARY KEY (ListingId, TagId),

    CONSTRAINT FK_ListingTags_Listings
        FOREIGN KEY (ListingId)
            REFERENCES dbo.Listings (ListingId),

    CONSTRAINT FK_ListingTags_Tags
        FOREIGN KEY (TagId)
            REFERENCES dbo.Tags (TagId)
);
END;
GO

CREATE TABLE dbo.Authors
(
    AuthorId   INT IDENTITY(1,1) PRIMARY KEY,
    AuthorName NVARCHAR(150) NOT NULL
);
GO
CREATE TABLE dbo.ListingAuthors
(
    ListingId INT NOT NULL,
    AuthorId  INT NOT NULL,

    CONSTRAINT PK_ListingAuthors
        PRIMARY KEY (ListingId, AuthorId),

    CONSTRAINT FK_ListingAuthors_Listings
        FOREIGN KEY (ListingId)
            REFERENCES dbo.Listings (ListingId)
            ON DELETE CASCADE,

    CONSTRAINT FK_ListingAuthors_Authors
        FOREIGN KEY (AuthorId)
            REFERENCES dbo.Authors (AuthorId)
);
GO

CREATE INDEX IX_ListingAuthors_AuthorId
    ON dbo.ListingAuthors (AuthorId);
GO
CREATE TABLE dbo.SellerProfiles
(
    SellerId            INT       NOT NULL PRIMARY KEY,
    PickupAddressId     INT NULL,
    Status              NVARCHAR(20) NOT NULL
        DEFAULT N'Pending',
    RegisteredAt        DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),
    ReviewedAt          DATETIME2 NULL,
    CONSTRAINT FK_SellerProfiles_Users
        FOREIGN KEY (SellerId)
            REFERENCES dbo.Users (Id),
    CONSTRAINT CK_SellerProfiles_Status
        CHECK (Status IN (
                          N'Pending',
                          N'Approved',
                          N'Rejected',
                          N'Suspended'
            )),
    CONSTRAINT FK_SellerProfiles_PickupAddress
        FOREIGN KEY (PickupAddressId)
            REFERENCES dbo.DeliveryAddresses (Id)
);
GO
INSERT INTO dbo.SellerProfiles (SellerId, PickupAddressId, Status)
VALUES (2, NULL, N'Approved');
 --     Tạo bảng lưu trữ bình luận / hỏi đáp
IF OBJECT_ID(N'dbo.ListingComments', N'U') IS NOT NULL
DROP TABLE dbo.ListingComments;
GO
CREATE TABLE dbo.ListingComments (
                                     CommentId INT IDENTITY(1,1) NOT NULL
                                         CONSTRAINT PK_ListingComments PRIMARY KEY,

                                     ListingId INT NOT NULL,
                                     UserId INT NOT NULL,
                                     ParentCommentId INT NULL,

                                     Content NVARCHAR(1000) NOT NULL,

                                     IsEdited BIT NOT NULL
                                         CONSTRAINT DF_ListingComments_IsEdited DEFAULT 0,

                                     CreatedAt DATETIME2 NOT NULL
                                         CONSTRAINT DF_ListingComments_CreatedAt DEFAULT SYSDATETIME(),

                                     UpdatedAt DATETIME2 NULL,

                                     Sentiment NVARCHAR(20) NOT NULL
                                         CONSTRAINT DF_ListingComments_Sentiment DEFAULT N'NEUTRAL',

                                     CONSTRAINT FK_ListingComments_Listings
                                         FOREIGN KEY (ListingId)
                                             REFERENCES dbo.Listings(ListingId)
                                             ON DELETE CASCADE,

                                     CONSTRAINT FK_ListingComments_Users
                                         FOREIGN KEY (UserId)
                                             REFERENCES dbo.Users(Id),

                                     CONSTRAINT FK_ListingComments_Parent
                                         FOREIGN KEY (ParentCommentId)
                                             REFERENCES dbo.ListingComments(CommentId)
                                             ON DELETE NO ACTION
);
GO
USE MangaZ;
GO


BEGIN TRY
BEGIN TRANSACTION;

    DECLARE @ListingId INT;
    DECLARE @BuyerId INT;
    DECLARE @SellerId INT;

    -- 1. Lấy tự động 1 ListingId bất kỳ đang Active
SELECT TOP 1
        @ListingId = ListingId,
    @SellerId = SellerId
FROM dbo.Listings
WHERE Status = 'Active'
ORDER BY ListingId ASC;

-- 2. Lấy 1 UserId làm Người mua (khác với Người bán)
SELECT TOP 1 @BuyerId = Id
FROM dbo.Users
WHERE Id <> @SellerId
ORDER BY Id ASC;

-- Nếu không tìm thấy người mua khác, dùng tạm người bán làm mẫu
IF @BuyerId IS NULL
        SET @BuyerId = @SellerId;

    -- Kiểm tra nếu có đủ ListingId để chèn
    IF @ListingId IS NOT NULL
BEGIN
            DECLARE @ParentCommentId1 INT;
            DECLARE @ParentCommentId2 INT;

            -- -------------------------------------------------------------
            -- MẪU 1: Câu hỏi về tình trạng sách + Người bán trả lời
            -- -------------------------------------------------------------

INSERT INTO dbo.ListingComments
(ListingId, UserId, ParentCommentId, Content,
 IsEdited, CreatedAt, Sentiment)
VALUES (
           @ListingId,
           @BuyerId,
           NULL,
           N'Chào shop, tập này là bản in năm nào vậy ạ? Bìa có bị gập nếp hay gáy bị trầy xước nhiều không?',
           0,
           DATEADD(HOUR, -5, SYSDATETIME()),
           N'NEUTRAL'
       );

SET @ParentCommentId1 = SCOPE_IDENTITY();

            -- Câu trả lời của Người bán cho Mẫu 1
INSERT INTO dbo.ListingComments
(ListingId, UserId, ParentCommentId, Content,
 IsEdited, CreatedAt, Sentiment)
VALUES (
           @ListingId,
           @SellerId,
           @ParentCommentId1,
           N'Chào bạn! Đây là bản in tái bản 2021 nhé. Sách giữ rất kỹ nên gáy còn nguyên, bìa bọc nylon từ lúc mới mua ạ.',
           0,
           DATEADD(HOUR, -4, SYSDATETIME()),
           N'POSITIVE'
       );

-- -------------------------------------------------------------
-- MẪU 2: Câu hỏi về đóng gói/vận chuyển + Bình luận ĐÃ CHỈNH SỬA
-- -------------------------------------------------------------

INSERT INTO dbo.ListingComments
(ListingId, UserId, ParentCommentId, Content,
 IsEdited, CreatedAt, UpdatedAt, Sentiment)
VALUES (
           @ListingId,
           @BuyerId,
           NULL,
           N'Shop có đóng gói xốp nổ chống sốc cẩn thận không ạ? Mình mua gửi đi xa sợ bị móp góc sách. (Đã sửa: Thêm hỏi về phí ship)',
           1,
           DATEADD(HOUR, -3, SYSDATETIME()),
           DATEADD(HOUR, -2, SYSDATETIME()),
           N'NEUTRAL'
       );

SET @ParentCommentId2 = SCOPE_IDENTITY();

            -- Câu trả lời của Người bán cho Mẫu 2
INSERT INTO dbo.ListingComments
(ListingId, UserId, ParentCommentId, Content,
 IsEdited, CreatedAt, Sentiment)
VALUES (
           @ListingId,
           @SellerId,
           @ParentCommentId2,
           N'Bạn yên tâm nhé, bên mình luôn bọc 3-4 lớp chống sốc và chèn bìa carton phẳng 2 mặt trước khi cho vào hộp ạ.',
           0,
           DATEADD(HOUR, -1, SYSDATETIME()),
           N'POSITIVE'
       );

PRINT N'=== THÊM DỮ LIỆU MẪU BÌNH LUẬN THÀNH CÔNG ===';
END
ELSE
BEGIN
            PRINT N'Không tìm thấy bài đăng (Listing) nào có trạng thái Active.';
END;

COMMIT TRANSACTION;
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO

-- Kiểm tra lại danh sách bình luận vừa chèn
SELECT
    c.CommentId,
    c.ListingId,
    u.FullName AS [NguoiBinhLuan],
    c.ParentCommentId,
    c.Content,
    c.IsEdited,
    c.Sentiment,
    c.CreatedAt,
    c.UpdatedAt
FROM dbo.ListingComments c
    JOIN dbo.Users u ON c.UserId = u.Id
ORDER BY c.CommentId ASC;
GO

CREATE TABLE dbo.Favorites
(
    FavoriteId INT IDENTITY(1,1) NOT NULL
        CONSTRAINT PK_Favorites PRIMARY KEY,
    UserId INT NOT NULL,
    ListingId INT NOT NULL,
    CreatedAt DATETIME2 NOT NULL
        CONSTRAINT DF_Favorites_CreatedAt DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Favorites_Users
        FOREIGN KEY (UserId)
            REFERENCES dbo.Users(Id)
            ON DELETE CASCADE,
    CONSTRAINT FK_Favorites_Listings
        FOREIGN KEY (ListingId)
            REFERENCES dbo.Listings(ListingId)
            ON DELETE CASCADE,
    CONSTRAINT UQ_Favorites_User_Listing
        UNIQUE (UserId, ListingId)
);
GO
CREATE INDEX IX_Favorites_ListingId
    ON dbo.Favorites(ListingId);
GO
INSERT INTO dbo.Favorites (UserId, ListingId)
VALUES (2, 1);
USE MangaZ;
GO

-- 1. Tạo bảng lưu phiên đấu giá
CREATE TABLE dbo.Auctions
(
    AuctionId            INT IDENTITY(1,1) PRIMARY KEY,
    ListingId            INT            NOT NULL UNIQUE,
    StartingPrice        DECIMAL(18, 2) NOT NULL,
    BidIncrement         DECIMAL(18, 2) NOT NULL DEFAULT 10000,
    CurrentPrice         DECIMAL(18, 2) NOT NULL,
    HighestBidderId      INT            NULL,
    DepositPercent       DECIMAL(5, 2)  NOT NULL DEFAULT 10.00,
    CurrentDepositAmount DECIMAL(18, 2) NOT NULL DEFAULT 0,
    StartTime            DATETIME2      NOT NULL,
    EndTime              DATETIME2      NOT NULL,
    AuctionStatus        NVARCHAR(30)   NOT NULL DEFAULT N'PendingApproval',
    -- PendingApproval, Active, Ended, Expired, Rejected
    WinnerOrderId        INT            NULL,
    CreatedAt            DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Auctions_Listings FOREIGN KEY (ListingId) REFERENCES dbo.Listings (ListingId),
    CONSTRAINT FK_Auctions_Bidder   FOREIGN KEY (HighestBidderId) REFERENCES dbo.Users (Id),
    CONSTRAINT FK_Auctions_Order    FOREIGN KEY (WinnerOrderId) REFERENCES dbo.Orders (OrderId)
);
GO

-- 2. Tạo bảng lịch sử trả giá
CREATE TABLE dbo.AuctionBids
(
    BidId         INT IDENTITY(1,1) PRIMARY KEY,
    AuctionId     INT            NOT NULL,
    BidderId      INT            NOT NULL,
    BidAmount     DECIMAL(18, 2) NOT NULL,
    DepositAmount DECIMAL(18, 2) NOT NULL,
    BidStatus     NVARCHAR(20)   NOT NULL DEFAULT N'Leading', -- Leading, Outbid, Won
    CreatedAt     DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_AuctionBids_Auctions FOREIGN KEY (AuctionId) REFERENCES dbo.Auctions (AuctionId),
    CONSTRAINT FK_AuctionBids_Users    FOREIGN KEY (BidderId) REFERENCES dbo.Users (Id)
);
GO

-- 3. Cho phép WalletTransactions ghi nhận giao dịch cọc/hoàn cọc đấu giá (chưa có OrderId)
ALTER TABLE dbo.WalletTransactions
ALTER COLUMN OrderId INT NULL;
GO

ALTER TABLE dbo.WalletTransactions
    ADD AuctionId INT NULL
        CONSTRAINT FK_WalletTransactions_Auctions FOREIGN KEY REFERENCES dbo.Auctions (AuctionId);
GO