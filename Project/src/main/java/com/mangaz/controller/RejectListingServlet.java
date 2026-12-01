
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

@WebServlet("/admin/rejectListing")
public class RejectListingServlet extends HttpServlet {

    private final ListingDAO listingDAO = new ListingDAO();

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        // Kiểm tra đăng nhập
        if (session == null
                || !(session.getAttribute("user") instanceof User)) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );
            return;
        }

        // Kiểm tra quyền Admin
        User user = (User) session.getAttribute("user");

        if (!"Admin".equalsIgnoreCase(user.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String listingIdText = request.getParameter("listingId");

        try {
            int listingId = Integer.parseInt(listingIdText);

            if (listingId <= 0) {
                throw new NumberFormatException();
            }

            boolean rejected = listingDAO.rejectListing(listingId);

            if (rejected) {
                session.setAttribute(
                        "listingMessage",
                        "Đã từ chối bài đăng thành công."
                );
            } else {
                session.setAttribute(
                        "listingError",
                        "Không thể từ chối bài đăng. Bài đăng có thể không tồn tại hoặc không còn ở trạng thái chờ duyệt."
                );
            }

        } catch (NumberFormatException e) {

            session.setAttribute(
                    "listingError",
                    "Mã bài đăng không hợp lệ."
            );

        } catch (SQLException e) {

            throw new ServletException(
                    "Không thể từ chối bài đăng.", e
            );
        }

        response.sendRedirect(
                request.getContextPath() + "/admin/orderListings"
        );
    }
}
