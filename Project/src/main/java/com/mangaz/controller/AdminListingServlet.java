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
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

@WebServlet("/admin/orderListings")
public class AdminListingServlet extends HttpServlet {
    private final AuctionDAO auctionDAO = new AuctionDAO();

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

        String listingType = request.getParameter("listingType");
        String status = request.getParameter("status");
        request.setAttribute("totalSaleListings", auctionDAO.countListingsByCondition("Sale", null));
        request.setAttribute("totalAuctionListings", auctionDAO.countListingsByCondition("Auction", null));
        request.setAttribute("totalNeedsApproval", auctionDAO.countListingsByCondition(null, "Pending"));
        request.setAttribute("listings", auctionDAO.getListingsForAdmin(listingType, status));

        request.getRequestDispatcher("/AdminListings.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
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
        String listingIdParam = request.getParameter("listingId");

        try {
            int listingId = Integer.parseInt(listingIdParam);
            if ("approve".equalsIgnoreCase(action)) {
                auctionDAO.processListingApproval(listingId, true);
            } else if ("reject".equalsIgnoreCase(action)) {
                auctionDAO.processListingApproval(listingId, false);
            }
        } catch (NumberFormatException ignored) {
        }

        response.sendRedirect(request.getContextPath() + "/admin/orderListings");
    }
}

