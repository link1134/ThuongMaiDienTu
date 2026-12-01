package com.mangaz.controller;

import com.mangaz.dao.AuctionDAO;
import com.mangaz.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.Map;

@WebServlet("/admin/auctions")
public class AdminAuctionServlet extends HttpServlet {

    private final AuctionDAO auctionDAO = new AuctionDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("user") instanceof User user)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        if (!"Admin".equalsIgnoreCase(user.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        // Tự động chốt các phiên đã hết giờ trước khi hiển thị
        auctionDAO.settleExpiredAuctions();

        Map<String, Integer> stats = auctionDAO.getAdminAuctionStats();
        request.setAttribute("totalAuctions", stats.get("total"));
        request.setAttribute("activeAuctions", stats.get("active"));
        request.setAttribute("endedAuctions", stats.get("ended"));
        request.setAttribute("auctions", auctionDAO.getAllAuctionsForAdmin());

        request.getRequestDispatcher("/AdminAuctions.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("user") instanceof User user)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        if (!"Admin".equalsIgnoreCase(user.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String action = request.getParameter("action");
        String auctionIdParam = request.getParameter("auctionId");

        if ("close".equalsIgnoreCase(action) && auctionIdParam != null) {
            try {
                int auctionId = Integer.parseInt(auctionIdParam);
                boolean closed = auctionDAO.forceCloseAuction(auctionId);
                if (closed) {
                    session.setAttribute("auctionMessage", "Đã chốt phiên đấu giá #AUC-" + auctionId + " thành công!");
                } else {
                    session.setAttribute("auctionError", "Phiên đấu giá đã kết thúc trước đó hoặc không hợp lệ.");
                }
            } catch (NumberFormatException ignored) {
            }
        }

        response.sendRedirect(request.getContextPath() + "/admin/auctions");
    }
}