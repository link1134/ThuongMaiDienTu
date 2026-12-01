
package com.mangaz.dao;

import com.mangaz.model.ProductType;
import com.mangaz.model.ProductAttribute;
import com.mangaz.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ProductTypeDAO {

    // Lấy danh sách loại sản phẩm
    public List<ProductType> getActiveProductTypes()
            throws SQLException {

        List<ProductType> productTypes = new ArrayList<>();

        String sql = """
                SELECT ProductTypeId, ProductTypeName
                FROM dbo.ProductType
                WHERE IsActive = 1
                ORDER BY ProductTypeId
                """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                ProductType type = new ProductType();

                type.setProductTypeId(rs.getInt("ProductTypeId"));
                type.setProductTypeName(rs.getString("ProductTypeName"));

                productTypes.add(type);
            }
        }

        return productTypes;
    }

    // Lấy thuộc tính theo loại sản phẩm
    public List<ProductAttribute> getAttributesByProductType(
            int productTypeId) throws SQLException {

        List<ProductAttribute> attributes = new ArrayList<>();

        String sql = """
                SELECT
                    ad.AttributeId,
                    ad.AttributeName,
                    ad.DataType,
                    ad.Unit,
                    ad.Description,
                    pta.IsRequired,
                    pta.DisplayOrder
                FROM dbo.ProductTypeAttributes pta
                JOIN dbo.AttributeDefinitions ad
                    ON pta.AttributeId = ad.AttributeId
                JOIN dbo.ProductType pt
                    ON pta.ProductTypeId = pt.ProductTypeId
                WHERE pta.ProductTypeId = ?
                    AND pt.IsActive = 1
                    AND ad.IsActive = 1
                ORDER BY pta.DisplayOrder, ad.AttributeId
                """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, productTypeId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ProductAttribute attribute = new ProductAttribute();

                    attribute.setAttributeId(
                            rs.getInt("AttributeId"));

                    attribute.setAttributeName(
                            rs.getString("AttributeName"));

                    attribute.setDataType(
                            rs.getString("DataType"));

                    attribute.setUnit(
                            rs.getString("Unit"));

                    attribute.setDescription(
                            rs.getString("Description"));

                    attribute.setRequired(
                            rs.getBoolean("IsRequired"));

                    attributes.add(attribute);
                }
            }
        }

        return attributes;
    }
}
