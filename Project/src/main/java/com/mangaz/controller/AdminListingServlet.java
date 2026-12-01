package com.mangaz.controller;

import com.mangaz.dao.ListingDAO;
import com.mangaz.model.Listing;
import com.mangaz.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

@WebServlet("/admin/orderListings")
public class AdminListingServlet extends HttpServlet {

    private final ListingDAO listingDAO = new ListingDAO();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        // 1. Kiểm tra đăng nhập
        HttpSession session = request.getSession(false);

        if (session == null
                || !(session.getAttribute("user") instanceof User)) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );
            return;
        }

        // 2. Kiểm tra quyền Admin
        User user = (User) session.getAttribute("user");

        if (!"Admin".equalsIgnoreCase(user.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        // 3. Nhận bộ lọc từ JSP
        String listingType = request.getParameter("listingType");
        String status = request.getParameter("status");

        if (listingType == null || listingType.isBlank()) {
            listingType = "ALL";
        }

        if (status == null || status.isBlank()) {
            status = "ALL";
        }

        // 4. Chuẩn hóa giá trị bộ lọc
        if (!listingType.equals("ALL")
                && !listingType.equals("Sale")
                && !listingType.equals("Auction")) {
            listingType = "ALL";
        }

        if (!status.equals("ALL")
                && !status.equals("Pending")) {
            status = "ALL";
        }

        try {
            // 5. Lấy danh sách bài đăng
            List<Listing> listings =
                    listingDAO.getAdminListings(listingType, status);

            // 6. Lấy số liệu KPI
            Map<String, Integer> stats =
                    listingDAO.getAdminListingStats();

            // 7. Đẩy dữ liệu sang JSP
            request.setAttribute("listings", listings);

            request.setAttribute("totalSaleListings",
                    stats.get("totalSaleListings"));

            request.setAttribute("totalAuctionListings",
                    stats.get("totalAuctionListings"));

            request.setAttribute("totalNeedsApproval",
                    stats.get("totalNeedsApproval"));

            // 8. Forward sang JSP
            request.getRequestDispatcher("/AdminListings.jsp")
                    .forward(request, response);

        } catch (SQLException e) {
            throw new ServletException(
                    "Không thể tải dữ liệu quản lý bài đăng.", e
            );
        }
    }
}