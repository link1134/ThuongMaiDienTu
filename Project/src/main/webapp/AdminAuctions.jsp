<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Phiên Đấu Giá - MangaVault Admin</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/AdminListingManager.css">

    <style>
        .auction-sub-code {
            display: block;
            font-size: 12px;
            color: #94a3b8;
            margin-top: 2px;
            font-weight: 500;
        }
        .price-highlight-red {
            color: #ef4444;
            font-weight: 700;
            font-size: 14px;
        }
        .badge-auction-active {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
            background: #dcfce7;
            color: #15803d;
        }
        .badge-auction-ended {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
            background: #f1f5f9;
            color: #64748b;
        }
        .badge-auction-pending {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
            background: #fef3c7;
            color: #b45309;
        }
        .btn-close-auction {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 14px;
            border: none;
            border-radius: 999px;
            background: #4f46e5;
            color: #ffffff;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
            transition: background 0.2s;
        }
        .btn-close-auction:hover {
            background: #4338ca;
        }
        .btn-close-auction .material-symbols-outlined {
            font-size: 16px;
        }
        .text-processed {
            font-size: 13px;
            color: #94a3b8;
            font-weight: 500;
        }
    </style>
</head>

<body class="site-body">
<main class="admin-page-container">
    <div class="admin-layout-grid">
        <%
            request.setAttribute("activePage", "adminAuctions");
        %>
        <jsp:include page="/common/admin_sidebar.jsp"/>

        <section class="admin-main-content">
            <div class="admin-page-header">
                <div class="admin-header-titles">
                    <h1 class="admin-page-title">Quản lý Phiên Đấu Giá</h1>
                    <p class="admin-page-subtitle">
                        Theo dõi, quản lý và chốt các phiên đấu giá trên sàn.
                    </p>
                </div>
            </div>

            <c:if test="${not empty sessionScope.auctionMessage}">
                <div class="alert alert-success">${sessionScope.auctionMessage}</div>
                <c:remove var="auctionMessage" scope="session"/>
            </c:if>

            <c:if test="${not empty sessionScope.auctionError}">
                <div class="alert alert-danger">${sessionScope.auctionError}</div>
                <c:remove var="auctionError" scope="session"/>
            </c:if>

            <!-- 3 Thẻ KPI -->
            <div class="admin-metrics-grid">
                <div class="metric-kpi-card">
                    <div class="metric-info-col">
                        <span class="metric-kpi-label">Tổng số phiên</span>
                        <span class="metric-kpi-value">${totalAuctions}</span>
                    </div>
                    <div class="metric-icon-box">
                        <span class="material-symbols-outlined">gavel</span>
                    </div>
                </div>

                <div class="metric-kpi-card">
                    <div class="metric-info-col">
                        <span class="metric-kpi-label">Đang diễn ra</span>
                        <span class="metric-kpi-value">${activeAuctions}</span>
                    </div>
                    <div class="metric-icon-box green-box">
                        <span class="material-symbols-outlined">local_fire_department</span>
                    </div>
                </div>

                <div class="metric-kpi-card">
                    <div class="metric-info-col">
                        <span class="metric-kpi-label">Đã kết thúc</span>
                        <span class="metric-kpi-value">${endedAuctions}</span>
                    </div>
                    <div class="metric-icon-box">
                        <span class="material-symbols-outlined">sports_score</span>
                    </div>
                </div>
            </div>

            <!-- Bảng danh sách phiên đấu giá -->
            <div class="admin-table-card">
                <div style="padding: 20px 24px 8px 24px;">
                    <h3 style="margin: 0; font-size: 16px; font-weight: 700; color: #0f172a;">
                        Danh sách phiên đấu giá
                    </h3>
                    <p style="margin: 4px 0 0 0; font-size: 13px; color: #64748b;">
                        Các phiên đang chạy được ưu tiên hiển thị lên đầu.
                    </p>
                </div>

                <div class="table-responsive-wrapper">
                    <table class="admin-data-table">
                        <thead>
                        <tr>
                            <th>Sản phẩm</th>
                            <th>Người bán</th>
                            <th>Giá hiện tại</th>
                            <th>Người dẫn đầu</th>
                            <th>Kết thúc</th>
                            <th>Trạng thái</th>
                            <th style="text-align: center;">Thao tác</th>
                        </tr>
                        </thead>

                        <tbody>
                        <c:choose>
                            <c:when test="${not empty auctions}">
                                <c:forEach var="item" items="${auctions}">
                                    <tr>
                                        <!-- Sản phẩm & Mã phiên -->
                                        <td>
                                            <a href="${pageContext.request.contextPath}/product-detail?id=${item.listingId}"
                                               target="_blank"
                                               style="text-decoration: none; color: #0f172a; font-weight: 600;">
                                                <c:out value="${item.title}"/>
                                            </a>
                                            <span class="auction-sub-code">Mã phiên: #AUC-${item.auctionId}</span>
                                        </td>

                                        <!-- Người bán -->
                                        <td>
                                            <span style="color: #334155; font-weight: 500;">
                                                <c:out value="${item.sellerName}"/>
                                            </span>
                                        </td>

                                        <!-- Giá hiện tại -->
                                        <td>
                                            <span class="price-highlight-red">
                                                <fmt:formatNumber value="${item.currentPrice}" pattern="#,##0"/> đ
                                            </span>
                                        </td>

                                        <!-- Người dẫn đầu -->
                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty item.leaderName}">
                                                    <span style="color: #0f172a; font-weight: 600;">
                                                        <c:out value="${item.leaderName}"/>
                                                    </span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span style="color: #94a3b8; font-style: italic;">Chưa có</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>

                                        <!-- Thời gian kết thúc -->
                                        <td>
                                            <span style="color: #334155; font-size: 13px;">
                                                <fmt:formatDate value="${item.endTime}" pattern="HH:mm - dd/MM/yyyy"/>
                                            </span>
                                        </td>

                                        <!-- Trạng thái -->
                                        <td>
                                            <c:choose>
                                                <c:when test="${item.auctionStatus == 'Active'}">
                                                    <span class="badge-auction-active">Đang diễn ra</span>
                                                </c:when>
                                                <c:when test="${item.auctionStatus == 'PendingApproval'}">
                                                    <span class="badge-auction-pending">Chờ duyệt</span>
                                                </c:when>
                                                <c:when test="${item.auctionStatus == 'Rejected'}">
                                                    <span class="badge-auction-ended">Đã từ chối</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge-auction-ended">Đã kết thúc</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>

                                        <!-- Thao tác -->
                                        <td style="text-align: center;">
                                            <c:choose>
                                                <c:when test="${item.auctionStatus == 'Active'}">
                                                    <form action="${pageContext.request.contextPath}/admin/auctions"
                                                          method="POST"
                                                          style="display: inline; margin: 0;"
                                                          onsubmit="return confirm('Xác nhận chốt ngay phiên đấu giá #AUC-${item.auctionId}?');">
                                                        <input type="hidden" name="auctionId" value="${item.auctionId}">
                                                        <input type="hidden" name="action" value="close">
                                                        <button type="submit" class="btn-close-auction">
                                                            <span class="material-symbols-outlined">check_circle</span>
                                                            <span>Chốt phiên</span>
                                                        </button>
                                                    </form>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="text-processed">Đã xử lý</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:when>

                            <c:otherwise>
                                <tr>
                                    <td colspan="7" style="text-align: center; padding: 30px; color: #94a3b8;">
                                        Chưa có phiên đấu giá nào trên sàn.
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