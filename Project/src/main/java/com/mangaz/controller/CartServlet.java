package com.mangaz.controller;

import com.mangaz.dao.CartDAO;
import com.mangaz.dao.DeliveryAddressDAO;
import com.mangaz.model.Cart;
import com.mangaz.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet(urlPatterns = {"/cart", "/cart/add", "/cart/update", "/cart/remove"})
public class CartServlet extends HttpServlet {
    private final CartDAO cartDAO = new CartDAO();
    private final DeliveryAddressDAO addressDAO = new DeliveryAddressDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        String path = req.getServletPath();
        if ("/cart".equals(path)) {
            Cart cart = cartDAO.getCartByUserId(user.getId());
            req.setAttribute("cart", cart);
            try {
                req.setAttribute("defaultAddress", addressDAO.getDefaultAddress(user.getId()));
                req.setAttribute("addresses", addressDAO.findByUserId(user.getId()));
            } catch (Exception e) {
                e.getMessage();
            }
            req.getRequestDispatcher("/Cart.jsp").forward(req, resp);
        }

    }

    @Override


    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String path = req.getServletPath();

        // Xử lý thêm vào giỏ hàng bằng Fetch API
        if ("/cart/add".equals(path)) {

            resp.setContentType("application/json");
            resp.setCharacterEncoding("UTF-8");

            HttpSession session = req.getSession(false);
            User user = session != null
                    ? (User) session.getAttribute("user")
                    : null;

            // Kiểm tra đăng nhập
            if (user == null) {
                resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                writeJson(resp, false, "Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng!");
                return;
            }

            try {
                int listingId = Integer.parseInt(req.getParameter("listingId"));
                int quantity = Integer.parseInt(req.getParameter("quantity"));

                if (listingId <= 0 || quantity <= 0) {
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    writeJson(resp, false, "Thông tin sản phẩm không hợp lệ!");
                    return;
                }

                cartDAO.addToCart(user.getId(), listingId, quantity);

// Lấy số lượng sản phẩm mới trong giỏ hàng
                int cartItemCount = cartDAO.getCartItemCount(user.getId());

// Trả kết quả về JavaScript
                resp.getWriter().write(
                        "{\"success\":true," +
                                "\"message\":\"Đã thêm sản phẩm vào giỏ hàng!\"," +
                                "\"cartItemCount\":" + cartItemCount + "}"
                );

            } catch (NumberFormatException e) {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                writeJson(resp, false, "Dữ liệu sản phẩm không hợp lệ!");

            } catch (Exception e) {
                e.printStackTrace();
                resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                writeJson(resp, false, "Không thể thêm sản phẩm vào giỏ hàng!");
            }

            return;
        }

        // Các chức năng cập nhật và xóa giữ nguyên
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        try {
            if ("/cart/update".equals(path)) {

                int cartItemId = Integer.parseInt(req.getParameter("cartItemId"));
                int quantity = Integer.parseInt(req.getParameter("quantity"));

                cartDAO.updateQuantity(cartItemId, quantity);
                resp.sendRedirect(req.getContextPath() + "/cart");

            } else if ("/cart/remove".equals(path)) {

                int cartItemId = Integer.parseInt(req.getParameter("cartItemId"));

                cartDAO.removeCartItem(cartItemId);
                resp.sendRedirect(req.getContextPath() + "/cart");
            }

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/cart?error=true");
        }
    }

    private void writeJson(HttpServletResponse resp, boolean success, String message)
            throws IOException {

        resp.getWriter().write(
                "{\"success\":" + success + ",\"message\":\"" + message + "\"}"
        );
    }

}
