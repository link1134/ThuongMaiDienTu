<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý đơn hàng - MangaVault Admin</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap"
          rel="stylesheet">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/AdminListingManager.css">
</head>

<body class="site-body">
<main class="admin-page-container">
    <div class="admin-layout-grid">
        <%
            request.setAttribute("activePage", "adminListings");
        %>
        <jsp:include page="/common/admin_sidebar.jsp"/>
        <section class="admin-main-content">
            <div class="admin-page-header">
                <div class="admin-header-titles">
                    <h1 class="admin-page-title">Quản lý bài đăng</h1>
                    <p class="admin-page-subtitle">
                        Xem, duyệt hoặc chỉnh sửa trạng thái của bài đăng bán và bài đăng đấu giá
                    </p>
                </div>
            </div>
            <c:if test="${not empty sessionScope.listingMessage}">
                <div class="alert alert-success">
                        ${sessionScope.listingMessage}
                </div>
                <c:remove var="listingMessage" scope="session"/>
            </c:if>

            <c:if test="${not empty sessionScope.listingError}">
                <div class="alert alert-danger">
                        ${sessionScope.listingError}
                </div>
                <c:remove var="listingError" scope="session"/>
            </c:if>
            <div class="admin-metrics-grid"> <!-- KPI 1 -->
                <div class="metric-kpi-card">
                    <div class="metric-info-col"><span class="metric-kpi-label">Số lượng bài bán</span>
                        <span class="metric-kpi-value">${totalSaleListings} bài</span>
                    </div>
                    <div class="metric-icon-box"><span class="material-symbols-outlined">shopping_cart</span></div>
                </div> <!-- KPI 2 -->
                <div class="metric-kpi-card">
                    <div class="metric-info-col"><span class="metric-kpi-label">Số Lượng bài đấu giá</span>
                        <span class="metric-kpi-value">${totalAuctionListings} bài</span>
                    </div>
                    <div class="metric-icon-box green-box"><span class="material-symbols-outlined">gavel</span>
                    </div>
                </div>
                <div class="metric-kpi-card">
                    <div class="metric-info-col"><span class="metric-kpi-label">Số Lượng bài cần duyệt</span>
                        <span class="metric-kpi-value">${totalNeedsApproval} bài</span>
                    </div>
                    <div class="metric-icon-box green-box"><span class="material-symbols-outlined">check</span>
                    </div>
                </div>


            </div> <!-- Tabs Phân Loại & Bộ Lọc Tìm Kiếm -->


            <!-- Thanh phân loại và công cụ -->
            <div class="admin-toolbar-row">
                <div class="category-tabs-group">
                    <a href="${pageContext.request.contextPath}/admin/orderListings?listingType=ALL&status=${param.status}"
                       class="tab-category-btn ${empty param.listingType || param.listingType == 'ALL' ? 'active' : ''}">
                        <span class="material-symbols-outlined" style="font-size:16px;">format_list_bulleted</span>
                        <span>Tất cả</span>
                    </a>

                    <a href="${pageContext.request.contextPath}/admin/orderListings?listingType=Sale&status=${param.status}"
                       class="tab-category-btn ${param.listingType == 'Sale' ? 'active' : ''}">
                        <span class="material-symbols-outlined" style="font-size:16px;">sell</span>
                        <span>Mua bán</span>
                    </a>

                    <a href="${pageContext.request.contextPath}/admin/orderListings?listingType=Auction&status=${param.status}"
                       class="tab-category-btn ${param.listingType == 'Auction' ? 'active' : ''}">
                        <span class="material-symbols-outlined" style="font-size:16px;">gavel</span>
                        <span>Đấu giá</span>
                    </a>
                </div>

                <div class="search-filter-cluster">
                    <form action="${pageContext.request.contextPath}/admin/orderListings"
                          method="GET">

                        <input type="hidden" name="listingType"
                               value="${empty param.listingType ? 'ALL' : param.listingType}">

                        <select name="status"
                                class="admin-select-control"
                                onchange="this.form.submit()">

                            <option value="ALL"
                            ${empty param.status || param.status == 'ALL' ? 'selected' : ''}>
                                Tất cả
                            </option>

                            <option value="Pending"
                            ${param.status == 'Pending' ? 'selected' : ''}>
                                Cần duyệt
                            </option>
                        </select>
                    </form>
                </div>
            </div>

            <!-- Bảng dữ liệu bài đăng -->
            <div class="admin-table-card">
                <div class="table-responsive-wrapper">
                    <table class="admin-data-table">
                        <thead>
                        <tr>
                            <th>ID</th>
                            <th>TÊN NGƯỜI BÁN</th>
                            <th>TÊN BÀI ĐĂNG</th>
                            <th>GIÁ</th>
                            <th>NGÀY ĐĂNG</th>
                            <th class="col-status-fixed">TRẠNG THÁI</th>
                            <th></th>
                        </tr>
                        </thead>

                        <tbody>
                        <c:choose>
                            <c:when test="${not empty listings}">
                                <c:forEach var="listing" items="${listings}">
                                    <tr>
                                        <!-- ID -->
                                        <td>
                                <span class="category-code-tag">
                                    #${listing.listingId}
                                </span>
                                        </td>

                                        <!-- Người bán -->
                                        <td>
                                <span class="category-primary-title">
                                        ${listing.sellerName}
                                </span>
                                        </td>

                                        <!-- Tên bài đăng -->
                                        <td>
                                            <div class="category-name-cell">
                                    <span class="category-primary-title">
                                            ${listing.title}
                                    </span>
                                            </div>
                                        </td>

                                        <!-- Giá -->
                                        <td>
                                <span class="master-count-val">
                                    <fmt:formatNumber value="${listing.price}"
                                                      type="number"
                                                      groupingUsed="true"/>₫
                                </span>
                                        </td>

                                        <!-- Ngày đăng -->
                                        <td>
    <span class="master-count-val">
            ${listing.createdAtText}
    </span>
                                        </td>
                                        <!-- Trạng thái -->
                                        <td class="col-status-fixed">
                                            <c:choose>
                                                <c:when test="${listing.status == 'Active'}">
                                        <span class="status-indicator-badge visible">
                                            <span class="status-dot-bullet"></span>
                                            <span>Đang hoạt động</span>
                                        </span>
                                                </c:when>

                                                <c:when test="${listing.status == 'Pending'}">
                                        <span class="status-indicator-badge pending">
                                            <span class="status-dot-bullet"></span>
                                            <span>Cần duyệt</span>
                                        </span>
                                                </c:when>

                                                <c:when test="${listing.status == 'Rejected'}">
                                        <span class="status-indicator-badge hidden">
                                            <span class="status-dot-bullet"></span>
                                            <span>Đã từ chối</span>
                                        </span>
                                                </c:when>

                                                <c:otherwise>
                                        <span class="status-indicator-badge hidden">
                                            <span class="status-dot-bullet"></span>
                                            <span>${listing.status}</span>
                                        </span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>

                                        <!-- Các chức năng -->
                                        <td>
                                            <div class="action-buttons-cell">
                                                <button type="button"
                                                        class="btn-row-action btn-view-detail"
                                                        title="Xem chi tiết"
                                                        data-listing-id="${listing.listingId}"
                                                        data-listing-code="<c:out value='${listing.listingCode}'/>"
                                                        data-title="<c:out value='${listing.title}'/>"
                                                        data-seller="<c:out value='${listing.sellerName}'/>"
                                                        data-seller-id="${listing.sellerId}"
                                                        data-product-type="<c:out value='${listing.productTypeName}'/>"
                                                        data-listing-type="<c:out value='${listing.listingType}'/>"
                                                        data-condition="<c:out value='${listing.condition}'/>"
                                                        data-price="${listing.price}"
                                                        data-original-price="${listing.originalPrice}"
                                                        data-quantity="${listing.quantity}"
                                                        data-status="${listing.status}"
                                                        data-created-at="<c:out value='${listing.createdAtText}'/>"
                                                        data-short-description="<c:out value='${listing.shortDescription}'/>"
                                                        data-description="<c:out value='${listing.description}'/>"
                                                        data-image-url="<c:out value='${listing.imageUrl}'/>">
                                                    <span class="material-symbols-outlined">visibility</span>
                                                </button>

                                                <c:if test="${listing.status == 'Pending'}">
                                                    <form action="${pageContext.request.contextPath}/admin/approveListing"
                                                          method="POST"
                                                          style="display:inline;">

                                                        <input type="hidden"
                                                               name="listingId"
                                                               value="${listing.listingId}">

                                                        <button type="submit"
                                                                class="btn-row-action"
                                                                title="Duyệt bài đăng"
                                                                onclick="return confirm('Bạn có chắc chắn muốn duyệt bài đăng này?');">

                                                            <span class="material-symbols-outlined">
                                                                                check_circle
                                                                        </span>
                                                        </button>
                                                    </form>
                                                </c:if>

                                                <c:if test="${listing.status == 'Pending'}">
                                                    <form action="${pageContext.request.contextPath}/admin/rejectListing"
                                                          method="POST"
                                                          style="display:inline;">

                                                        <input type="hidden"
                                                               name="listingId"
                                                               value="${listing.listingId}">

                                                        <button type="submit"
                                                                class="btn-row-action"
                                                                title="Từ chối bài đăng"
                                                                onclick="return confirm('Bạn có chắc chắn muốn từ chối bài đăng này?');">

            <span class="material-symbols-outlined">
                cancel
            </span>
                                                        </button>
                                                    </form>
                                                </c:if>
                                                <div id="listingAttributes-${listing.listingId}" hidden>
                                                    <c:forEach var="attribute" items="${listing.productAttributes}">
                                                        <div>
                                                            <div>
                                                                <label>
                                                                    <c:out value="${attribute.attributeName}"/>
                                                                </label>

                                                                <p>
                                                                    <c:choose>
                                                                        <c:when test="${not empty attribute.valueText}">
                                                                            <c:out value="${attribute.valueText}"/>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            Chưa cung cấp
                                                                        </c:otherwise>
                                                                    </c:choose>

                                                                    <c:if test="${not empty attribute.unit}">
                                                                        <c:out value="${attribute.unit}"/>
                                                                    </c:if>
                                                                </p>
                                                            </div>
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
                                    <td colspan="7"
                                        style="text-align:center; padding:30px; color:#94a3b8;">
                                        Không tìm thấy bài đăng nào.
                                    </td>
                                </tr>
                            </c:otherwise>
                        </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>

        </section>
    </div>
