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
import java.math.BigDecimal;

@WebServlet("/auction/bid")
public class PlaceBidServlet extends HttpServlet {
    private final AuctionDAO auctionDAO = new AuctionDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("user") instanceof User user)) {
            response.sendRedirect(request.getContextPath() + "/Login.jsp");
            return;
        }

        String listingIdParam = request.getParameter("listingId");
        String bidAmountParam = request.getParameter("bidAmount");

        int listingId;
        try {
            listingId = Integer.parseInt(listingIdParam);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã sản phẩm không hợp lệ.");
            return;
        }

        try {
            BigDecimal bidAmount = new BigDecimal(bidAmountParam);
            AuctionDAO.BidResult result = auctionDAO.placeBid(listingId, user.getId(), bidAmount);

            if (result.isSuccess()) {
                session.setAttribute("auctionSuccess", result.getMessage());
            } else {
                session.setAttribute("auctionError", result.getMessage());
            }
        } catch (Exception e) {
            session.setAttribute("auctionError", "Số tiền đặt giá không hợp lệ.");
        }

        response.sendRedirect(request.getContextPath() + "/product-detail?id=" + listingId);
    }
}