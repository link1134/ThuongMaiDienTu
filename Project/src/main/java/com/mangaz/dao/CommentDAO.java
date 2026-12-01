package com.mangaz.dao;

import com.mangaz.model.Comment;
import com.mangaz.util.DBConnection;
import com.mangaz.util.SentimentClient;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Types;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import com.mangaz.model.Listing;
import java.util.Collections;

public class CommentDAO {
    // Lấy danh sách bình luận (gồm cả cây trả lời) theo ListingId
    public List<Comment> getCommentsByListingId(int listingId, int sellerId) {
        List<Comment> rootComments = new ArrayList<>();
        Map<Integer, Comment> commentMap = new HashMap<>();

        String sql = """
            SELECT c.CommentId, c.ListingId, c.UserId, c.ParentCommentId, c.Content, c.Sentiment, 
                   c.CreatedAt, c.IsEdited, u.FullName, u.Username, u.AvatarUrl
            FROM dbo.ListingComments c
            JOIN dbo.Users u ON c.UserId = u.Id
            WHERE c.ListingId = ?
            ORDER BY c.CreatedAt ASC
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, listingId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Comment comment = new Comment();
                    comment.setCommentId(rs.getInt("CommentId"));
                    comment.setListingId(rs.getInt("ListingId"));
                    comment.setUserId(rs.getInt("UserId"));
                    comment.setEdited(rs.getBoolean("IsEdited"));

                    String sentiment = rs.getString("Sentiment");
                    comment.setSentiment(sentiment != null ? sentiment : "NEUTRAL");

                    int parentId = rs.getInt("ParentCommentId");
                    if (!rs.wasNull()) {
                        comment.setParentCommentId(parentId);
                    }

                    comment.setContent(rs.getString("Content"));
                    comment.setCreatedAt(rs.getTimestamp("CreatedAt"));
                    comment.setUserFullName(rs.getString("FullName"));
                    comment.setUsername(rs.getString("Username"));
                    comment.setUserAvatarUrl(rs.getString("AvatarUrl"));
                    comment.setSeller(comment.getUserId() == sellerId);

                    commentMap.put(comment.getCommentId(), comment);

                    if (comment.getParentCommentId() == null) {
                        rootComments.add(comment);
                    } else {
                        Comment parent = commentMap.get(comment.getParentCommentId());
                        if (parent != null) {
                            parent.getReplies().add(comment);
                        }
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return rootComments;
    }
    // Thêm bình luận hoặc câu trả lời mới
    public boolean addComment(Comment comment) {
        // Gọi Python API để dự đoán cảm xúc
        String sentiment = SentimentClient.analyzeSentiment(comment.getContent());
        comment.setSentiment(sentiment);

        String sql = """
            INSERT INTO dbo.ListingComments (ListingId, UserId, ParentCommentId, Content, Sentiment)
            VALUES (?, ?, ?, ?, ?)
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, comment.getListingId());
            ps.setInt(2, comment.getUserId());

            if (comment.getParentCommentId() != null) {
                ps.setInt(3, comment.getParentCommentId());
            } else {
                ps.setNull(3, Types.INTEGER);
            }

            ps.setString(4, comment.getContent());
            ps.setString(5, comment.getSentiment());

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
    //Phương thức chỉnh sửa bình luận
    public boolean updateComment(int commentId, int userId, String newContent) {
        String newSentiment = SentimentClient.analyzeSentiment(newContent);

        String sql = """
            UPDATE dbo.ListingComments
            SET Content = ?, Sentiment = ?, IsEdited = 1, UpdatedAt = SYSDATETIME()
            WHERE CommentId = ? AND UserId = ?
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, newContent);
            ps.setString(2, newSentiment);
            ps.setInt(3, commentId);
            ps.setInt(4, userId);

            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // phương thức Xóa bình luận
    public boolean deleteComment(int commentId, int userId) {
        String deleteRepliesSql = """
            DELETE FROM dbo.ListingComments 
            WHERE ParentCommentId = ? 
              AND EXISTS (
                  SELECT 1 FROM dbo.ListingComments 
                  WHERE CommentId = ? AND UserId = ?
              )
        """;

        String deleteCommentSql = """
            DELETE FROM dbo.ListingComments 
            WHERE CommentId = ? AND UserId = ?
        """;

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            try (PreparedStatement psReplies = conn.prepareStatement(deleteRepliesSql)) {
                psReplies.setInt(1, commentId);
                psReplies.setInt(2, commentId);
                psReplies.setInt(3, userId);
                psReplies.executeUpdate();
            }

            int rowsAffected;
            try (PreparedStatement psComment = conn.prepareStatement(deleteCommentSql)) {
                psComment.setInt(1, commentId);
                psComment.setInt(2, userId);
                rowsAffected = psComment.executeUpdate();
            }

            conn.commit();
            return rowsAffected > 0;

        } catch (Exception e) {
            if (conn != null) {
                try { conn.rollback(); } catch (Exception ex) { ex.printStackTrace(); }
            }
            e.printStackTrace();
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (Exception e) { e.printStackTrace(); }
            }
        }
        return false;
    }
    public void populateSentimentSummary(List<Listing> listings) {
        if (listings == null || listings.isEmpty()) {
            return;
        }

        Map<Integer, Listing> listingMap = new HashMap<>();
        for (Listing item : listings) {
            listingMap.put(item.getListingId(), item);
        }

        String placeholders = String.join(",", Collections.nCopies(listingMap.size(), "?"));
        String sql = """
        SELECT ListingId,
               COUNT(*) AS TotalComments,
               SUM(CASE WHEN UPPER(LTRIM(RTRIM(Sentiment))) IN ('POSITIVE', 'POS') THEN 1 ELSE 0 END) AS PositiveCount,
               SUM(CASE WHEN UPPER(LTRIM(RTRIM(Sentiment))) IN ('NEGATIVE', 'NEG') THEN 1 ELSE 0 END) AS NegativeCount,
               SUM(CASE WHEN UPPER(LTRIM(RTRIM(Sentiment))) IN ('NEUTRAL', 'NEU') THEN 1 ELSE 0 END) AS NeutralCount
        FROM dbo.ListingComments
        WHERE ListingId IN (%s)
        GROUP BY ListingId
    """.formatted(placeholders);

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            int idx = 1;
            for (Integer listingId : listingMap.keySet()) {
                ps.setInt(idx++, listingId);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int listingId = rs.getInt("ListingId");
                    int total = rs.getInt("TotalComments");
                    int pos = rs.getInt("PositiveCount");
                    int neg = rs.getInt("NegativeCount");
                    int neu = rs.getInt("NeutralCount");

                    Listing listing = listingMap.get(listingId);
                    if (listing == null || total <= 0) {
                        continue;
                    }

                    listing.setTotalComments(total);

                    if (pos > neg && pos >= neu) {
                        listing.setOverallSentimentLabel("Tích cực");
                        listing.setOverallSentimentCssClass("positive-rate");
                    } else if (neg > pos && neg >= neu) {
                        listing.setOverallSentimentLabel("Tiêu cực");
                        listing.setOverallSentimentCssClass("negative-rate");
                    } else {
                        listing.setOverallSentimentLabel("Trung tính");
                        listing.setOverallSentimentCssClass("neutral-rate");
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
