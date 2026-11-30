
package com.mangaz.dao;

import com.mangaz.model.Listing;
import com.mangaz.util.DBConnection;

import java.sql.*;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.ArrayList;
import java.util.List;

public class ListingDAO {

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
}
