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
            <c:if test="${param.message == 'updated'}">
                <div class="order-success-message">
                    Cập nhật trạng thái đơn hàng thành công!
                </div>
            </c:if>

            <c:if test="${param.error == 'updateFailed'}">
                <div class="order-error-message">
                    Không thể cập nhật đơn hàng. Có thể đơn hàng đã thay đổi
                    trạng thái hoặc không đủ điều kiện xử lý.
                </div>
            </c:if>

            <c:if test="${param.error == 'invalidOrder'}">
                <div class="order-error-message">
                    Mã đơn hàng không hợp lệ.
                </div>
            </c:if>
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

                            <th class="detail-col">Thao tác</th>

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
                                                    onclick="viewOrder(${order.orderId})">
                                                Chi tiết
                                            </button>

                                                <%-- Dữ liệu dùng để hiển thị modal --%>
                                            <div id="order-data-${order.orderId}" hidden>

        <span class="data-status">
            <c:out value="${order.status}"/>
        </span>

                                                <span class="data-recipient">
            <c:out value="${order.recipientName}"/>
        </span>

                                                <span class="data-phone">
            <c:out value="${order.phoneNumber}"/>
        </span>

                                                <span class="data-address">
            <c:out value="${order.shippingAddress}"/>
        </span>

                                                <span class="data-payment">
            <c:out value="${order.paymentMethod}"/>
        </span>

                                                <span class="data-payment-status">
            <c:out value="${order.paymentStatus}"/>
        </span>

                                                <span class="data-delivery">
            <c:out value="${order.deliveryMethod}"/>
        </span>

                                                <span class="data-date">
            <fmt:formatDate value="${order.createdAt}"
                            pattern="dd/MM/yyyy HH:mm"/>
        </span>

                                                <span class="data-total">
            <fmt:formatNumber value="${order.totalAmount}"
                              type="number"
                              groupingUsed="true"/>
        </span>

                                                <div class="data-products">

                                                    <c:forEach var="detail" items="${order.details}">

                                                        <div class="data-product">

                    <span class="product-title">
                        <c:out value="${detail.productTitle}"/>
                    </span>

                                                            <span class="product-image">
                        <c:out value="${detail.productImageUrl}"/>
                    </span>

                                                            <span class="product-quantity">
                                                                    ${detail.quantity}
                                                            </span>

                                                            <span class="product-price">
                        <fmt:formatNumber value="${detail.price}"
                                          type="number"
                                          groupingUsed="true"/>
                    </span>

                                                            <span class="product-total">
                        <fmt:formatNumber value="${detail.totalPrice}"
                                          type="number"
                                          groupingUsed="true"/>
                    </span>

                                                        </div>

                                                    </c:forEach>

                                                </div>

                                            </div>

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

                <!-- ORDER DETAIL MODAL -->
                <div class="order-modal-overlay" id="orderDetailModal">

                    <div class="order-modal">

                        <div class="order-modal-header">
                            <div>
                                <h2>Chi tiết đơn hàng</h2>
                                <p id="modalOrderId"></p>
                            </div>

                            <button type="button"
                                    class="order-modal-close"
                                    onclick="closeOrderModal()">
                                &times;
                            </button>
                        </div>

                        <div class="order-modal-body">

                            <!-- Trạng thái -->
                            <div class="modal-section">
                                <h3>Trạng thái đơn hàng</h3>

                                <div id="modalOrderStatus"></div>
                            </div>

                            <!-- Người nhận -->
                            <div class="modal-section">
                                <h3>Thông tin người nhận</h3>

                                <div class="modal-info-grid">
                                    <div>
                                        <span>Họ tên</span>
                                        <strong id="modalRecipient"></strong>
                                    </div>

                                    <div>
                                        <span>Số điện thoại</span>
                                        <strong id="modalPhone"></strong>
                                    </div>

                                    <div class="full-width">
                                        <span>Địa chỉ giao hàng</span>
                                        <strong id="modalAddress"></strong>
                                    </div>
                                </div>
                            </div>

                            <!-- Sản phẩm -->
                            <div class="modal-section">
                                <h3>Sản phẩm của bạn</h3>

                                <div id="modalProductList"></div>
                            </div>

                            <!-- Thanh toán -->
                            <div class="modal-section">
                                <h3>Thông tin thanh toán</h3>

                                <div class="modal-info-grid">
                                    <div>
                                        <span>Phương thức thanh toán</span>
                                        <strong id="modalPaymentMethod"></strong>
                                    </div>

                                    <div>
                                        <span>Trạng thái thanh toán</span>
                                        <strong id="modalPaymentStatus"></strong>
                                    </div>

                                    <div>
                                        <span>Phương thức vận chuyển</span>
                                        <strong id="modalDeliveryMethod"></strong>
                                    </div>

                                    <div>
                                        <span>Ngày đặt hàng</span>
                                        <strong id="modalCreatedAt"></strong>
                                    </div>
                                </div>

                                <div class="modal-total">
                                    <span>Tổng tiền sản phẩm của bạn</span>
                                    <strong id="modalTotalAmount"></strong>
                                </div>

                                <p class="modal-note">
                                    Tổng tiền trên chỉ bao gồm các sản phẩm do bạn bán,
                                    không bao gồm sản phẩm của Seller khác.
                                </p>
                            </div>

                        </div>

                        <!-- Nút cập nhật -->
                        <div class="order-modal-footer">

                            <form action="${pageContext.request.contextPath}/seller/orders"
                                  method="POST"
                                  id="updateOrderStatusForm">

                                <input type="hidden"
                                       name="action"
                                       value="updateStatus">

                                <input type="hidden"
                                       name="orderId"
                                       id="modalOrderIdInput">

                                <input type="hidden"
                                       name="newStatus"
                                       id="modalNewStatus">

                                <button type="button"
                                        class="modal-action-btn"
                                        id="modalUpdateButton"
                                        onclick="confirmOrderStatusUpdate()">
                                </button>

                            </form>

                        </div>

                    </div>
                </div>

            </div>
        </div>
    </main>
