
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
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@WebServlet("/seller/create-listing")
public class CreateListingServlet extends HttpServlet {

    private final ListingDAO listingDAO = new ListingDAO();

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        // Kiểm tra đăng nhập
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(
                    request.getContextPath() + "/login"
            );
            return;
        }

        User user = (User) session.getAttribute("user");

        try {
            // 1. Lấy thông tin cơ bản
            int productTypeId = Integer.parseInt(
                    request.getParameter("productTypeId")
            );

            String title = request.getParameter("title");
            String shortDescription =
                    request.getParameter("shortDescription");

            String description = request.getParameter("description");

            String listingType = request.getParameter("listingType");

            if (title == null || title.isBlank()
                    || shortDescription == null
                    || shortDescription.isBlank()) {

                throw new IllegalArgumentException(
                        "Vui lòng nhập đầy đủ thông tin bài đăng."
                );
            }

            if (!"Sale".equals(listingType)
                    && !"Auction".equals(listingType)) {

                throw new IllegalArgumentException(
                        "Hình thức đăng bài không hợp lệ."
                );
            }

            // 2. Lấy giá bán hoặc giá khởi điểm
            String priceValue;

            if ("Auction".equals(listingType)) {
                priceValue = request.getParameter("startingPrice");
            } else {
                priceValue = request.getParameter("price");
            }

            BigDecimal price = new BigDecimal(priceValue);

            if (price.compareTo(BigDecimal.ZERO) <= 0) {
                throw new IllegalArgumentException(
                        "Giá phải lớn hơn 0."
                );
            }

            // 3. Lấy giá gốc và số lượng
            BigDecimal originalPrice = null;
            int quantity = 1;

            if ("Sale".equals(listingType)) {

                String originalPriceValue =
                        request.getParameter("originalPrice");

                if (originalPriceValue != null
                        && !originalPriceValue.isBlank()) {

                    originalPrice =
                            new BigDecimal(originalPriceValue);
                }

                String quantityValue =
                        request.getParameter("quantity");

                quantity = Integer.parseInt(quantityValue);
            }

            if (quantity <= 0) {
                throw new IllegalArgumentException(
                        "Số lượng phải lớn hơn 0."
                );
            }

            // 4. Lấy các thuộc tính động
            Map<Integer, String> attributeValues = new HashMap<>();

            Pattern pattern = Pattern.compile(
                    "attributes\\[(\\d+)]"
            );

            for (String parameterName
                    : request.getParameterMap().keySet()) {

                Matcher matcher = pattern.matcher(parameterName);

                if (matcher.matches()) {

                    int attributeId =
                            Integer.parseInt(matcher.group(1));

                    String value =
                            request.getParameter(parameterName);

                    attributeValues.put(attributeId, value);
                }
            }

            // 5. Tạo đối tượng Listing
            Listing listing = new Listing();

            listing.setSellerId(user.getId());
            listing.setProductTypeId(productTypeId);
            listing.setTitle(title.trim());
            listing.setShortDescription(shortDescription.trim());
            listing.setDescription(description);
            listing.setPrice(price);
            listing.setOriginalPrice(originalPrice);
            listing.setQuantity(quantity);
            listing.setListingType(listingType);

            // 6. Lưu vào database
            int listingId = listingDAO.createListing(
                    listing,
                    attributeValues
            );

            // Lưu thông báo thành công
            session.setAttribute(
                    "listingSuccess",
                    "Bài đăng đã được gửi duyệt thành công!"
            );

            response.sendRedirect(
                    request.getContextPath()
                            + "/seller/posts?created=1"
            );

        } catch (NumberFormatException e) {

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Dữ liệu số không hợp lệ."
            );

        } catch (IllegalArgumentException e) {

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    e.getMessage()
            );

        } catch (SQLException e) {

            e.printStackTrace();

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Không thể lưu bài đăng. Vui lòng kiểm tra dữ liệu."
            );
        }
    }
}
