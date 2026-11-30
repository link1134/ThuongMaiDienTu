
package com.mangaz.controller;

import com.mangaz.dao.OrderDAO;
import com.mangaz.model.Order;
import com.mangaz.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Collections;
import java.util.List;

@WebServlet("/seller/orders")
public class SellerCenterOrdersManagerServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        // Kiểm tra đăng nhập
        HttpSession session = request.getSession(false);

        if (session == null
                || !(session.getAttribute("user") instanceof User)) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );
            return;
        }

        User user = (User) session.getAttribute("user");

        // Nhận thông tin tìm kiếm và lọc
        String keyword = request.getParameter("keyword");
        String status = request.getParameter("status");

        String startDateParam = request.getParameter("startDate");
        String endDateParam = request.getParameter("endDate");

        try {
            LocalDate startDate = null;
            LocalDate endDate = null;

            // Kiểm tra khoảng thời gian
            boolean hasStartDate = startDateParam != null
                    && !startDateParam.isBlank();

            boolean hasEndDate = endDateParam != null
                    && !endDateParam.isBlank();

            if (hasStartDate != hasEndDate) {
                request.setAttribute(
                        "orderError",
                        "Vui lòng chọn đủ ngày bắt đầu và kết thúc."
                );

                request.setAttribute(
                        "sellerOrders",
                        Collections.emptyList()
                );

            } else {
                if (hasStartDate) {
                    startDate = LocalDate.parse(startDateParam);
                    endDate = LocalDate.parse(endDateParam);

                    if (startDate.isAfter(endDate)) {
                        request.setAttribute(
                                "orderError",
                                "Ngày bắt đầu không được sau ngày kết thúc."
                        );

                        request.setAttribute(
                                "sellerOrders",
                                Collections.emptyList()
                        );

                        request.getRequestDispatcher(
                                "/SellerCenterOrdersManager.jsp"
                        ).forward(request, response);

                        return;
                    }
                }

                // Lấy đơn hàng của người bán hiện tại
                List<Order> sellerOrders = orderDAO.getOrdersBySellerId(
                        user.getId(),
                        keyword,
                        status,
                        startDate,
                        endDate
                );

                request.setAttribute("sellerOrders", sellerOrders);
            }

        } catch (DateTimeParseException e) {
            request.setAttribute(
                    "orderError",
                    "Ngày lọc không hợp lệ."
            );

            request.setAttribute(
                    "sellerOrders",
                    Collections.emptyList()
            );

        } catch (SQLException e) {
            throw new ServletException(
                    "Không thể tải danh sách đơn hàng.",
                    e
            );
        }

        request.getRequestDispatcher(
                "/SellerCenterOrdersManager.jsp"
        ).forward(request, response);
    }
}
