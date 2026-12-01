package com.mangaz.controller;

import com.mangaz.dao.ListingDAO;
import com.mangaz.dao.OrderDAO;
import com.mangaz.model.Listing;
import com.mangaz.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/seller/posts")
public class SellerCenterPostManagerServlet extends HttpServlet {

    private final ListingDAO listingDAO = new ListingDAO();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null
                || !(session.getAttribute("user") instanceof User)) {
            response.sendRedirect(
                    request.getContextPath() + "/login"
            );
            return;
        }
        User user = (User) session.getAttribute("user");
        List<Listing> sellerListings =
                listingDAO.getListingsBySellerId(user.getId());
        request.setAttribute("sellerListings", sellerListings);
        request.getRequestDispatcher("/SellerCenterPostManager.jsp")
                .forward(request, response);
    }

}
