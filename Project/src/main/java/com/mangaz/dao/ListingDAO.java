
package com.mangaz.dao;

import com.mangaz.model.Listing;
import com.mangaz.model.ProductAttribute;
import com.mangaz.util.DBConnection;

import java.sql.*;
import java.util.*;
import java.util.concurrent.ThreadLocalRandom;

public class ListingDAO {
    private static final String LISTING_ATTR_TABLE = "dbo.ListingAttributeValues";
    private static final String LISTING_ATTR_VALUE_COL = "ValueText";
    public List<Listing> searchByTitle(String keyword) throws SQLException {
        return searchByTitle(keyword, "All");
    }

    public List<Listing> searchByTitle(
            String keyword, String type) throws SQLException {

        List<Listing> listings = new ArrayList<>();

        String trimmedKeyword = keyword == null ? "" : keyword.trim();

        StringBuilder sql = new StringBuilder("""
                SELECT
                    l.ListingId,
                    l.ListingCode,
                    l.SellerId,
                    l.ProductTypeId,
                    l.Title,
                    l.Description,
                    l.ShortDescription,
                    l.Price,
                    l.OriginalPrice,
                    l.Quantity,
                    l.ListingType,
                    l.Status,
                    l.CreatedAt,
                    l.UpdatedAt,
                    pt.ProductTypeName,
                    (
                        SELECT TOP 1 li.ImageUrl
                        FROM dbo.ListingImages li
                        WHERE li.ListingId = l.ListingId
                        ORDER BY li.IsPrimary DESC, li.DisplayOrder ASC
                    ) AS ImageUrl
                FROM dbo.Listings l
                JOIN dbo.ProductType pt
                    ON l.ProductTypeId = pt.ProductTypeId
                WHERE l.Status = 'Active'
                    AND l.Title LIKE ?
                """);

        if ("Auction".equals(type)) {
            sql.append(" AND l.ListingType = 'Auction' ");
        } else if ("Sale".equals(type)) {
            sql.append(" AND l.ListingType = 'Sale' ");
        }

        sql.append("""
                ORDER BY
                    CASE
                        WHEN l.Title = ? THEN 0
                        WHEN l.Title LIKE ? THEN 1
                        ELSE 2
                    END,
                    l.CreatedAt DESC
                """);

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement =
                     connection.prepareStatement(sql.toString())) {

            statement.setString(1, "%" + trimmedKeyword + "%");
            statement.setString(2, trimmedKeyword);
            statement.setString(3, trimmedKeyword + "%");

            try (ResultSet rs = statement.executeQuery()) {
                while (rs.next()) {
                    listings.add(mapListing(rs));
                }
            }
        }

