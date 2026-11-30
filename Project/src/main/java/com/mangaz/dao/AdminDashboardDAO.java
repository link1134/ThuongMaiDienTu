package com.mangaz.dao;

import com.mangaz.util.DBConnection;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class AdminDashboardDAO {

    public Map<String, Object> getDashboardData(LocalDate startDate, LocalDate endDate)
            throws SQLException {

        Map<String, Object> result = new LinkedHashMap<>();
        boolean hasDateFilter = (startDate != null && endDate != null);

        try (Connection conn = DBConnection.getConnection()) {

            // 1. Thống kê số lượng đơn hàng theo từng trạng thái toàn sàn
            StringBuilder orderCountSql = new StringBuilder(
                    "SELECT " +
                            "COUNT(*) AS TotalOrders, " +
                            "COUNT(CASE WHEN Status = N'Completed' THEN 1 END) AS CompletedOrders, " +
                            "COUNT(CASE WHEN Status = N'Shipping' THEN 1 END) AS ShippingOrders, " +
                            "COUNT(CASE WHEN Status = N'Processing' THEN 1 END) AS ProcessingOrders, " +
                            "COUNT(CASE WHEN Status = N'Pending' THEN 1 END) AS PendingOrders, " +
                            "COUNT(CASE WHEN Status = N'Cancelled' THEN 1 END) AS CancelledOrders " +
                            "FROM dbo.Orders WHERE 1=1 "
            );
            if (hasDateFilter) {
                orderCountSql.append("AND CreatedAt >= ? AND CreatedAt < DATEADD(DAY, 1, ?) ");
            }

            Map<String, Integer> statuses = new LinkedHashMap<>();
            try (PreparedStatement ps = conn.prepareStatement(orderCountSql.toString())) {
                if (hasDateFilter) {
                    ps.setDate(1, Date.valueOf(startDate));
                    ps.setDate(2, Date.valueOf(endDate));
                }
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        result.put("totalOrders", rs.getInt("TotalOrders"));
                        result.put("completedOrders", rs.getInt("CompletedOrders"));
                        result.put("processingOrders", rs.getInt("ProcessingOrders"));

                        statuses.put("Completed", rs.getInt("CompletedOrders"));
                        statuses.put("Shipping", rs.getInt("ShippingOrders"));
                        statuses.put("Processing", rs.getInt("ProcessingOrders"));
                        statuses.put("Pending", rs.getInt("PendingOrders"));
                        statuses.put("Cancelled", rs.getInt("CancelledOrders"));
                    }
                }
            }
            result.put("statuses", statuses);

            // 2. Thống kê doanh thu (tách Bán thẳng vs Đấu giá cho các đơn Completed)
            StringBuilder revenueSql = new StringBuilder(
                    "SELECT " +
                            "COALESCE(SUM(od.Quantity * od.Price), 0) AS TotalRevenue, " +
                            "COALESCE(SUM(CASE WHEN l.ListingType = 'Sale' THEN od.Quantity * od.Price ELSE 0 END), 0) AS SaleRevenue, " +
                            "COALESCE(SUM(CASE WHEN l.ListingType = 'Auction' THEN od.Quantity * od.Price ELSE 0 END), 0) AS AuctionRevenue " +
                            "FROM dbo.Orders o " +
                            "INNER JOIN dbo.OrderDetails od ON od.OrderId = o.OrderId " +
                            "INNER JOIN dbo.Listings l ON l.ListingId = od.ListingId " +
                            "WHERE o.Status = N'Completed' "
            );
            if (hasDateFilter) {
                revenueSql.append("AND o.CreatedAt >= ? AND o.CreatedAt < DATEADD(DAY, 1, ?) ");
            }

            try (PreparedStatement ps = conn.prepareStatement(revenueSql.toString())) {
                if (hasDateFilter) {
                    ps.setDate(1, Date.valueOf(startDate));
                    ps.setDate(2, Date.valueOf(endDate));
                }
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        result.put("totalRevenue", defaultZero(rs.getBigDecimal("TotalRevenue")));
                        result.put("saleRevenue", defaultZero(rs.getBigDecimal("SaleRevenue")));
                        result.put("auctionRevenue", defaultZero(rs.getBigDecimal("AuctionRevenue")));
                    }
                }
            }

            // 3. Thống kê Người dùng, Người bán & Bài đăng
            String platformSql =
                    "SELECT " +
                            "(SELECT COUNT(*) FROM dbo.Users WHERE Role = N'User' AND Enabled = 1) AS ActiveUsers, " +
                            "(SELECT COUNT(*) FROM dbo.SellerProfiles WHERE Status = N'Approved') AS ApprovedSellers, " +
                            "(SELECT COUNT(*) FROM dbo.Listings WHERE Status = 'Active') AS ActiveListings, " +
                            "(SELECT COUNT(*) FROM dbo.Listings WHERE Status = 'Pending') AS PendingListings";

            try (PreparedStatement ps = conn.prepareStatement(platformSql);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    result.put("activeUsers", rs.getInt("ActiveUsers"));
                    result.put("approvedSellers", rs.getInt("ApprovedSellers"));
                    result.put("activeListings", rs.getInt("ActiveListings"));
                    result.put("pendingListings", rs.getInt("PendingListings"));
                }
            }

            // 4. Chuỗi dữ liệu biểu đồ cột doanh thu theo thời gian
            boolean groupByDay = hasDateFilter
                    && ChronoUnit.DAYS.between(startDate, endDate) <= 31;

            String bucketExpr = groupByDay
                    ? "CONVERT(CHAR(10), o.CreatedAt, 120)" // yyyy-MM-dd
                    : "CONVERT(CHAR(7), o.CreatedAt, 120)"; // yyyy-MM

            StringBuilder seriesSql = new StringBuilder(
                    "SELECT TOP 8 " +
                            bucketExpr + " AS BucketKey, " +
                            "COALESCE(SUM(CASE WHEN l.ListingType = 'Sale' THEN od.Quantity * od.Price ELSE 0 END), 0) AS SaleRev, " +
                            "COALESCE(SUM(CASE WHEN l.ListingType = 'Auction' THEN od.Quantity * od.Price ELSE 0 END), 0) AS AuctionRev " +
                            "FROM dbo.Orders o " +
                            "INNER JOIN dbo.OrderDetails od ON od.OrderId = o.OrderId " +
                            "INNER JOIN dbo.Listings l ON l.ListingId = od.ListingId " +
                            "WHERE o.Status = N'Completed' "
            );
            if (hasDateFilter) {
                seriesSql.append("AND o.CreatedAt >= ? AND o.CreatedAt < DATEADD(DAY, 1, ?) ");
            }
            seriesSql.append("GROUP BY ").append(bucketExpr).append(" ORDER BY BucketKey DESC");

            List<Object> revenueSeries = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement(seriesSql.toString())) {
                if (hasDateFilter) {
                    ps.setDate(1, Date.valueOf(startDate));
                    ps.setDate(2, Date.valueOf(endDate));
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        String rawKey = rs.getString("BucketKey"); // yyyy-MM-dd hoặc yyyy-MM
                        String label = formatBucketLabel(rawKey, groupByDay);

                        Map<String, Object> point = new LinkedHashMap<>();
                        point.put("label", label);
                        point.put("saleRevenue", defaultZero(rs.getBigDecimal("SaleRev")));
                        point.put("auctionRevenue", defaultZero(rs.getBigDecimal("AuctionRev")));
                        revenueSeries.add(point);
                    }
                }
            }
            Collections.reverse(revenueSeries);
            result.put("revenueSeries", revenueSeries);

            // 5. Top 5 Người bán doanh thu cao nhất trong kỳ
            StringBuilder topSellersSql = new StringBuilder(
                    "SELECT TOP 5 " +
                            "u.Id AS SellerId, " +
                            "COALESCE(u.FullName, u.Username) AS SellerName, " +
                            "u.Email, " +
                            "COUNT(DISTINCT o.OrderId) AS OrderCount, " +
                            "COALESCE(SUM(od.Quantity * od.Price), 0) AS Revenue " +
                            "FROM dbo.Orders o " +
                            "INNER JOIN dbo.OrderDetails od ON od.OrderId = o.OrderId " +
                            "INNER JOIN dbo.Listings l ON l.ListingId = od.ListingId " +
                            "INNER JOIN dbo.Users u ON u.Id = l.SellerId " +
                            "WHERE o.Status = N'Completed' "
            );
            if (hasDateFilter) {
                topSellersSql.append("AND o.CreatedAt >= ? AND o.CreatedAt < DATEADD(DAY, 1, ?) ");
            }
            topSellersSql.append(
                    "GROUP BY u.Id, u.FullName, u.Username, u.Email " +
                            "ORDER BY Revenue DESC"
            );

            List<Object> topSellers = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement(topSellersSql.toString())) {
                if (hasDateFilter) {
                    ps.setDate(1, Date.valueOf(startDate));
                    ps.setDate(2, Date.valueOf(endDate));
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> seller = new LinkedHashMap<>();
                        seller.put("sellerId", rs.getInt("SellerId"));
                        seller.put("sellerName", rs.getString("SellerName"));
                        seller.put("email", rs.getString("Email"));
                        seller.put("orderCount", rs.getInt("OrderCount"));
                        seller.put("revenue", defaultZero(rs.getBigDecimal("Revenue")));
                        topSellers.add(seller);
                    }
                }
            }
            result.put("topSellers", topSellers);
        }

        return result;
    }

    private BigDecimal defaultZero(BigDecimal value) {
        return value == null ? BigDecimal.ZERO : value;
    }

    private String formatBucketLabel(String rawKey, boolean groupByDay) {
        if (rawKey == null) return "";
        String[] parts = rawKey.trim().split("-");
        if (groupByDay && parts.length == 3) {
            return parts[2] + "/" + parts[1]; // dd/MM
        }
        if (!groupByDay && parts.length >= 2) {
            return "Thg " + parts[1] + "/" + parts[0]; // Thg MM/yyyy
        }
        return rawKey;
    }
}