</main>
<div id="listingDetailModal" class="listing-modal">
    <div class="listing-modal-content">

        <div class="listing-modal-header">
            <div>
                <h2>Chi tiết bài đăng</h2>
                <p>Thông tin chi tiết sản phẩm của người bán</p>
            </div>

            <button type="button" class="listing-modal-close" id="closeListingModal">
                <span class="material-symbols-outlined">close</span>
            </button>
        </div>

        <div class="listing-modal-body">

            <div class="listing-detail-top">
                <div class="listing-detail-image">
                    <img id="detailImage" src="" alt="Ảnh bài đăng">
                    <div id="detailNoImage">Chưa có hình ảnh</div>
                </div>

                <div class="listing-detail-main">
                    <span id="detailStatus" class="listing-detail-status"></span>
                    <h3 id="detailTitle"></h3>
                    <p>Mã bài đăng: <strong id="detailCode"></strong></p>
                    <p>Người bán: <strong id="detailSeller"></strong></p>
                    <p>Seller ID: <strong id="detailSellerId"></strong></p>
                </div>
            </div>

            <div class="listing-detail-section">
                <h3>Thông tin sản phẩm</h3>

                <div class="listing-detail-grid">
                    <div>
                        <label>Loại sản phẩm</label>
                        <p id="detailProductType"></p>
                    </div>
                    <div>
                        <label>Hình thức đăng</label>
                        <p id="detailListingType"></p>
                    </div>
                    <div>
                        <label>Tình trạng</label>
                        <p id="detailCondition"></p>
                    </div>
                    <div>
                        <label>Số lượng</label>
                        <p id="detailQuantity"></p>
                    </div>
                    <div>
                        <label>Giá bán</label>
                        <p id="detailPrice"></p>
                    </div>
                    <div>
                        <label>Giá gốc</label>
                        <p id="detailOriginalPrice"></p>
                    </div>
                    <div>
                        <label>Ngày đăng</label>
                        <p id="detailCreatedAt"></p>
                    </div>
                </div>
            </div>
            <div class="listing-detail-section">
                <h3>Bảng thông số & tình trạng</h3>

                <div class="listing-detail-grid" id="detailAttributes">
                    <p>Chưa có thuộc tính sản phẩm.</p>
                </div>
            </div>
            <div class="listing-detail-section">
                <h3>Mô tả ngắn</h3>
                <p id="detailShortDescription" class="listing-detail-description"></p>
            </div>

            <div class="listing-detail-section">
                <h3>Mô tả chi tiết</h3>
                <p id="detailDescription" class="listing-detail-description"></p>
            </div>

        </div>

        <div class="listing-modal-footer">
            <button type="button" class="btn-modal-close" id="closeListingModalFooter">
                Đóng
            </button>
        </div>

    </div>
