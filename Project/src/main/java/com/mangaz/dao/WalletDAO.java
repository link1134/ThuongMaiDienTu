package com.mangaz.dao;

import com.mangaz.util.DBConnection;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import com.mangaz.model.WalletTransaction;
import java.util.ArrayList;
import java.util.List;

public class WalletDAO {

    // 1. LẤY SỐ DƯ VÍ THEO USER ID
    public BigDecimal getBalance(int userId) throws SQLException {

        String sql = """
                SELECT Balance
                FROM dbo.Wallets
                WHERE UserId = ?
                """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getBigDecimal("Balance");
                }
            }
        }

        return BigDecimal.ZERO;
    }

    // 2. ĐẢM BẢO USER CÓ VÍ
    // Hàm này sử dụng Connection bên ngoài
    private int getOrCreateWallet(
            Connection conn,
            int userId
    ) throws SQLException {

        String selectSql = """
                SELECT WalletId
                FROM dbo.Wallets WITH (UPDLOCK, HOLDLOCK)
                WHERE UserId = ?
                """;

        try (PreparedStatement ps = conn.prepareStatement(selectSql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("WalletId");
                }
            }
        }

        String insertSql = """
                INSERT INTO dbo.Wallets (UserId)
                VALUES (?)
                """;

        try (PreparedStatement ps = conn.prepareStatement(insertSql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        }

        try (PreparedStatement ps = conn.prepareStatement(selectSql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("WalletId");
                }
            }
        }

        throw new SQLException("Không thể tạo ví cho người dùng.");
    }

    // 3. HOÀN TIỀN VÀO VÍ
    // Connection được truyền từ DAO bên ngoài.
    // Không tự commit hoặc rollback tại đây.
    public void creditRefund(
            Connection conn,
            int userId,
            int orderId,
            int cancellationRequestId,
            BigDecimal amount,
            String description
    ) throws SQLException {

        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
            throw new SQLException("Số tiền hoàn không hợp lệ.");
        }

        // Lấy hoặc tạo ví của người dùng
        int walletId = getOrCreateWallet(conn, userId);

        // Kiểm tra yêu cầu hủy đã được hoàn tiền chưa
        String checkSql = """
                SELECT TransactionId
                FROM dbo.WalletTransactions
                WHERE CancellationRequestId = ?
                """;

        try (PreparedStatement ps = conn.prepareStatement(checkSql)) {

            ps.setInt(1, cancellationRequestId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    throw new SQLException(
                            "Yêu cầu hủy này đã được hoàn tiền."
                    );
                }
            }
        }

        // Khóa dòng ví và lấy số dư hiện tại
        String balanceSql = """
                SELECT Balance
                FROM dbo.Wallets WITH (UPDLOCK, ROWLOCK)
                WHERE WalletId = ?
                """;

        BigDecimal balanceBefore;

        try (PreparedStatement ps = conn.prepareStatement(balanceSql)) {

            ps.setInt(1, walletId);

            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    throw new SQLException("Không tìm thấy ví.");
                }

                balanceBefore = rs.getBigDecimal("Balance");
            }
        }

        BigDecimal balanceAfter = balanceBefore.add(amount);

        // Cộng tiền vào ví
        String updateSql = """
                UPDATE dbo.Wallets
                SET Balance = ?,
                    UpdatedAt = SYSDATETIME()
                WHERE WalletId = ?
                """;

        try (PreparedStatement ps = conn.prepareStatement(updateSql)) {

            ps.setBigDecimal(1, balanceAfter);
            ps.setInt(2, walletId);

            if (ps.executeUpdate() != 1) {
                throw new SQLException("Không thể cập nhật số dư ví.");
            }
        }

        // Ghi lịch sử hoàn tiền
        String insertSql = """
                INSERT INTO dbo.WalletTransactions
                (
                    WalletId,
                    OrderId,
                    CancellationRequestId,
                    TransactionType,
                    Amount,
                    BalanceBefore,
                    BalanceAfter,
                    Description
                )
                VALUES (?, ?, ?, N'Refund', ?, ?, ?, ?)
                """;

        try (PreparedStatement ps = conn.prepareStatement(insertSql)) {

            ps.setInt(1, walletId);
            ps.setInt(2, orderId);
            ps.setInt(3, cancellationRequestId);
            ps.setBigDecimal(4, amount);
            ps.setBigDecimal(5, balanceBefore);
            ps.setBigDecimal(6, balanceAfter);
            ps.setString(7, description);

            ps.executeUpdate();
        }
    }

    public List<WalletTransaction> getTransactionsByUserId(int userId)
            throws SQLException {

        List<WalletTransaction> transactions = new ArrayList<>();

        String sql = """
        SELECT
            wt.TransactionId,
            wt.WalletId,
            wt.OrderId,
            wt.AuctionId,
            wt.CancellationRequestId,
            wt.TransactionType,
            wt.Amount,
            wt.BalanceBefore,
            wt.BalanceAfter,
            wt.Description,
            wt.CreatedAt
        FROM WalletTransactions wt
        INNER JOIN Wallets w ON wt.WalletId = w.WalletId
        WHERE w.UserId = ?
        ORDER BY wt.CreatedAt DESC, wt.TransactionId DESC
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    WalletTransaction transaction = new WalletTransaction();

                    transaction.setTransactionId(
                            rs.getInt("TransactionId"));

                    transaction.setWalletId(
                            rs.getInt("WalletId"));

                    int orderId = rs.getInt("OrderId");
                    transaction.setOrderId(rs.wasNull() ? null : orderId);

                    int auctionId = rs.getInt("AuctionId");
                    transaction.setAuctionId(rs.wasNull() ? null : auctionId);

                    int cancellationRequestId =
                            rs.getInt("CancellationRequestId");

                    transaction.setCancellationRequestId(
                            rs.wasNull() ? null : cancellationRequestId);

                    transaction.setTransactionType(
                            rs.getString("TransactionType"));

                    transaction.setAmount(
                            rs.getBigDecimal("Amount"));

                    transaction.setBalanceBefore(
                            rs.getBigDecimal("BalanceBefore"));

                    transaction.setBalanceAfter(
                            rs.getBigDecimal("BalanceAfter"));

                    transaction.setDescription(
                            rs.getString("Description"));

                    transaction.setCreatedAt(
                            rs.getTimestamp("CreatedAt"));

                    transactions.add(transaction);
                }
            }
        }

        return transactions;
    }


}