</div>
<script>

    function viewOrder(orderId) {

        const data = document.getElementById("order-data-" + orderId);

        if (!data) {
            return;
        }

        const getValue = (selector) => {
            const element = data.querySelector(selector);
            return element ? element.textContent.trim() : "";
        };

        const status = getValue(".data-status");

        document.getElementById("modalOrderId").textContent =
            "Mã đơn hàng: #ORD-" + orderId;

        document.getElementById("modalOrderIdInput").value = orderId;

        document.getElementById("modalRecipient").textContent =
            getValue(".data-recipient");

        document.getElementById("modalPhone").textContent =
            getValue(".data-phone");

        document.getElementById("modalAddress").textContent =
            getValue(".data-address");

        document.getElementById("modalPaymentMethod").textContent =
            getValue(".data-payment") || "Chưa xác định";

        document.getElementById("modalPaymentStatus").textContent =
            getValue(".data-payment-status") || "Chưa xác định";

        document.getElementById("modalDeliveryMethod").textContent =
            getValue(".data-delivery") || "Chưa xác định";

        document.getElementById("modalCreatedAt").textContent =
            getValue(".data-date");

        document.getElementById("modalTotalAmount").textContent =
            getValue(".data-total") + " ₫";

        // Hiển thị trạng thái
        const statusElement =
            document.getElementById("modalOrderStatus");

        const statusNames = {
            Pending: "Chờ xác nhận",
            Processing: "Đang chuẩn bị",
            Shipping: "Đang giao",
            Completed: "Hoàn thành",
            Cancelled: "Đã hủy"
        };

        statusElement.textContent =
            statusNames[status] || status;

        // Hiển thị danh sách sản phẩm
        const productContainer =
            document.getElementById("modalProductList");

        productContainer.replaceChildren();

        const products = data.querySelectorAll(".data-product");

        products.forEach(product => {

            const title =
                product.querySelector(".product-title").textContent.trim();

            const imageUrl =
                product.querySelector(".product-image").textContent.trim();

            const quantity =
                product.querySelector(".product-quantity").textContent.trim();

            const price =
                product.querySelector(".product-price").textContent.trim();

            const total =
                product.querySelector(".product-total").textContent.trim();

            const productRow = document.createElement("div");
            productRow.className = "modal-product-item";

            const image = document.createElement("img");
            image.className = "modal-product-image";
            image.alt = title;

            if (imageUrl) {
                image.src = imageUrl;
            }

            image.onerror = function () {
                this.style.display = "none";
            };

            const info = document.createElement("div");
            info.className = "modal-product-info";

            const productName = document.createElement("strong");
            productName.textContent = title;

            const productQuantity = document.createElement("span");
            productQuantity.textContent = "Số lượng: " + quantity;

            const productPrice = document.createElement("span");
            productPrice.textContent = "Đơn giá: " + price + " ₫";

            info.append(productName, productQuantity, productPrice);

            const productTotal = document.createElement("strong");
            productTotal.className = "modal-product-total";
            productTotal.textContent = total + " ₫";

            productRow.append(image, info, productTotal);

            productContainer.appendChild(productRow);
        });

        // Xác định nút cập nhật trạng thái
        const button = document.getElementById("modalUpdateButton");
        const newStatusInput = document.getElementById("modalNewStatus");
        const form = document.getElementById("updateOrderStatusForm");

        const paymentMethod = getValue(".data-payment");
        const paymentStatus = getValue(".data-payment-status");

        button.style.display = "none";

        if (status === "Pending") {

            newStatusInput.value = "Processing";
            button.textContent = "Xác nhận đơn hàng";
            button.style.display = "block";

        } else if (status === "Processing") {

            newStatusInput.value = "Shipping";
            button.textContent = "Bàn giao cho đơn vị vận chuyển";
            button.style.display = "block";
        }

        // Không cho xử lý đơn VNPay chưa thanh toán
        if (paymentMethod.toLowerCase() === "vnpay"
            && paymentStatus.toLowerCase() !== "paid") {

            button.style.display = "none";
        }

        // Mở modal
        document.getElementById("orderDetailModal").classList.add("active");

        document.body.style.overflow = "hidden";
    }

    function closeOrderModal() {

        document.getElementById("orderDetailModal")
            .classList.remove("active");

        document.body.style.overflow = "";
    }

    function confirmOrderStatusUpdate() {

        const newStatus =
            document.getElementById("modalNewStatus").value;

        let message = "";

        if (newStatus === "Processing") {
            message =
                "Bạn xác nhận tiếp nhận và bắt đầu xử lý đơn hàng này?";

        } else if (newStatus === "Shipping") {
            message =
                "Bạn xác nhận đã bàn giao đơn hàng cho đơn vị vận chuyển?";
        } else {
            return;
        }

        if (confirm(message)) {
            document.getElementById("updateOrderStatusForm").submit();
        }
    }

    // Đóng modal khi nhấn ra bên ngoài
    document.getElementById("orderDetailModal")
        .addEventListener("click", function (event) {

            if (event.target === this) {
                closeOrderModal();
            }
        });

    // Đóng modal bằng phím ESC
    document.addEventListener("keydown", function (event) {

        if (event.key === "Escape") {
            closeOrderModal();
        }
    });

</script>
</body>
</html>