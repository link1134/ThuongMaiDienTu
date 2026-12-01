
package com.mangaz.controller;

import com.mangaz.dao.AuctionDAO;
import com.mangaz.dao.ListingDAO;
import com.mangaz.model.Listing;
import com.mangaz.model.User;
import java.time.LocalDateTime;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@WebServlet("/seller/create-listing")
@MultipartConfig(
        maxFileSize = 5 * 1024 * 1024,
        maxRequestSize = 6 * 1024 * 1024
)
public class CreateListingServlet extends HttpServlet {

    private final ListingDAO listingDAO = new ListingDAO();
    private final AuctionDAO auctionDAO = new AuctionDAO();
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        User user = (User) session.getAttribute("user");

        Path savedImagePath = null;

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
            String priceValue = "Auction".equals(listingType)
                    ? request.getParameter("startingPrice")
                    : request.getParameter("price");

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
                    originalPrice = new BigDecimal(originalPriceValue);
                }

                quantity = Integer.parseInt(
                        request.getParameter("quantity")
                );
            }

            if (quantity <= 0) {
                throw new IllegalArgumentException(
                        "Số lượng phải lớn hơn 0."
                );
            }
            BigDecimal bidStep = null;
            LocalDateTime startTime = null;
            LocalDateTime endTime = null;

            if ("Auction".equals(listingType)) {
                String bidStepValue = request.getParameter("bidStep");
                String startTimeValue = request.getParameter("startTime");
                String endTimeValue = request.getParameter("endTime");

                if (bidStepValue == null || bidStepValue.isBlank()
                        || startTimeValue == null || startTimeValue.isBlank()
                        || endTimeValue == null || endTimeValue.isBlank()) {
                    throw new IllegalArgumentException("Vui lòng nhập đầy đủ bước giá và thời gian đấu giá.");
                }

                bidStep = new BigDecimal(bidStepValue);
                if (bidStep.compareTo(BigDecimal.ZERO) <= 0) {
                    throw new IllegalArgumentException("Bước giá phải lớn hơn 0.");
                }

                startTime = java.time.LocalDateTime.parse(startTimeValue);
                endTime = java.time.LocalDateTime.parse(endTimeValue);

                if (!endTime.isAfter(startTime)) {
                    throw new IllegalArgumentException("Thời gian kết thúc phải sau thời gian bắt đầu.");
                }
                if (!endTime.isAfter(java.time.LocalDateTime.now())) {
                    throw new IllegalArgumentException("Thời gian kết thúc đấu giá phải ở tương lai.");
                }
            }

            // 4. Lấy các thuộc tính động
            Map<Integer, String> attributeValues = new HashMap<>();

            Pattern pattern = Pattern.compile("attributes\\[(\\d+)]");

            for (String parameterName : request.getParameterMap().keySet()) {
                Matcher matcher = pattern.matcher(parameterName);

                if (matcher.matches()) {
                    int attributeId = Integer.parseInt(matcher.group(1));
                    String value = request.getParameter(parameterName);
                    attributeValues.put(attributeId, value);
                }
            }

            // 5. Nhận và lưu ảnh
            Part imagePart = request.getPart("coverImage");

            if (imagePart == null || imagePart.getSize() == 0) {
                throw new IllegalArgumentException(
                        "Vui lòng chọn ảnh bìa sản phẩm."
                );
            }

            if (imagePart.getSize() > 5 * 1024 * 1024) {
                throw new IllegalArgumentException(
                        "Ảnh không được vượt quá 5 MB."
                );
            }

            byte[] imageBytes;

            try (InputStream input = imagePart.getInputStream()) {
                imageBytes = input.readAllBytes();
            }
            String extension = detectImageExtension(imageBytes);
            if (extension == null) {
                throw new IllegalArgumentException(
                        "File tải lên không phải ảnh JPEG, PNG hoặc WEBP hợp lệ."
                );
            }
            String uploadDirectory = getServletContext().getRealPath("/images/products");

            Path uploadPath = Paths.get(uploadDirectory);
            Files.createDirectories(uploadPath);

            String fileName = UUID.randomUUID() + "." + extension;
            savedImagePath = uploadPath.resolve(fileName);

            Files.write(savedImagePath, imageBytes);

            String imageUrl = request.getContextPath() + "/images/products/" + fileName;

            // 6. Tạo đối tượng Listing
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

            // 7. Lưu bài đăng, thuộc tính và đường dẫn ảnh
            listingDAO.createListing(
                    listing,
                    attributeValues,
                    imageUrl
            );
            if ("Auction".equals(listingType)) {
                auctionDAO.createAuctionForLatestListing(
                        user.getId(),
                        title.trim(),
                        price,
                        bidStep,
                        startTime,
                        endTime
                );
            }

            session.setAttribute(
                    "listingSuccess",
                    "Bài đăng đã được gửi duyệt thành công!"
            );

            response.sendRedirect(
                    request.getContextPath() + "/seller/posts?created=1"
            );

        } catch (NumberFormatException e) {
            deleteSavedImage(savedImagePath);

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Dữ liệu số không hợp lệ."
            );

        } catch (IllegalArgumentException e) {
            deleteSavedImage(savedImagePath);

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    e.getMessage()
            );

        } catch (SQLException e) {
            deleteSavedImage(savedImagePath);
            e.printStackTrace();

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Không thể lưu bài đăng. Vui lòng kiểm tra dữ liệu."
            );

        } catch (IOException e) {
            deleteSavedImage(savedImagePath);
            throw e;
        }
    }

    private String detectImageExtension(byte[] bytes) {
        if (bytes == null || bytes.length < 12) {
            return null;
        }

        // JPEG
        if ((bytes[0] & 0xFF) == 0xFF
                && (bytes[1] & 0xFF) == 0xD8
                && (bytes[2] & 0xFF) == 0xFF) {
            return "jpg";
        }

        // PNG
        if ((bytes[0] & 0xFF) == 0x89
                && bytes[1] == 0x50
                && bytes[2] == 0x4E
                && bytes[3] == 0x47
                && bytes[4] == 0x0D
                && bytes[5] == 0x0A
                && bytes[6] == 0x1A
                && bytes[7] == 0x0A) {
            return "png";
        }

        // WEBP
        if (bytes[0] == 'R'
                && bytes[1] == 'I'
                && bytes[2] == 'F'
                && bytes[3] == 'F'
                && bytes[8] == 'W'
                && bytes[9] == 'E'
                && bytes[10] == 'B'
                && bytes[11] == 'P') {
            return "webp";
        }

        return null;
    }

    private void deleteSavedImage(Path path) {
        if (path != null) {
            try {
                Files.deleteIfExists(path);
            } catch (IOException e) {
                e.printStackTrace();
            }
        }
    }
}
