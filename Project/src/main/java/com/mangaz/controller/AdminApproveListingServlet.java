package com.mangaz.controller;

import com.mangaz.dao.ListingDAO;
import com.mangaz.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/admin/approveListing")
public class AdminApproveListingServlet extends HttpServlet {

    private final ListingDAO listingDAO = new ListingDAO();

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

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

        // 3. Lấy ListingId
        String listingIdParam = request.getParameter("listingId");

        if (listingIdParam == null || listingIdParam.isBlank()) {
            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Thiếu ListingId."
            );
            return;
        }

        try {
            int listingId = Integer.parseInt(listingIdParam);

            if (listingId <= 0) {
                response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST
                );
                return;
            }

            // 4. Thực hiện duyệt bài
            boolean approved = listingDAO.approveListing(listingId);

            // 5. Thông báo kết quả
            if (approved) {
                session.setAttribute(
                        "listingMessage",
                        "Duyệt bài đăng thành công!"
                );
            } else {
                session.setAttribute(
                        "listingError",
                        "Không thể duyệt bài. Bài đăng không tồn tại hoặc không còn ở trạng thái chờ duyệt."
                );
            }

            // 6. Quay lại trang quản lý
            response.sendRedirect(
                    request.getContextPath() + "/admin/orderListings"
            );

        } catch (NumberFormatException e) {
            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "ListingId không hợp lệ."
            );

        } catch (SQLException e) {
            throw new ServletException(
                    "Lỗi khi duyệt bài đăng.", e
            );
        }
    }
}