</div>
</body>
<script>
    document.addEventListener("DOMContentLoaded", function () {

        const modal = document.getElementById("listingDetailModal");

        const closeModal = function () {
            modal.classList.remove("show");
        };

        document.querySelectorAll(".btn-view-detail").forEach(function (button) {

            button.addEventListener("click", function () {

                const data = this.dataset;

                function setText(id, value) {
                    document.getElementById(id).textContent =
                        value && value.trim() !== "" ? value : "Chưa có thông tin";
                }

                function formatPrice(value) {
                    if (!value || isNaN(Number(value))) {
                        return "—";
                    }

                    return Number(value).toLocaleString("vi-VN") + " ₫";
                }

                setText("detailTitle", data.title);
                setText("detailCode", data.listingCode);
                setText("detailSeller", data.seller);
                setText("detailSellerId", data.sellerId);
                setText("detailProductType", data.productType);
                setText("detailListingType",
                    data.listingType === "Sale" ? "Bán thường" :
                        data.listingType === "Auction" ? "Đấu giá" : data.listingType
                );
                setText("detailCondition", data.condition);
                setText("detailQuantity", data.quantity);
                setText("detailPrice", formatPrice(data.price));
                setText("detailOriginalPrice", formatPrice(data.originalPrice));
                setText("detailCreatedAt", data.createdAt);
                setText("detailShortDescription", data.shortDescription);
                setText("detailDescription", data.description);
                // Hiển thị thuộc tính động của bài đăng
                const attributeContainer =
                    document.getElementById("detailAttributes");

                attributeContainer.replaceChildren();

                const attributeTemplate = document.getElementById(
                    "listingAttributes-" + data.listingId
                );

                if (attributeTemplate && attributeTemplate.children.length > 0) {

                    Array.from(attributeTemplate.children).forEach(function (item) {
                        attributeContainer.appendChild(item.cloneNode(true));
                    });

                } else {
                    const emptyMessage = document.createElement("p");
                    emptyMessage.textContent = "Chưa có thuộc tính sản phẩm.";
                    attributeContainer.appendChild(emptyMessage);
                }

                const statusElement = document.getElementById("detailStatus");

                const statusNames = {
                    "Pending": "Chờ duyệt",
                    "Active": "Đang hoạt động",
                    "Rejected": "Bị từ chối",
                    "Hidden": "Đã ẩn",
                    "Sold": "Đã bán",
                    "Draft": "Bản nháp",
                    "Cancelled": "Đã hủy"
                };

                statusElement.textContent =
                    statusNames[data.status] || data.status || "Không xác định";

                const image = document.getElementById("detailImage");
                const noImage = document.getElementById("detailNoImage");

                if (data.imageUrl && data.imageUrl.trim() !== "") {
                    image.src = data.imageUrl;
                    image.style.display = "block";
                    noImage.style.display = "none";

                    image.onerror = function () {
                        image.style.display = "none";
                        noImage.style.display = "block";
                    };
                } else {
                    image.removeAttribute("src");
                    image.style.display = "none";
                    noImage.style.display = "block";
                }

                modal.classList.add("show");
            });
        });

        document.getElementById("closeListingModal")
            .addEventListener("click", closeModal);

        document.getElementById("closeListingModalFooter")
            .addEventListener("click", closeModal);

        modal.addEventListener("click", function (event) {
            if (event.target === modal) {
                closeModal();
            }
        });

        document.addEventListener("keydown", function (event) {
            if (event.key === "Escape") {
                closeModal();
            }
        });

    });
</script>
</html>