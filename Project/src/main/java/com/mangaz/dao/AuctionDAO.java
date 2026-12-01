package com.mangaz.dao;

import com.mangaz.model.Auction;
import com.mangaz.model.AuctionBid;
import com.mangaz.util.DBConnection;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class AuctionDAO {

    public static class BidResult {
        private final boolean success;
        private final String message;

        public BidResult(boolean success, String message) {
            this.success = success;
            this.message = message;
        }

        public boolean isSuccess() { return success; }
        public String getMessage() { return message; }
    }

    // 1. Tạo bản ghi phiên đấu giá ngay sau khi Seller tạo Listing
    public void createAuctionForLatestListing(
            int sellerId,
            String title,
            BigDecimal startingPrice,
            BigDecimal bidIncrement,
            LocalDateTime startTime,
            LocalDateTime endTime
    ) throws SQLException {

        String findListingSql = """
            SELECT TOP 1 ListingId
            FROM dbo.Listings
            WHERE SellerId = ? AND Title = ? AND ListingType = N'Auction'
            ORDER BY ListingId DESC
        """;

        String insertAuctionSql = """
            INSERT INTO dbo.Auctions
            (ListingId, StartingPrice, BidIncrement, CurrentPrice,
             DepositPercent, CurrentDepositAmount, StartTime, EndTime, AuctionStatus)
            VALUES (?, ?, ?, ?, 10.00, 0, ?, ?, N'PendingApproval')
        """;

        try (Connection conn = DBConnection.getConnection()) {
            int listingId = -1;
            try (PreparedStatement ps = conn.prepareStatement(findListingSql)) {
                ps.setInt(1, sellerId);
                ps.setString(2, title);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        listingId = rs.getInt("ListingId");
                    }
                }
            }

            if (listingId <= 0) {
                throw new SQLException("Không tìm thấy bài đăng đấu giá vừa tạo.");
            }

            try (PreparedStatement ps = conn.prepareStatement(insertAuctionSql)) {
                ps.setInt(1, listingId);
                ps.setBigDecimal(2, startingPrice);
                ps.setBigDecimal(3, bidIncrement);
                ps.setBigDecimal(4, startingPrice);
                ps.setTimestamp(5, Timestamp.valueOf(startTime));
                ps.setTimestamp(6, Timestamp.valueOf(endTime));
                ps.executeUpdate();
            }
        }
    }

    // 2. Lấy thông tin phiên đấu giá theo ListingId
    public Auction findByListingId(int listingId) {
        String sql = """
            SELECT a.*, COALESCE(u.FullName, u.Username) AS HighestBidderName
            FROM dbo.Auctions a
            LEFT JOIN dbo.Users u ON a.HighestBidderId = u.Id
            WHERE a.ListingId = ?
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, listingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapAuction(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // 3. Lấy lịch sử đặt giá của một phiên đấu giá
    public List<AuctionBid> getBidsByAuctionId(int auctionId) {
        List<AuctionBid> list = new ArrayList<>();
        String sql = """
            SELECT b.*, COALESCE(u.FullName, u.Username) AS BidderName
            FROM dbo.AuctionBids b
            JOIN dbo.Users u ON b.BidderId = u.Id
            WHERE b.AuctionId = ?
            ORDER BY b.BidAmount DESC, b.BidId DESC
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, auctionId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    AuctionBid bid = new AuctionBid();
                    bid.setBidId(rs.getInt("BidId"));
                    bid.setAuctionId(rs.getInt("AuctionId"));
                    bid.setBidderId(rs.getInt("BidderId"));
                    bid.setBidderName(rs.getString("BidderName"));
                    bid.setBidAmount(rs.getBigDecimal("BidAmount"));
                    bid.setDepositAmount(rs.getBigDecimal("DepositAmount"));
                    bid.setBidStatus(rs.getString("BidStatus"));
                    bid.setCreatedAt(rs.getTimestamp("CreatedAt"));
                    list.add(bid);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 4. Người dùng đặt giá đấu (Trừ cọc 10% ví mới + Hoàn cọc 10% ví người cũ)
    public BidResult placeBid(int listingId, int bidderId, BigDecimal bidAmount) {
        if (bidAmount == null || bidAmount.compareTo(BigDecimal.ZERO) <= 0) {
            return new BidResult(false, "Mức giá đặt không hợp lệ.");
        }

        String lockAuctionSql = """
            SELECT a.AuctionId, a.StartingPrice, a.BidIncrement, a.CurrentPrice,
                   a.HighestBidderId, a.DepositPercent, a.CurrentDepositAmount,
                   a.StartTime, a.EndTime, a.AuctionStatus,
                   l.SellerId, l.Status AS ListingStatus, l.Title
            FROM dbo.Auctions a WITH (UPDLOCK, ROWLOCK)
            JOIN dbo.Listings l WITH (UPDLOCK, ROWLOCK) ON a.ListingId = l.ListingId
            WHERE a.ListingId = ?
        """;

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);

            try {
                int auctionId;
                int sellerId;
                String listingTitle;
                String listingStatus;
                String auctionStatus;
                BigDecimal startingPrice;
                BigDecimal bidIncrement;
                BigDecimal currentPrice;
                Integer prevBidderId;
                BigDecimal depositPercent;
                BigDecimal prevDepositAmount;
                Timestamp startTime;
                Timestamp endTime;

                try (PreparedStatement ps = conn.prepareStatement(lockAuctionSql)) {
                    ps.setInt(1, listingId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return new BidResult(false, "Không tìm thấy phiên đấu giá.");
                        }
                        auctionId = rs.getInt("AuctionId");
                        sellerId = rs.getInt("SellerId");
                        listingTitle = rs.getString("Title");
                        listingStatus = rs.getString("ListingStatus");
                        auctionStatus = rs.getString("AuctionStatus");
                        startingPrice = rs.getBigDecimal("StartingPrice");
                        bidIncrement = rs.getBigDecimal("BidIncrement");
                        currentPrice = rs.getBigDecimal("CurrentPrice");
                        int rawPrevId = rs.getInt("HighestBidderId");
                        prevBidderId = rs.wasNull() ? null : rawPrevId;
                        depositPercent = rs.getBigDecimal("DepositPercent");
                        prevDepositAmount = rs.getBigDecimal("CurrentDepositAmount");
                        startTime = rs.getTimestamp("StartTime");
                        endTime = rs.getTimestamp("EndTime");
                    }
                }

                Timestamp now = new Timestamp(System.currentTimeMillis());

                if (!"Active".equalsIgnoreCase(listingStatus)
                        || !"Active".equalsIgnoreCase(auctionStatus)) {
                    conn.rollback();
                    return new BidResult(false, "Phiên đấu giá chưa được duyệt hoặc đã đóng.");
                }

                if (startTime != null && now.before(startTime)) {
                    conn.rollback();
                    return new BidResult(false, "Phiên đấu giá chưa đến thời gian bắt đầu.");
                }

                if (endTime == null || !now.before(endTime)) {
                    conn.rollback();
                    settleExpiredAuctions();
                    return new BidResult(false, "Phiên đấu giá đã kết thúc.");
                }

                if (sellerId == bidderId) {
                    conn.rollback();
                    return new BidResult(false, "Bạn không thể tự đấu giá sản phẩm của chính mình.");
                }

                if (prevBidderId != null && prevBidderId == bidderId) {
                    conn.rollback();
                    return new BidResult(false, "Bạn đang là người đặt giá cao nhất hiện tại.");
                }

                BigDecimal minRequiredBid = (prevBidderId == null)
                        ? startingPrice
                        : currentPrice.add(bidIncrement);

                if (bidAmount.compareTo(minRequiredBid) < 0) {
                    conn.rollback();
                    return new BidResult(
                            false,
                            String.format("Giá đặt tối thiểu hiện tại là %,.0f ₫.", minRequiredBid)
                    );
                }

                // Tính tiền cọc 10%
                BigDecimal newDeposit = bidAmount
                        .multiply(depositPercent)
                        .divide(BigDecimal.valueOf(100), 0, RoundingMode.CEILING);

                // Trừ tiền cọc 10% từ ví người đặt giá mới
                boolean deducted = adjustWalletBalance(
                        conn,
                        bidderId,
                        auctionId,
                        newDeposit,
                        false,
                        "Tạm giữ cọc 10% đấu giá: " + listingTitle
                );

                if (!deducted) {
                    conn.rollback();
                    return new BidResult(
                            false,
                            String.format("Số dư ví MangaZ Pay không đủ để đặt cọc %,.0f ₫ (10%%).", newDeposit)
                    );
                }

                // Hoàn trả ngay tiền cọc cho người dẫn đầu trước đó (nếu có)
                if (prevBidderId != null
                        && prevDepositAmount != null
                        && prevDepositAmount.compareTo(BigDecimal.ZERO) > 0) {
                    adjustWalletBalance(
                            conn,
                            prevBidderId,
                            auctionId,
                            prevDepositAmount,
                            true,
                            "Hoàn cọc do bị vượt giá đấu: " + listingTitle
                    );

                    try (PreparedStatement psOutbid = conn.prepareStatement("""
                        UPDATE dbo.AuctionBids
                        SET BidStatus = N'Outbid'
                        WHERE AuctionId = ? AND BidStatus = N'Leading'
                    """)) {
                        psOutbid.setInt(1, auctionId);
                        psOutbid.executeUpdate();
                    }
                }

                // Lưu lượt đặt giá mới
                try (PreparedStatement psBid = conn.prepareStatement("""
                    INSERT INTO dbo.AuctionBids (AuctionId, BidderId, BidAmount, DepositAmount, BidStatus)
                    VALUES (?, ?, ?, ?, N'Leading')
                """)) {
                    psBid.setInt(1, auctionId);
                    psBid.setInt(2, bidderId);
                    psBid.setBigDecimal(3, bidAmount);
                    psBid.setBigDecimal(4, newDeposit);
                    psBid.executeUpdate();
                }

                // Cập nhật giá hiện tại trên Auctions và Listings
                try (PreparedStatement psUpdAuction = conn.prepareStatement("""
                    UPDATE dbo.Auctions
                    SET CurrentPrice = ?,
                        HighestBidderId = ?,
                        CurrentDepositAmount = ?
                    WHERE AuctionId = ?
                """)) {
                    psUpdAuction.setBigDecimal(1, bidAmount);
                    psUpdAuction.setInt(2, bidderId);
                    psUpdAuction.setBigDecimal(3, newDeposit);
                    psUpdAuction.setInt(4, auctionId);
                    psUpdAuction.executeUpdate();
                }

                try (PreparedStatement psUpdListing = conn.prepareStatement("""
                    UPDATE dbo.Listings
                    SET Price = ?, UpdatedAt = SYSDATETIME()
                    WHERE ListingId = ?
                """)) {
                    psUpdListing.setBigDecimal(1, bidAmount);
                    psUpdListing.setInt(2, listingId);
                    psUpdListing.executeUpdate();
                }

                conn.commit();
                return new BidResult(
                        true,
                        String.format("Đặt giá %,.0f ₫ thành công! Đã tạm giữ cọc %,.0f ₫.", bidAmount, newDeposit)
                );

            } catch (Exception e) {
                conn.rollback();
                e.printStackTrace();
                return new BidResult(false, "Lỗi hệ thống khi đặt giá: " + e.getMessage());
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return new BidResult(false, "Không thể kết nối cơ sở dữ liệu.");
        }
    }

    // 5. Chốt các phiên đấu giá đã hết giờ -> Tự động tạo đơn hàng cho người thắng
    public void settleExpiredAuctions() {
        String findExpiredSql = """
            SELECT a.AuctionId, a.ListingId, a.CurrentPrice, a.HighestBidderId,
                   a.CurrentDepositAmount, l.SellerId, l.Title
            FROM dbo.Auctions a WITH (UPDLOCK, READPAST)
            JOIN dbo.Listings l ON a.ListingId = l.ListingId
            WHERE a.AuctionStatus = N'Active'
              AND a.EndTime <= SYSDATETIME()
        """;

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);

            try (PreparedStatement ps = conn.prepareStatement(findExpiredSql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    int auctionId = rs.getInt("AuctionId");
                    int listingId = rs.getInt("ListingId");
                    BigDecimal finalPrice = rs.getBigDecimal("CurrentPrice");
                    BigDecimal depositPaid = rs.getBigDecimal("CurrentDepositAmount");
                    int winnerId = rs.getInt("HighestBidderId");
                    boolean hasWinner = !rs.wasNull();

                    if (!hasWinner) {
                        // Không có ai đặt giá -> Hết hạn
                        try (PreparedStatement psExp = conn.prepareStatement("""
                            UPDATE dbo.Auctions SET AuctionStatus = N'Expired' WHERE AuctionId = ?
                        """)) {
                            psExp.setInt(1, auctionId);
                            psExp.executeUpdate();
                        }
                        try (PreparedStatement psList = conn.prepareStatement("""
                            UPDATE dbo.Listings SET Status = N'Expired', UpdatedAt = SYSDATETIME() WHERE ListingId = ?
                        """)) {
                            psList.setInt(1, listingId);
                            psList.executeUpdate();
                        }
                        continue;
                    }

                    // Lấy địa chỉ giao hàng mặc định của người thắng
                    String recipientName = "Người thắng đấu giá";
                    String phoneNumber = "Chưa cập nhật";
                    String shippingAddress = "Vui lòng liên hệ người mua để xác nhận địa chỉ";

                    try (PreparedStatement psAddr = conn.prepareStatement("""
                        SELECT TOP 1 RecipientName, PhoneNumber, AddressDetail, Ward, CityProvince
                        FROM dbo.DeliveryAddresses
                        WHERE UserId = ?
                        ORDER BY IsDefault DESC, Id DESC
                    """)) {
                        psAddr.setInt(1, winnerId);
                        try (ResultSet rsAddr = psAddr.executeQuery()) {
                            if (rsAddr.next()) {
                                recipientName = rsAddr.getString("RecipientName");
                                phoneNumber = rsAddr.getString("PhoneNumber");
                                shippingAddress = rsAddr.getString("AddressDetail") + ", "
                                        + rsAddr.getString("Ward") + ", "
                                        + rsAddr.getString("CityProvince");
                            } else {
                                try (PreparedStatement psUser = conn.prepareStatement("""
                                    SELECT COALESCE(FullName, Username) AS Name, PhoneNumber
                                    FROM dbo.Users WHERE Id = ?
                                """)) {
                                    psUser.setInt(1, winnerId);
                                    try (ResultSet rsUser = psUser.executeQuery()) {
                                        if (rsUser.next()) {
                                            recipientName = rsUser.getString("Name");
                                            if (rsUser.getString("PhoneNumber") != null) {
                                                phoneNumber = rsUser.getString("PhoneNumber");
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Số tiền còn lại phải thanh toán = Giá thắng - Tiền cọc 10% đã giữ
                    BigDecimal remainingAmount = finalPrice.subtract(
                            depositPaid != null ? depositPaid : BigDecimal.ZERO
                    );
                    if (remainingAmount.compareTo(BigDecimal.ZERO) < 0) {
                        remainingAmount = BigDecimal.ZERO;
                    }

                    // Tạo đơn hàng bình thường trong dbo.Orders
                    int newOrderId = -1;
                    try (PreparedStatement psOrder = conn.prepareStatement("""
                        INSERT INTO dbo.Orders
                        (UserId, RecipientName, PhoneNumber, ShippingAddress,
                         ShippingFee, TotalAmount, PaymentMethod, DeliveryMethod,
                         Status, PaymentStatus, IsBuyNow)
                        VALUES (?, ?, ?, ?, 0, ?, N'COD', N'Vận chuyển nhanh', N'Pending', N'Unpaid', 1)
                    """, Statement.RETURN_GENERATED_KEYS)) {
                        psOrder.setInt(1, winnerId);
                        psOrder.setString(2, recipientName);
                        psOrder.setString(3, phoneNumber);
                        psOrder.setString(4, shippingAddress);
                        psOrder.setBigDecimal(5, remainingAmount);
                        psOrder.executeUpdate();

                        try (ResultSet rsKey = psOrder.getGeneratedKeys()) {
                            if (rsKey.next()) {
                                newOrderId = rsKey.getInt(1);
                            }
                        }
                    }

                    if (newOrderId > 0) {
                        try (PreparedStatement psDetail = conn.prepareStatement("""
                            INSERT INTO dbo.OrderDetails (OrderId, ListingId, Quantity, Price)
                            VALUES (?, ?, 1, ?)
                        """)) {
                            psDetail.setInt(1, newOrderId);
                            psDetail.setInt(2, listingId);
                            psDetail.setBigDecimal(3, remainingAmount);
                            psDetail.executeUpdate();
                        }
                    }
                    int sellerId = rs.getInt("SellerId");
                    String listingTitle = rs.getString("Title");

                    // Chuyển 10% tiền cọc của người thắng vào ví người bán
                    if (depositPaid != null && depositPaid.compareTo(BigDecimal.ZERO) > 0) {
                        adjustWalletBalance(
                                conn,
                                sellerId,
                                auctionId,
                                depositPaid,
                                true,
                                "Nhận tiền cọc 10% từ phiên đấu giá: " + listingTitle
                        );
                    }

                    try (PreparedStatement psWinBid = conn.prepareStatement("""
                        UPDATE dbo.AuctionBids
                        SET BidStatus = N'Won'
                        WHERE AuctionId = ? AND BidStatus = N'Leading'
                    """)) {
                        psWinBid.setInt(1, auctionId);
                        psWinBid.executeUpdate();
                    }

                    try (PreparedStatement psEnd = conn.prepareStatement("""
                        UPDATE dbo.Auctions
                        SET AuctionStatus = N'Ended',
                            WinnerOrderId = ?
                        WHERE AuctionId = ?
                    """)) {
                        if (newOrderId > 0) {
                            psEnd.setInt(1, newOrderId);
                        } else {
                            psEnd.setNull(1, Types.INTEGER);
                        }
                        psEnd.setInt(2, auctionId);
                        psEnd.executeUpdate();
                    }

                    try (PreparedStatement psListing = conn.prepareStatement("""
                        UPDATE dbo.Listings
                        SET Price = ?, Quantity = 0, Status = N'Sold', UpdatedAt = SYSDATETIME()
                        WHERE ListingId = ?
                    """)) {
                        psListing.setBigDecimal(1, finalPrice);
                        psListing.setInt(2, listingId);
                        psListing.executeUpdate();
                    }
                }

                conn.commit();
            } catch (Exception e) {
                conn.rollback();
                e.printStackTrace();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // 6. Admin duyệt hoặc từ chối bài đăng (cả Sale và Auction)
    public boolean processListingApproval(int listingId, boolean approve) {
        String getListingSql = """
            SELECT ListingType, Status
            FROM dbo.Listings WITH (UPDLOCK, ROWLOCK)
            WHERE ListingId = ?
        """;

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                String listingType;
                String status;

                try (PreparedStatement ps = conn.prepareStatement(getListingSql)) {
                    ps.setInt(1, listingId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }
                        listingType = rs.getString("ListingType");
                        status = rs.getString("Status");
                    }
                }

                if (!"Pending".equalsIgnoreCase(status)) {
                    conn.rollback();
                    return false;
                }

                String newListingStatus = approve ? "Active" : "Rejected";
                try (PreparedStatement ps = conn.prepareStatement("""
                    UPDATE dbo.Listings
                    SET Status = ?, UpdatedAt = SYSDATETIME()
                    WHERE ListingId = ?
                """)) {
                    ps.setString(1, newListingStatus);
                    ps.setInt(2, listingId);
                    ps.executeUpdate();
                }

                if ("Auction".equalsIgnoreCase(listingType)) {
                    String newAuctionStatus = approve ? "Active" : "Rejected";
                    try (PreparedStatement ps = conn.prepareStatement("""
                        UPDATE dbo.Auctions
                        SET AuctionStatus = ?,
                            StartTime = CASE
                                WHEN ? = N'Active' AND StartTime < SYSDATETIME() THEN SYSDATETIME()
                                ELSE StartTime
                            END
                        WHERE ListingId = ?
                    """)) {
                        ps.setString(1, newAuctionStatus);
                        ps.setString(2, newAuctionStatus);
                        ps.setInt(3, listingId);
                        ps.executeUpdate();
                    }
                }

                conn.commit();
                return true;
            } catch (Exception e) {
                conn.rollback();
                e.printStackTrace();
                return false;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 7. Lấy danh sách bài đăng & thống kê cho trang AdminListings
    public List<Map<String, Object>> getListingsForAdmin(String listingType, String status) {
        List<Map<String, Object>> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder("""
            SELECT l.ListingId, l.Title, l.Price, l.Quantity, l.ListingType, l.Status, l.CreatedAt,
                   COALESCE(u.FullName, u.Username) AS SellerName,
                   a.StartingPrice, a.BidIncrement, a.StartTime, a.EndTime, a.AuctionStatus
            FROM dbo.Listings l
            JOIN dbo.Users u ON l.SellerId = u.Id
            LEFT JOIN dbo.Auctions a ON l.ListingId = a.ListingId
            WHERE 1 = 1
        """);

        List<Object> params = new ArrayList<>();
        if (listingType != null && !"ALL".equalsIgnoreCase(listingType) && !listingType.isBlank()) {
            sql.append(" AND l.ListingType = ? ");
            params.add(listingType);
        }
        if (status != null && !"ALL".equalsIgnoreCase(status) && !status.isBlank()) {
            sql.append(" AND l.Status = ? ");
            params.add(status);
        }
        sql.append(" ORDER BY CASE WHEN l.Status = N'Pending' THEN 0 ELSE 1 END, l.CreatedAt DESC ");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("listingId", rs.getInt("ListingId"));
                    row.put("title", rs.getString("Title"));
                    row.put("price", rs.getBigDecimal("Price"));
                    row.put("quantity", rs.getInt("Quantity"));
                    row.put("listingType", rs.getString("ListingType"));
                    row.put("status", rs.getString("Status"));
                    row.put("createdAt", rs.getTimestamp("CreatedAt"));
                    row.put("sellerName", rs.getString("SellerName"));
                    row.put("startingPrice", rs.getBigDecimal("StartingPrice"));
                    row.put("bidIncrement", rs.getBigDecimal("BidIncrement"));
                    row.put("startTime", rs.getTimestamp("StartTime"));
                    row.put("endTime", rs.getTimestamp("EndTime"));
                    list.add(row);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public int countListingsByCondition(String listingType, String status) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM dbo.Listings WHERE 1 = 1");
        List<Object> params = new ArrayList<>();
        if (listingType != null) {
            sql.append(" AND ListingType = ? ");
            params.add(listingType);
        }
        if (status != null) {
            sql.append(" AND Status = ? ");
            params.add(status);
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // Helper trừ hoặc cộng ví trong Transaction hiện tại
    private boolean adjustWalletBalance(
            Connection conn,
            int userId,
            int auctionId,
            BigDecimal amount,
            boolean isRefund,
            String description
    ) throws SQLException {
        int walletId = -1;
        BigDecimal balanceBefore = BigDecimal.ZERO;

        try (PreparedStatement ps = conn.prepareStatement("""
            SELECT WalletId, Balance
            FROM dbo.Wallets WITH (UPDLOCK, HOLDLOCK)
            WHERE UserId = ?
        """)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    walletId = rs.getInt("WalletId");
                    balanceBefore = rs.getBigDecimal("Balance");
                }
            }
        }

        if (walletId == -1) {
            try (PreparedStatement psIns = conn.prepareStatement(
                    "INSERT INTO dbo.Wallets (UserId, Balance) VALUES (?, 0)",
                    Statement.RETURN_GENERATED_KEYS
            )) {
                psIns.setInt(1, userId);
                psIns.executeUpdate();
                try (ResultSet rsKey = psIns.getGeneratedKeys()) {
                    if (rsKey.next()) {
                        walletId = rsKey.getInt(1);
                    }
                }
            }
        }

        if (!isRefund && balanceBefore.compareTo(amount) < 0) {
            return false; // Không đủ số dư cọc
        }

        BigDecimal balanceAfter = isRefund
                ? balanceBefore.add(amount)
                : balanceBefore.subtract(amount);

        try (PreparedStatement psUpd = conn.prepareStatement("""
            UPDATE dbo.Wallets
            SET Balance = ?, UpdatedAt = SYSDATETIME()
            WHERE WalletId = ?
        """)) {
            psUpd.setBigDecimal(1, balanceAfter);
            psUpd.setInt(2, walletId);
            psUpd.executeUpdate();
        }

        try (PreparedStatement psLog = conn.prepareStatement("""
            INSERT INTO dbo.WalletTransactions
            (WalletId, OrderId, AuctionId, TransactionType, Amount, BalanceBefore, BalanceAfter, Description)
            VALUES (?, NULL, ?, ?, ?, ?, ?, ?)
        """)) {
            psLog.setInt(1, walletId);
            psLog.setInt(2, auctionId);
            psLog.setString(3, isRefund ? "Refund" : "Payment");
            psLog.setBigDecimal(4, amount);
            psLog.setBigDecimal(5, balanceBefore);
            psLog.setBigDecimal(6, balanceAfter);
            psLog.setString(7, description);
            psLog.executeUpdate();
        }

        return true;
    }

    private Auction mapAuction(ResultSet rs) throws SQLException {
        Auction a = new Auction();
        a.setAuctionId(rs.getInt("AuctionId"));
        a.setListingId(rs.getInt("ListingId"));
        a.setStartingPrice(rs.getBigDecimal("StartingPrice"));
        a.setBidIncrement(rs.getBigDecimal("BidIncrement"));
        a.setCurrentPrice(rs.getBigDecimal("CurrentPrice"));
        int bidderId = rs.getInt("HighestBidderId");
        a.setHighestBidderId(rs.wasNull() ? null : bidderId);
        a.setHighestBidderName(rs.getString("HighestBidderName"));
        a.setDepositPercent(rs.getBigDecimal("DepositPercent"));
        a.setCurrentDepositAmount(rs.getBigDecimal("CurrentDepositAmount"));
        a.setStartTime(rs.getTimestamp("StartTime"));
        a.setEndTime(rs.getTimestamp("EndTime"));
        a.setAuctionStatus(rs.getString("AuctionStatus"));
        int orderId = rs.getInt("WinnerOrderId");
        a.setWinnerOrderId(rs.wasNull() ? null : orderId);
        a.setCreatedAt(rs.getTimestamp("CreatedAt"));
        return a;
    }
    // Lấy danh sách toàn bộ phiên đấu giá cho Admin (ưu tiên Active lên đầu)
    public List<Map<String, Object>> getAllAuctionsForAdmin() {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = """
            SELECT a.AuctionId, a.ListingId, a.CurrentPrice, a.EndTime, a.AuctionStatus,
                   l.Title,
                   COALESCE(NULLIF(LTRIM(RTRIM(s.FullName)), N''), s.Username) AS SellerName,
                   COALESCE(NULLIF(LTRIM(RTRIM(b.FullName)), N''), b.Username) AS LeaderName
            FROM dbo.Auctions a
            JOIN dbo.Listings l ON a.ListingId = l.ListingId
            JOIN dbo.Users s ON l.SellerId = s.Id
            LEFT JOIN dbo.Users b ON a.HighestBidderId = b.Id
            ORDER BY
                CASE WHEN a.AuctionStatus = N'Active' THEN 0
                     WHEN a.AuctionStatus = N'PendingApproval' THEN 1
                     ELSE 2 END,
                a.EndTime ASC,
                a.AuctionId DESC
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("auctionId", rs.getInt("AuctionId"));
                row.put("listingId", rs.getInt("ListingId"));
                row.put("title", rs.getString("Title"));
                row.put("sellerName", rs.getString("SellerName"));
                row.put("currentPrice", rs.getBigDecimal("CurrentPrice"));
                row.put("leaderName", rs.getString("LeaderName"));
                row.put("endTime", rs.getTimestamp("EndTime"));
                row.put("auctionStatus", rs.getString("AuctionStatus"));
                list.add(row);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi khi tải danh sách phiên đấu giá cho Admin", e);
        }
        return list;
    }

    // Thống kê số lượng phiên đấu giá theo trạng thái
    public Map<String, Integer> getAdminAuctionStats() {
        Map<String, Integer> stats = new HashMap<>();
        stats.put("total", 0);
        stats.put("active", 0);
        stats.put("ended", 0);

        String sql = """
            SELECT
                COUNT(*) AS TotalCount,
                COALESCE(SUM(CASE WHEN AuctionStatus = N'Active' THEN 1 ELSE 0 END), 0) AS ActiveCount,
                COALESCE(SUM(CASE WHEN AuctionStatus IN (N'Ended', N'Expired') THEN 1 ELSE 0 END), 0) AS EndedCount
            FROM dbo.Auctions
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                stats.put("total", rs.getInt("TotalCount"));
                stats.put("active", rs.getInt("ActiveCount"));
                stats.put("ended", rs.getInt("EndedCount"));
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi khi thống kê phiên đấu giá", e);
        }
        return stats;
    }

    // Admin chốt sớm một phiên đấu giá đang diễn ra
    public boolean forceCloseAuction(int auctionId) {
        String updateEndTimeSql = """
            UPDATE dbo.Auctions
            SET EndTime = SYSDATETIME()
            WHERE AuctionId = ?
              AND AuctionStatus = N'Active'
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(updateEndTimeSql)) {
            ps.setInt(1, auctionId);
            int affected = ps.executeUpdate();
            if (affected > 0) {
                // Gọi hàm chốt tự động để tạo đơn hàng cho người dẫn đầu & chuyển 10% cọc cho Seller
                settleExpiredAuctions();
                return true;
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi khi chốt phiên đấu giá #" + auctionId, e);
        }
        return false;
    }
}