        return listings;
    }

    private Listing mapListing(ResultSet rs) throws SQLException {
        Listing listing = new Listing();

        listing.setListingId(rs.getInt("ListingId"));
        listing.setListingCode(rs.getString("ListingCode"));
        listing.setSellerId(rs.getInt("SellerId"));
        listing.setProductTypeId(rs.getInt("ProductTypeId"));

        listing.setTitle(rs.getString("Title"));
        listing.setDescription(rs.getString("Description"));
        listing.setShortDescription(rs.getString("ShortDescription"));

        listing.setPrice(rs.getBigDecimal("Price"));
        listing.setOriginalPrice(rs.getBigDecimal("OriginalPrice"));
        listing.setQuantity(rs.getInt("Quantity"));

        listing.setListingType(rs.getString("ListingType"));
        listing.setStatus(rs.getString("Status"));

        if (rs.getTimestamp("CreatedAt") != null) {
            listing.setCreatedAt(
                    rs.getTimestamp("CreatedAt").toLocalDateTime()
            );
        }

        if (rs.getTimestamp("UpdatedAt") != null) {
            listing.setUpdatedAt(
                    rs.getTimestamp("UpdatedAt").toLocalDateTime()
            );
        }

        listing.setProductTypeName(rs.getString("ProductTypeName"));
        listing.setImageUrl(rs.getString("ImageUrl"));

        return listing;
    }

    public Map<String, Integer> getSearchCounts(String keyword)
            throws SQLException {

        Map<String, Integer> counts = new LinkedHashMap<>();

        String sql = """
                
                    SELECT
                                        COUNT(*) AS AllCount,
                                        COALESCE(SUM(
                                            CASE WHEN ListingType = 'Auction'
                                                 THEN 1 ELSE 0 END
                                        ), 0) AS AuctionCount,
                                        COALESCE(SUM(
                                            CASE WHEN ListingType = 'Sale'
                                                 THEN 1 ELSE 0 END
                                        ), 0) AS SaleCount
                                    FROM dbo.Listings
                                    WHERE Status = 'Active'
                                        AND Title LIKE ?
                """;

        String trimmedKeyword = keyword == null ? "" : keyword.trim();

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setString(1, "%" + trimmedKeyword + "%");

            try (ResultSet rs = statement.executeQuery()) {
                if (rs.next()) {
                    counts.put("All", rs.getInt("AllCount"));
                    counts.put("Auction", rs.getInt("AuctionCount"));
                    counts.put("Sale", rs.getInt("SaleCount"));
                }
            }
        }

        return counts;
    }

    public List<Listing> getLatestListings() throws SQLException {
        return getHomeListings("latest");
    }

    public List<Listing> getListingsBySellerId(int sellerId) {
        List<Listing> listings = new ArrayList<>();

        String sql = """
                SELECT
                    l.ListingId,
                    l.ListingCode,
                    l.Title,
                    l.Price,
                    l.Quantity,
                    l.Status,
                    l.ListingType,
                    l.CreatedAt,
                    l.UpdatedAt,
                    (
                        SELECT TOP 1 li.ImageUrl
                        FROM ListingImages li
                        WHERE li.ListingId = l.ListingId
                        ORDER BY li.IsPrimary DESC
                    ) AS ImageUrl
                FROM Listings l
                WHERE l.SellerId = ?
                ORDER BY l.CreatedAt DESC
                """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, sellerId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Listing listing = new Listing();

                    listing.setListingId(rs.getInt("ListingId"));
                    listing.setListingCode(rs.getString("ListingCode"));
                    listing.setTitle(rs.getString("Title"));
                    listing.setPrice(rs.getBigDecimal("Price"));
                    listing.setQuantity(rs.getInt("Quantity"));
                    listing.setStatus(rs.getString("Status"));
                    listing.setListingType(rs.getString("ListingType"));
                    listing.setImageUrl(rs.getString("ImageUrl"));

                    Timestamp createdAt = rs.getTimestamp("CreatedAt");
                    if (createdAt != null) {
                        listing.setCreatedAt(createdAt.toLocalDateTime());
                    }

                    Timestamp updatedAt = rs.getTimestamp("UpdatedAt");
                    if (updatedAt != null) {
                        listing.setUpdatedAt(updatedAt.toLocalDateTime());
                    }

                    listings.add(listing);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return listings;
    }
    public List<Listing> getHomeListings(String tab) throws SQLException {
        List<Listing> listings = new ArrayList<>();
        String mode = (tab == null) ? "latest" : tab.trim().toLowerCase();

        StringBuilder sql = new StringBuilder("""
            SELECT TOP 8
                l.ListingId,
                l.ListingCode,
                l.SellerId,
                l.ProductTypeId,
                l.Title,
                l.Description,
                l.ShortDescription,
                l.Price,
                l.OriginalPrice,
                l.Quantity,
                l.ListingType,
                l.Status,
                l.CreatedAt,
                l.UpdatedAt,
                pt.ProductTypeName,
                (
                    SELECT TOP 1 li.ImageUrl
                    FROM dbo.ListingImages li
                    WHERE li.ListingId = l.ListingId
                    ORDER BY li.IsPrimary DESC, li.DisplayOrder ASC
                ) AS ImageUrl
            FROM dbo.Listings l
            JOIN dbo.ProductType pt
                ON l.ProductTypeId = pt.ProductTypeId
            """);

        if ("best-rated".equals(mode)) {
            sql.append("""
                LEFT JOIN (
                    SELECT ListingId,
                           COUNT(*) AS TotalComments,
                           SUM(CASE WHEN UPPER(LTRIM(RTRIM(Sentiment))) IN ('POSITIVE', 'POS') THEN 1 ELSE 0 END) AS PositiveCount,
                           SUM(CASE WHEN UPPER(LTRIM(RTRIM(Sentiment))) IN ('NEGATIVE', 'NEG') THEN 1 ELSE 0 END) AS NegativeCount
                    FROM dbo.ListingComments
                    GROUP BY ListingId
                ) cs ON cs.ListingId = l.ListingId
                WHERE l.Status = 'Active'
                ORDER BY
                    CASE WHEN COALESCE(cs.PositiveCount, 0) > COALESCE(cs.NegativeCount, 0) THEN 0 ELSE 1 END ASC,
                    (COALESCE(cs.PositiveCount, 0) - COALESCE(cs.NegativeCount, 0)) DESC,
                    CASE WHEN COALESCE(cs.TotalComments, 0) > 0
                         THEN CAST(cs.PositiveCount AS FLOAT) / cs.TotalComments
                         ELSE 0 END DESC,
                    l.CreatedAt DESC,
                    l.ListingId DESC
                """);
        } else if ("on-sale".equals(mode)) {
            sql.append("""
                WHERE l.Status = 'Active'
                  AND l.OriginalPrice IS NOT NULL
                  AND l.Price IS NOT NULL
                  AND l.OriginalPrice > l.Price
                ORDER BY
                    ((l.OriginalPrice - l.Price) / NULLIF(l.OriginalPrice, 0)) DESC,
                    l.CreatedAt DESC,
                    l.ListingId DESC
                """);
        } else {
            sql.append("""
                WHERE l.Status = 'Active'
                ORDER BY l.CreatedAt DESC, l.ListingId DESC
                """);
        }

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql.toString());
             ResultSet rs = statement.executeQuery()) {

            while (rs.next()) {
                listings.add(mapListing(rs));
            }
        }

        return listings;
    }
    public List<Listing> searchListings(
            String keyword,
            String type,
            Integer tagId,
            String condition,
            String priceRange,
            String publisher,
            String sort) throws SQLException {

        List<Listing> listings = new ArrayList<>();
        List<Object> params = new ArrayList<>();

        String trimmedKeyword = keyword == null ? "" : keyword.trim();
        String sortMode = sort == null ? "popular" : sort.trim().toLowerCase();

        StringBuilder sql = new StringBuilder("""
            SELECT
                l.ListingId,
                l.ListingCode,
                l.SellerId,
                l.ProductTypeId,
                l.Title,
                l.Description,
                l.ShortDescription,
                l.Price,
                l.OriginalPrice,
                l.Quantity,
                l.ListingType,
                l.Status,
                l.CreatedAt,
                l.UpdatedAt,
                pt.ProductTypeName,
                (
                    SELECT TOP 1 li.ImageUrl
                    FROM dbo.ListingImages li
                    WHERE li.ListingId = l.ListingId
                    ORDER BY li.IsPrimary DESC, li.DisplayOrder ASC
                ) AS ImageUrl
            FROM dbo.Listings l
            JOIN dbo.ProductType pt
                ON l.ProductTypeId = pt.ProductTypeId
            """);

        if ("best-rated".equals(sortMode)) {
            sql.append("""
                LEFT JOIN (
                    SELECT ListingId,
                           COUNT(*) AS TotalComments,
                           SUM(CASE WHEN UPPER(LTRIM(RTRIM(Sentiment))) IN ('POSITIVE', 'POS') THEN 1 ELSE 0 END) AS PositiveCount,
                           SUM(CASE WHEN UPPER(LTRIM(RTRIM(Sentiment))) IN ('NEGATIVE', 'NEG') THEN 1 ELSE 0 END) AS NegativeCount
                    FROM dbo.ListingComments
                    GROUP BY ListingId
                ) cs ON cs.ListingId = l.ListingId
                """);
        }

        sql.append(" WHERE l.Status = 'Active' ");

        appendFilterClauses(sql, params, trimmedKeyword, type, tagId, condition, priceRange, publisher);

        switch (sortMode) {
            case "newest" -> sql.append(" ORDER BY l.CreatedAt DESC, l.ListingId DESC ");
            case "price-asc" -> sql.append(" ORDER BY l.Price ASC, l.CreatedAt DESC ");
            case "price-desc" -> sql.append(" ORDER BY l.Price DESC, l.CreatedAt DESC ");
            case "best-rated" -> sql.append("""
                ORDER BY
                    (COALESCE(cs.PositiveCount, 0) - COALESCE(cs.NegativeCount, 0)) DESC,
                    CASE WHEN COALESCE(cs.TotalComments, 0) > 0
                         THEN CAST(cs.PositiveCount AS FLOAT) / cs.TotalComments
                         ELSE 0 END DESC,
                    l.CreatedAt DESC
                """);
            default -> {
                sql.append("""
                    ORDER BY
                        CASE
                            WHEN ? <> '' AND l.Title = ? THEN 0
                            WHEN ? <> '' AND l.Title LIKE ? THEN 1
                            ELSE 2
                        END,
                        l.CreatedAt DESC,
                        l.ListingId DESC
                    """);
                params.add(trimmedKeyword);
                params.add(trimmedKeyword);
                params.add(trimmedKeyword);
                params.add(trimmedKeyword + "%");
            }
        }

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                statement.setObject(i + 1, params.get(i));
            }

            try (ResultSet rs = statement.executeQuery()) {
                while (rs.next()) {
                    listings.add(mapListing(rs));
                }
            }
        }

        return listings;
    }

    public Map<String, Integer> getSearchCounts(
            String keyword,
            Integer tagId,
            String condition,
            String priceRange,
            String publisher) throws SQLException {

        Map<String, Integer> counts = new LinkedHashMap<>();
        List<Object> params = new ArrayList<>();
        String trimmedKeyword = keyword == null ? "" : keyword.trim();

        StringBuilder sql = new StringBuilder("""
            SELECT
                COUNT(*) AS AllCount,
                COALESCE(SUM(CASE WHEN l.ListingType = 'Auction' THEN 1 ELSE 0 END), 0) AS AuctionCount,
                COALESCE(SUM(CASE WHEN l.ListingType = 'Sale' THEN 1 ELSE 0 END), 0) AS SaleCount
            FROM dbo.Listings l
            WHERE l.Status = 'Active'
            """);

        // Truyền "All" cho type để đếm đủ cả 3 tab theo bộ lọc hiện hành
        appendFilterClauses(sql, params, trimmedKeyword, "All", tagId, condition, priceRange, publisher);

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                statement.setObject(i + 1, params.get(i));
            }

            try (ResultSet rs = statement.executeQuery()) {
                if (rs.next()) {
                    counts.put("All", rs.getInt("AllCount"));
                    counts.put("Auction", rs.getInt("AuctionCount"));
                    counts.put("Sale", rs.getInt("SaleCount"));
                }
            }
        }

        return counts;
    }

    private void appendFilterClauses(
            StringBuilder sql,
            List<Object> params,
            String trimmedKeyword,
            String type,
            Integer tagId,
            String condition,
            String priceRange,
            String publisher) {

        if (!trimmedKeyword.isEmpty()) {
            sql.append(" AND l.Title LIKE ? ");
            params.add("%" + trimmedKeyword + "%");
        }

        if ("Auction".equals(type)) {
            sql.append(" AND l.ListingType = 'Auction' ");
        } else if ("Sale".equals(type)) {
            sql.append(" AND l.ListingType = 'Sale' ");
        }

        if (tagId != null && tagId > 0) {
            sql.append("""
                 AND EXISTS (
                    SELECT 1
                    FROM dbo.ListingTags lt
                    WHERE lt.ListingId = l.ListingId
                      AND lt.TagId = ?
                 )
                """);
            params.add(tagId);
        }

        if (condition != null && !condition.isBlank()) {
            sql.append(" AND EXISTS ( ")
                    .append(" SELECT 1 FROM ").append(LISTING_ATTR_TABLE).append(" lav ")
                    .append(" JOIN dbo.AttributeDefinitions ad ON lav.AttributeId = ad.AttributeId ")
                    .append(" WHERE lav.ListingId = l.ListingId ")
                    .append("   AND ad.AttributeName LIKE N'%Tình trạng%' ")
                    .append("   AND LTRIM(RTRIM(lav.").append(LISTING_ATTR_VALUE_COL).append(")) = ? ")
                    .append(" ) ");
            params.add(condition.trim());
        }

        if (publisher != null && !publisher.isBlank()) {
            sql.append(" AND EXISTS ( ")
                    .append(" SELECT 1 FROM ").append(LISTING_ATTR_TABLE).append(" lav ")
                    .append(" JOIN dbo.AttributeDefinitions ad ON lav.AttributeId = ad.AttributeId ")
                    .append(" WHERE lav.ListingId = l.ListingId ")
                    .append("   AND ad.AttributeName LIKE N'%Nhà xuất bản%' ")
                    .append("   AND LTRIM(RTRIM(lav.").append(LISTING_ATTR_VALUE_COL).append(")) = ? ")
                    .append(" ) ");
            params.add(publisher.trim());
        }

        if (priceRange != null && !priceRange.isBlank()) {
            switch (priceRange.trim().toLowerCase()) {
                case "under-50k" -> sql.append(" AND l.Price < 50000 ");
                case "50k-100k" -> sql.append(" AND l.Price >= 50000 AND l.Price <= 100000 ");
                case "100k-300k" -> sql.append(" AND l.Price > 100000 AND l.Price <= 300000 ");
                case "over-300k" -> sql.append(" AND l.Price > 300000 ");
            }
        }
    }

    public List<String> getDistinctAttributeValues(String attributeNamePattern) throws SQLException {
        List<String> values = new ArrayList<>();
        String sql = "SELECT DISTINCT LTRIM(RTRIM(lav." + LISTING_ATTR_VALUE_COL + ")) AS AttrVal "
                + "FROM " + LISTING_ATTR_TABLE + " lav "
                + "JOIN dbo.AttributeDefinitions ad ON lav.AttributeId = ad.AttributeId "
                + "JOIN dbo.Listings l ON lav.ListingId = l.ListingId "
                + "WHERE l.Status = 'Active' "
                + "  AND ad.AttributeName LIKE ? "
                + "  AND lav." + LISTING_ATTR_VALUE_COL + " IS NOT NULL "
                + "  AND LTRIM(RTRIM(lav." + LISTING_ATTR_VALUE_COL + ")) <> N'' "
                + "ORDER BY AttrVal ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, attributeNamePattern);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    values.add(rs.getString("AttrVal"));
                }
            }
        }
        return values;
    }

    public void populateListingConditions(List<Listing> listings) throws SQLException {
        if (listings == null || listings.isEmpty()) {
            return;
        }
        StringBuilder placeholders = new StringBuilder();
        for (int i = 0; i < listings.size(); i++) {
            if (i > 0) placeholders.append(", ");
            placeholders.append("?");
        }

        String sql = "SELECT lav.ListingId, LTRIM(RTRIM(lav." + LISTING_ATTR_VALUE_COL + ")) AS ConditionVal "
                + "FROM " + LISTING_ATTR_TABLE + " lav "
                + "JOIN dbo.AttributeDefinitions ad ON lav.AttributeId = ad.AttributeId "
                + "WHERE ad.AttributeName LIKE N'%Tình trạng%' "
                + "  AND lav.ListingId IN (" + placeholders + ")";

        Map<Integer, String> conditionMap = new LinkedHashMap<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < listings.size(); i++) {
                ps.setInt(i + 1, listings.get(i).getListingId());
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    conditionMap.put(rs.getInt("ListingId"), rs.getString("ConditionVal"));
                }
            }
        }

        for (Listing item : listings) {
            String cond = conditionMap.get(item.getListingId());
            if (cond != null && !cond.isBlank()) {
                item.setCondition(cond);
            }
        }
    }


    public int createListing(Listing listing,
                             Map<Integer, String> attributeValues)
            throws SQLException {

        return createListing(listing, attributeValues, null);
    }

    public int createListing(Listing listing,
                             Map<Integer, String> attributeValues,
                             String imageUrl)
            throws SQLException {

        String listingCode = "MGZ"
                + System.currentTimeMillis()
                + ThreadLocalRandom.current().nextInt(1000, 10000);

        String insertListingSQL = """
        INSERT INTO dbo.Listings
        (
            ListingCode, SellerId, ProductTypeId, Title,
            ShortDescription, Description, Price, OriginalPrice,
            Quantity, ListingType, Status
        )
        OUTPUT INSERTED.ListingId
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'Pending')
        """;

        String getAttributesSQL = """
        SELECT ad.AttributeId, pta.IsRequired
        FROM dbo.ProductTypeAttributes pta
        JOIN dbo.AttributeDefinitions ad
            ON pta.AttributeId = ad.AttributeId
        WHERE pta.ProductTypeId = ?
            AND ad.IsActive = 1
        """;

        String insertAttributeSQL = """
        INSERT INTO dbo.ListingAttributeValues
            (ListingId, AttributeId, ValueText)
        VALUES (?, ?, ?)
        """;

        String insertImageSQL = """
        INSERT INTO dbo.ListingImages
            (ListingId, ImageUrl, DisplayOrder, IsPrimary)
        VALUES (?, ?, 0, 1)
        """;

        try (Connection conn = DBConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {
                // 1. Lấy danh sách thuộc tính hợp lệ
                Map<Integer, Boolean> validAttributes = new HashMap<>();

                try (PreparedStatement ps =
                             conn.prepareStatement(getAttributesSQL)) {

                    ps.setInt(1, listing.getProductTypeId());

                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            validAttributes.put(
                                    rs.getInt("AttributeId"),
                                    rs.getBoolean("IsRequired")
                            );
                        }
                    }
                }

                if (validAttributes.isEmpty()) {
                    throw new SQLException(
                            "Loại sản phẩm không tồn tại hoặc chưa có thuộc tính."
                    );
                }

                // 2. Kiểm tra thuộc tính bắt buộc
                for (Map.Entry<Integer, Boolean> entry
                        : validAttributes.entrySet()) {

                    int attributeId = entry.getKey();
                    boolean required = entry.getValue();
                    String value = attributeValues.get(attributeId);

                    if (required && (value == null || value.isBlank())) {
                        throw new SQLException(
                                "Thiếu thuộc tính bắt buộc: " + attributeId
                        );
                    }
                }

                // 3. Tạo bài đăng
                int listingId;

                try (PreparedStatement ps =
                             conn.prepareStatement(insertListingSQL)) {

                    ps.setString(1, listingCode);
                    ps.setInt(2, listing.getSellerId());
                    ps.setInt(3, listing.getProductTypeId());
                    ps.setString(4, listing.getTitle());
                    ps.setString(5, listing.getShortDescription());
                    ps.setString(6, listing.getDescription());

                    if (listing.getPrice() != null) {
                        ps.setBigDecimal(7, listing.getPrice());
                    } else {
                        ps.setNull(7, Types.DECIMAL);
                    }

                    if (listing.getOriginalPrice() != null) {
                        ps.setBigDecimal(8, listing.getOriginalPrice());
                    } else {
                        ps.setNull(8, Types.DECIMAL);
                    }

                    ps.setInt(9, listing.getQuantity());
                    ps.setString(10, listing.getListingType());

                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            throw new SQLException("Không thể tạo bài đăng.");
                        }

                        listingId = rs.getInt("ListingId");
                    }
                }

                // 4. Lưu thuộc tính bài đăng
                try (PreparedStatement ps =
                             conn.prepareStatement(insertAttributeSQL)) {

                    for (Map.Entry<Integer, String> entry
                            : attributeValues.entrySet()) {

                        int attributeId = entry.getKey();
                        String value = entry.getValue();

                        if (!validAttributes.containsKey(attributeId)) {
                            throw new SQLException(
                                    "Thuộc tính không hợp lệ: " + attributeId
                            );
                        }

                        if (value != null && !value.isBlank()) {
                            ps.setInt(1, listingId);
                            ps.setInt(2, attributeId);
                            ps.setString(3, value.trim());
                            ps.addBatch();
                        }
                    }

                    ps.executeBatch();
                }

                // 5. Lưu ảnh đại diện
                if (imageUrl != null && !imageUrl.isBlank()) {
                    try (PreparedStatement ps =
                                 conn.prepareStatement(insertImageSQL)) {

                        ps.setInt(1, listingId);
                        ps.setString(2, imageUrl);
                        ps.executeUpdate();
                    }
                }

                conn.commit();

                return listingId;

            } catch (Exception e) {
                conn.rollback();

                if (e instanceof SQLException) {
                    throw (SQLException) e;
                }

                throw new SQLException("Lỗi khi tạo bài đăng.", e);

            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public List<Listing> getAdminListings(
            String listingType,
            String status) throws SQLException {

        List<Listing> listings = new ArrayList<>();

        StringBuilder sql = new StringBuilder("""
        SELECT
            l.ListingId,
            l.ListingCode,
            l.SellerId,
            l.ProductTypeId,
            l.Title,
            l.Description,
            l.ShortDescription,
            l.Price,
            l.OriginalPrice,
            l.Quantity,
            l.ListingType,
            l.Status,
            l.CreatedAt,
            l.UpdatedAt,

            u.FullName AS SellerName,
            pt.ProductTypeName,

            CONVERT(VARCHAR(10), l.CreatedAt, 103) AS CreatedAtText,

            (
                SELECT TOP 1 li.ImageUrl
                FROM dbo.ListingImages li
                WHERE li.ListingId = l.ListingId
                ORDER BY li.IsPrimary DESC, li.DisplayOrder ASC
            ) AS ImageUrl

        FROM dbo.Listings l

        JOIN dbo.Users u
            ON l.SellerId = u.Id

        LEFT JOIN dbo.ProductType pt
            ON l.ProductTypeId = pt.ProductTypeId

        WHERE 1 = 1
        """);

        if ("Sale".equals(listingType)) {
            sql.append(" AND l.ListingType = 'Sale' ");
        } else if ("Auction".equals(listingType)) {
            sql.append(" AND l.ListingType = 'Auction' ");
        }

        if ("Pending".equals(status)) {
            sql.append(" AND l.Status = 'Pending' ");
        }

        sql.append("""
        ORDER BY l.CreatedAt DESC, l.ListingId DESC
        """);

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString());
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Listing listing = new Listing();

                listing.setListingId(rs.getInt("ListingId"));
                listing.setListingCode(rs.getString("ListingCode"));
                listing.setSellerId(rs.getInt("SellerId"));
                listing.setProductTypeId(rs.getInt("ProductTypeId"));

                listing.setTitle(rs.getString("Title"));
                listing.setDescription(rs.getString("Description"));
                listing.setShortDescription(rs.getString("ShortDescription"));

                listing.setPrice(rs.getBigDecimal("Price"));
                listing.setOriginalPrice(rs.getBigDecimal("OriginalPrice"));
                listing.setQuantity(rs.getInt("Quantity"));

                listing.setListingType(rs.getString("ListingType"));
                listing.setStatus(rs.getString("Status"));

                Timestamp createdAt = rs.getTimestamp("CreatedAt");
                if (createdAt != null) {
                    listing.setCreatedAt(createdAt.toLocalDateTime());
                }

                Timestamp updatedAt = rs.getTimestamp("UpdatedAt");
                if (updatedAt != null) {
                    listing.setUpdatedAt(updatedAt.toLocalDateTime());
                }

                listing.setSellerName(rs.getString("SellerName"));
                listing.setProductTypeName(rs.getString("ProductTypeName"));
                listing.setCreatedAtText(rs.getString("CreatedAtText"));
                listing.setImageUrl(rs.getString("ImageUrl"));

                listings.add(listing);
            }

            // Lấy toàn bộ thuộc tính động của các bài đăng
            populateAdminListingAttributes(conn, listings);
        }

        return listings;
    }


    /**
     * Lấy thuộc tính động theo từng bài đăng.
     * Sử dụng ProductTypeAttributes để xác định thuộc tính
     * và ListingAttributeValues để lấy giá trị thực tế.
     */
    private void populateAdminListingAttributes(
            Connection conn,
            List<Listing> listings) throws SQLException {

        if (listings == null || listings.isEmpty()) {
            return;
        }

        StringBuilder placeholders = new StringBuilder();

        for (int i = 0; i < listings.size(); i++) {
            if (i > 0) {
                placeholders.append(", ");
            }
            placeholders.append("?");
        }

        String sql = """
        SELECT
            l.ListingId,
            ad.AttributeId,
            ad.AttributeName,
            ad.DataType,
            ad.Unit,
            ad.Description,
            pta.IsRequired,
            lav.ValueText

        FROM dbo.Listings l

        JOIN dbo.ProductTypeAttributes pta
            ON l.ProductTypeId = pta.ProductTypeId

        JOIN dbo.AttributeDefinitions ad
            ON pta.AttributeId = ad.AttributeId

        LEFT JOIN dbo.ListingAttributeValues lav
            ON lav.ListingId = l.ListingId
            AND lav.AttributeId = ad.AttributeId

        WHERE l.ListingId IN (
        """ + placeholders + """
        )
        AND ad.IsActive = 1

        ORDER BY
            l.ListingId,
            pta.DisplayOrder,
            ad.AttributeId
        """;

        Map<Integer, Listing> listingMap = new HashMap<>();

        for (Listing listing : listings) {
            listingMap.put(listing.getListingId(), listing);
        }

        try (PreparedStatement ps = conn.prepareStatement(sql)) {

            for (int i = 0; i < listings.size(); i++) {
                ps.setInt(i + 1, listings.get(i).getListingId());
            }

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    int listingId = rs.getInt("ListingId");

                    Listing listing = listingMap.get(listingId);

                    if (listing == null) {
                        continue;
                    }

                    ProductAttribute attribute = new ProductAttribute();

                    attribute.setAttributeId(rs.getInt("AttributeId"));
                    attribute.setAttributeName(rs.getString("AttributeName"));
                    attribute.setDataType(rs.getString("DataType"));
                    attribute.setUnit(rs.getString("Unit"));
                    attribute.setDescription(rs.getString("Description"));
                    attribute.setRequired(rs.getBoolean("IsRequired"));
                    attribute.setValueText(rs.getString("ValueText"));

                    listing.getProductAttributes().add(attribute);

                    // Lấy tình trạng tổng thể nếu thuộc tính này tồn tại
                    if ("Tình trạng tổng thể".equalsIgnoreCase(
                            attribute.getAttributeName().trim())) {

                        listing.setCondition(attribute.getValueText());
                    }
                }
            }
        }
    }
    public boolean rejectListing(int listingId) throws SQLException {

        String sql = """
        UPDATE dbo.Listings
        SET Status = 'Rejected',
            UpdatedAt = GETDATE()
        WHERE ListingId = ?
          AND Status = 'Pending'
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, listingId);

            return ps.executeUpdate() == 1;
        }
    }
    public Map<String, Integer> getAdminListingStats()
            throws SQLException {

        Map<String, Integer> stats = new LinkedHashMap<>();

        String sql = """
        SELECT
            COUNT(CASE
                WHEN ListingType = 'Sale' THEN 1
            END) AS TotalSaleListings,

            COUNT(CASE
                WHEN ListingType = 'Auction' THEN 1
            END) AS TotalAuctionListings,

            COUNT(CASE
                WHEN Status = 'Pending' THEN 1
            END) AS TotalNeedsApproval

        FROM dbo.Listings
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                stats.put("totalSaleListings",
                        rs.getInt("TotalSaleListings"));

                stats.put("totalAuctionListings",
                        rs.getInt("TotalAuctionListings"));

                stats.put("totalNeedsApproval",
                        rs.getInt("TotalNeedsApproval"));
            }
        }

        return stats;
    }
    public boolean approveListing(int listingId) throws SQLException {

        String sql = """
        UPDATE dbo.Listings
        SET Status = 'Active',
            UpdatedAt = GETDATE()
        WHERE ListingId = ?
          AND Status = 'Pending'
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, listingId);

            return ps.executeUpdate() == 1;
        }
    }
}
