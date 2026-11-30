
package com.mangaz.controller;

import com.mangaz.dao.ProductTypeDAO;
import com.mangaz.model.ProductType;
import com.mangaz.model.ProductAttribute;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/seller/product-attributes")
public class ProductTypeAttributeServlet extends HttpServlet {

    private final ProductTypeDAO productTypeDAO = new ProductTypeDAO();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");

        try {
            if ("types".equals(action)) {
                List<ProductType> types =
                        productTypeDAO.getActiveProductTypes();

                StringBuilder json = new StringBuilder("[");
                for (int i = 0; i < types.size(); i++) {
                    ProductType type = types.get(i);

                    if (i > 0) {
                        json.append(",");
                    }

                    json.append("{")
                            .append("\"id\":")
                            .append(type.getProductTypeId())
                            .append(",\"name\":\"")
                            .append(escapeJson(type.getProductTypeName()))
                            .append("\"}");
                }

                json.append("]");
                response.getWriter().write(json.toString());

            } else if ("attributes".equals(action)) {

                int productTypeId;

                try {
                    productTypeId = Integer.parseInt(
                            request.getParameter("productTypeId"));
                } catch (Exception e) {
                    response.setStatus(
                            HttpServletResponse.SC_BAD_REQUEST);
                    response.getWriter().write(
                            "{\"error\":\"Loại sản phẩm không hợp lệ.\"}");
                    return;
                }

                if (productTypeId <= 0) {
                    response.setStatus(
                            HttpServletResponse.SC_BAD_REQUEST);
                    return;
                }

                List<ProductAttribute> attributes =
                        productTypeDAO.getAttributesByProductType(
                                productTypeId);

                StringBuilder json = new StringBuilder("[");

                for (int i = 0; i < attributes.size(); i++) {
                    ProductAttribute attribute = attributes.get(i);

                    if (i > 0) {
                        json.append(",");
                    }

                    json.append("{")
                            .append("\"id\":")
                            .append(attribute.getAttributeId())
                            .append(",\"name\":\"")
                            .append(escapeJson(attribute.getAttributeName()))
                            .append("\",\"dataType\":\"")
                            .append(escapeJson(attribute.getDataType()))
                            .append("\",\"unit\":\"")
                            .append(escapeJson(attribute.getUnit()))
                            .append("\",\"description\":\"")
                            .append(escapeJson(attribute.getDescription()))
                            .append("\",\"required\":")
                            .append(attribute.isRequired())
                            .append("}");
                }

                json.append("]");
                response.getWriter().write(json.toString());

            } else {
                response.setStatus(
                        HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write(
                        "{\"error\":\"Action không hợp lệ.\"}");
            }

        } catch (SQLException e) {
            e.printStackTrace();

            response.setStatus(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR);

            response.getWriter().write(
                    "{\"error\":\"Không thể tải dữ liệu thuộc tính.\"}");
        }
    }

    private String escapeJson(String value) {
        if (value == null) {
            return "";
        }

        return value.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }
}
