<!DOCTYPE html>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<html lang="vi">

<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Seller Center Orders Manager</title> <!-- Google Fonts & Material Symbols Icons -->
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap"
        rel="stylesheet">
  <link rel="stylesheet"
        href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200"/>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/SellerCenter.css">
</head>

<body>
<div class="seller-layout"> <!-- SIDEBAR -->
    <%
        request.setAttribute("activePage", "sellerOrders");
    %>
  <jsp:include page="/common/seller_sidebar.jsp"/>
    <main class="main-content">
        <div id="order-management-panel">
            <header class="content-header">
                <div class="header-titles">
                    <h2 class="page-title">Quản lý đơn hàng</h2>
                    <p class="page-desc">Tổng hợp các mua nhận được từ khách hàng</p>
                </div>
            </header>
            <div class="orders-page">
                <!-- Thanh công cụ nằm ngoài bảng -->
                <div class="orders-toolbar">
                    <div class="orders-search">
                            <span class="material-symbols-outlined search-icon">
                                search
                            </span>
                        <input type="text" placeholder="Tìm kiếm đơn hàng...">
                    </div>

                    <div class="orders-filters">
                        <button class="filter-btn" type="button">
                            <span>Ngày đặt hàng</span>
                            <span class="filter-icon">▦</span>
                        </button>

                        <select class="filter-select">
                            <option value="">Tất cả trạng thái</option>
                            <option value="pending">Chờ xác nhận</option>
                            <option value="confirmed">Đã xác nhận</option>
                            <option value="shipping">Đang giao</option>
                            <option value="completed">Hoàn thành</option>
                            <option value="cancelled">Đã hủy</option>
                        </select>
                    </div>
                </div>

                <!-- Container bảng -->
                <div class="orders-table-container">
                    <table class="orders-table">
                        <thead>
                        <tr>
                            <th class="checkbox-col">
                                <input type="checkbox">
                            </th>
                            <th>Mã đơn hàng <span class="material-symbols-outlined sort-icon">
                                            sort
                                        </span></th>
                            <th>Khách hàng <span class="material-symbols-outlined sort-icon">
                                            sort
                                        </span></th>
                            <th>Ngày đặt <span class="material-symbols-outlined sort-icon">
                                            sort
                                        </span></th>
                            <th>Tổng tiền <span class="material-symbols-outlined sort-icon">
                                            sort
                                        </span></th>
                            <th>Số lượng <span class="material-symbols-outlined sort-icon">
                                            sort
                                        </span></th>
                            <th>Thanh toán <span class="material-symbols-outlined sort-icon">
                                            sort
                                        </span></th>
                            <th>Trạng thái <span class="material-symbols-outlined sort-icon">
                                            sort
                                        </span></th>
                            <th class="detail-col"></th>
                        </tr>
                        </thead>


                        <tbody>
                        <c:choose>
                            <c:when test="${not empty sellerOrders}">
                                <c:forEach var="order" items="${sellerOrders}">
                                    <%-- Tính tổng số lượng sản phẩm của người bán trong đơn --%>
                                    <c:set var="totalQuantity" value="0"/>

                                    <c:forEach var="detail" items="${order.details}">
                                        <c:set var="totalQuantity"
                                               value="${totalQuantity + detail.quantity}"/>
                                    </c:forEach>

                                    <tr>
                                        <td class="checkbox-col">
                                            <input type="checkbox"
                                                   value="${order.orderId}">
                                        </td>

                                        <td class="order-id">
                                            #ORD-<c:out value="${order.orderId}"/>
                                        </td>

                                        <td>
                                            <c:out value="${order.recipientName}"/>
                                        </td>

                                        <td>
                                            <fmt:formatDate
                                                    value="${order.createdAt}"
                                                    pattern="dd/MM/yyyy HH:mm"/>
                                        </td>

                                        <td class="amount">
                                            <fmt:formatNumber
                                                    value="${order.totalAmount}"
                                                    type="number"
                                                    groupingUsed="true"/> ₫
                                        </td>

                                        <td>
                                            <c:out value="${totalQuantity}"/>
                                        </td>

                                        <td>
                                            <c:choose>
                                                <c:when test="${order.paymentMethod == 'COD'}">
                                <span class="payment-unpaid">
                                    Thanh toán khi nhận hàng
                                </span>
                                                </c:when>

                                                <c:when test="${order.paymentMethod == 'MoMo'}">
                                <span class="payment-paid">
                                    MoMo
                                </span>
                                                </c:when>

                                                <c:when test="${order.paymentMethod == 'ZaloPay'}">
                                <span class="payment-paid">
                                    ZaloPay
                                </span>
                                                </c:when>

                                                <c:otherwise>
                                                    <c:out value="${order.paymentMethod}"/>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>

                                        <td>
                                            <c:choose>
                                                <c:when test="${order.status == 'Pending'}">
                                <span class="status-badge status-pending">
                                    Chờ xác nhận
                                </span>
                                                </c:when>

                                                <c:when test="${order.status == 'Processing'}">
                                <span class="status-badge status-shipping">
                                    Đang chuẩn bị
                                </span>
                                                </c:when>

                                                <c:when test="${order.status == 'Shipping'}">
                                <span class="status-badge status-shipping">
                                    Đang giao
                                </span>
                                                </c:when>

                                                <c:when test="${order.status == 'Completed'}">
                                <span class="status-badge status-completed">
                                    Hoàn thành
                                </span>
                                                </c:when>

                                                <c:when test="${order.status == 'Cancelled'}">
                                <span class="status-badge status-cancelled">
                                    Đã hủy
                                </span>
                                                </c:when>

                                                <c:otherwise>
                                <span class="status-badge">
                                    <c:out value="${order.status}"/>
                                </span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>

                                        <td class="detail-col">
                                            <button class="detail-btn"
                                                    type="button"
                                                    onclick="viewOrder('ORD-${order.orderId}')">
                                                Chi tiết
                                            </button>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:when>

                            <c:otherwise>
                                <tr>
                                    <td colspan="9" style="text-align: center; padding: 30px;">
                                        Bạn chưa có đơn hàng nào.
                                    </td>
                                </tr>
                            </c:otherwise>
                        </c:choose>
                        </tbody>

                    </table>

                </div>
            </div>
        </div>
    </main>
</div>
</body>
</html>