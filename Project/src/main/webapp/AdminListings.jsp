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
                                                <span class="category-primary-title">${listing.title}</span>
                                                <c:choose>
                                                    <c:when test="${listing.listingType == 'Auction'}">
                                                        <span style="display:inline-block; margin-left:6px; padding:2px 8px; border-radius:999px; font-size:11px; font-weight:700; background:#fef3c7; color:#b45309;">
                                                            Đấu giá (Bước giá: <fmt:formatNumber value="${listing.bidIncrement}" pattern="#,##0"/>₫)
                                                        </span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span style="display:inline-block; margin-left:6px; padding:2px 8px; border-radius:999px; font-size:11px; font-weight:600; background:#e0e7ff; color:#3730a3;">
                                                            Mua bán
                                                        </span>
                                                    </c:otherwise>
                                                </c:choose>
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
                                                <a href="${pageContext.request.contextPath}/product-detail?id=${listing.listingId}"
                                                   target="_blank"
                                                   class="btn-row-action"
                                                   title="Xem chi tiết">
                                                    <span class="material-symbols-outlined">visibility</span>
                                                </a>

                                                <c:if test="${listing.status == 'Pending'}">
                                                    <form action="${pageContext.request.contextPath}/admin/orderListings"
                                                          method="POST" style="display:inline; margin:0;">
                                                        <input type="hidden" name="listingId" value="${listing.listingId}">
                                                        <input type="hidden" name="action" value="approve">
                                                        <button type="submit" class="btn-row-action" title="Duyệt bài đăng" style="color:#16a34a;">
                                                            <span class="material-symbols-outlined">check_circle</span>
                                                        </button>
                                                    </form>

                                                    <form action="${pageContext.request.contextPath}/admin/orderListings"
                                                          method="POST" style="display:inline; margin:0;"
                                                          onsubmit="return confirm('Xác nhận từ chối bài đăng này?');">
                                                        <input type="hidden" name="listingId" value="${listing.listingId}">
                                                        <input type="hidden" name="action" value="reject">
                                                        <button type="submit" class="btn-row-action" title="Từ chối bài đăng" style="color:#dc2626;">
                                                            <span class="material-symbols-outlined">cancel</span>
                                                        </button>
                                                    </form>
                                                </c:if>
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
</body>
</html>