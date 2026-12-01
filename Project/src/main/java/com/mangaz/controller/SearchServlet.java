package com.mangaz.controller;

import com.mangaz.dao.CommentDAO;
import com.mangaz.dao.FavoriteDAO;
import com.mangaz.dao.ListingDAO;
import com.mangaz.dao.TagDAO;
import com.mangaz.model.Listing;

import com.mangaz.model.Tag;
import com.mangaz.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.*;

@WebServlet("/search")
public class SearchServlet extends HttpServlet {

    private final ListingDAO listingDAO = new ListingDAO();
    private final TagDAO tagDAO = new TagDAO();
    private final CommentDAO commentDAO = new CommentDAO();
    private final FavoriteDAO favoriteDAO = new FavoriteDAO();
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String keyword = request.getParameter("keyword");
        keyword = keyword == null ? "" : keyword.trim();

        String type = request.getParameter("type");
        type = (type == null || (!type.equals("All") && !type.equals("Sale") && !type.equals("Auction")))
                ? "All" : type;
        Integer tagId = null;
        String rawTagId = request.getParameter("tagId");

        if (rawTagId != null && !rawTagId.isBlank()) {
            try {
                tagId = Integer.parseInt(rawTagId.trim());
            } catch (NumberFormatException ignored) {
            }
        }
        String condition = request.getParameter("condition");
        condition = condition == null ? "" : condition.trim();

        String priceRange = request.getParameter("priceRange");
        priceRange = priceRange == null ? "" : priceRange.trim();

        String publisher = request.getParameter("publisher");
        publisher = publisher == null ? "" : publisher.trim();

        String sort = request.getParameter("sort");
        sort = (sort == null || sort.isBlank()) ? "popular" : sort.trim();

        boolean partial = "true".equals(request.getParameter("partial"));

        try {
            List<Listing> products = listingDAO.searchListings(
                    keyword, type, tagId, condition, priceRange, publisher, sort);
            List<Integer> listingIds = new ArrayList<>();
            for (Listing product : products) {
                listingIds.add(product.getListingId());
            }

            Map<Integer, List<Tag>> tagsByListing = tagDAO.getTagsByListingIds(listingIds);
            for (Listing product : products) {
                List<Tag> tags = tagsByListing.get(product.getListingId());
                if (tags != null) {
                    product.setTags(tags);
                }
            }
            listingDAO.populateListingConditions(products);
            commentDAO.populateSentimentSummary(products);

            Set<Integer> favoriteIds = new HashSet<>();
            HttpSession session = request.getSession(false);
            if (session != null && session.getAttribute("user") != null) {
                User user = (User) session.getAttribute("user");
                favoriteIds = favoriteDAO.getFavoriteListingIds(user.getId());
            }

            Map<String, Integer> counts = listingDAO.getSearchCounts(
                    keyword, tagId, condition, priceRange, publisher);
            request.setAttribute("keyword", keyword);
            request.setAttribute("products", products);
            request.setAttribute("totalResults", products.size());
            request.setAttribute("favoriteIds", favoriteIds);

            request.setAttribute("allCount", counts.get("All"));
            request.setAttribute("saleCount", counts.get("Sale"));
            request.setAttribute("auctionCount", counts.get("Auction"));

            request.setAttribute("selectedType", type);
            request.setAttribute("selectedTagId", tagId);
            request.setAttribute("selectedCondition", condition);
            request.setAttribute("selectedPriceRange", priceRange);
            request.setAttribute("selectedPublisher", publisher);
            request.setAttribute("selectedSort", sort);

            if (partial) {
                response.setContentType("text/html;charset=UTF-8");
                request.getRequestDispatcher("/SearchResult.jsp").forward(request, response);
            } else {
                request.setAttribute("availableTags", tagDAO.getAllTags());
                request.setAttribute("availableConditions",
                        listingDAO.getDistinctAttributeValues("%Tình trạng%"));
                request.setAttribute("availablePublishers",
                        listingDAO.getDistinctAttributeValues("%Nhà xuất bản%"));
                request.getRequestDispatcher("/Search.jsp").forward(request, response);
            }

        } catch (SQLException e) {
            throw new ServletException("Lỗi khi tìm kiếm bài đăng", e);
        }
    }
}