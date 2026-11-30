<!DOCTYPE html>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MangaZ Seller Center</title> <!-- Google Fonts & Material Symbols Icons -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap"
          rel="stylesheet">
    <link rel="stylesheet"
          href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200"/>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/SellerCenter.css">
</head>

<body> <!-- Layout Wrapper -->
<div class="seller-layout"> <!-- SIDEBAR -->
    <%
        request.setAttribute("activePage", "sellerDashBoard");
    %>
    <jsp:include page="/common/seller_sidebar.jsp"/>
    <main class="main-content"> <!-- Top Bar / Filter Bar -->
        <div id="seller-dashboard-panel">
            <header class="content-header">
                <div class="header-titles">
                    <h2 class="page-title">Bảng điều khiển Người Bán</h2>
                    <p class="page-desc">Tổng hợp kết quả kinh doanh và luồng đấu giá manga thời gian thực</p>
                </div> <!-- Bộ chọn khoảng thời gian -->
                <div class="date-filter-wrapper">
                    <button type="button" class="date-range-selector" id="dateRangeButton">
        <span class="material-symbols-outlined date-icon">
            calendar_today
        </span>
                        <span class="date-text" id="dateRangeText">
            ALL (Từ đầu tới giờ)
        </span>
                        <span class="material-symbols-outlined dropdown-icon">
            expand_more
        </span>
                    </button>

                    <div id="dateRangePopup" class="date-range-popup" hidden>
                        <label for="datePreset">Khoảng thời gian</label>
                        <select id="datePreset">
                            <option value="all">ALL (Từ đầu tới giờ)</option>
                            <option value="today">Hôm nay</option>
                            <option value="7days">7 ngày gần nhất</option>
                            <option value="30days">30 ngày gần nhất</option>
                            <option value="custom">Tùy chọn ngày</option>
                        </select>

                        <div id="customDateFields" hidden>
                            <label for="startDate">Từ ngày</label>
                            <input type="date" id="startDate">

                            <label for="endDate">Đến ngày</label>
                            <input type="date" id="endDate">
                        </div>

                        <button type="button" id="applyDateFilter">
                            Áp dụng
                        </button>
                    </div>
                </div>
            </header> <!-- KPI Summary Cards -->
            <div>
                <section class="kpi-grid"> <!-- Card 1 -->
                    <div class="kpi-card">
                        <div class="kpi-card-header"><span class="kpi-label">TỔNG DOANH THU</span> <span
                                class="kpi-icon-badge blue"> <span class="material-symbols-outlined">payments</span>
                                </span>
                        </div>
                        <div class="kpi-value">
                            <span id="totalRevenue">0</span>
                            <span class="currency">₫</span>
                        </div>
                        <%--                        <div class="kpi-subtext positive"> <span--%>
                        <%--                                class="material-symbols-outlined trend-icon">trending_up</span> <span>+14.2% so với--%>
                        <%--                                    tháng--%>
                        <%--                                    trước</span></div>--%>
                    </div>
                    <div class="kpi-card">
                        <div class="kpi-card-header"><span class="kpi-label">ĐƠN HÀNG HOÀN TẤT</span> <span
                                class="kpi-icon-badge sky"> <span class="material-symbols-outlined">task_alt</span>
                                </span>
                        </div>
                        <div class="kpi-value">
                            <span id="completedOrders">0</span>
                            <span class="unit">đơn</span>
                        </div>
                        <!-- <div class="kpi-subtext positive">
                    <span
                        class="material-symbols-outlined trend-icon">trending_up</span> <span>+8.5% • Tỉ lệ giao
                        thành công 98%</span>
                    </div> -->
                    </div>
                    <div class="kpi-card">
                        <div class="kpi-card-header"><span class="kpi-label">ĐƠN HÀNG ĐANG ĐƯỢC CHUẨN BỊ</span> <span
                                class="kpi-icon-badge purple"> <span class="material-symbols-outlined ">
                                        box
                                    </span> </span>
                        </div>
                        <%--                        <div class="kpi-card-header"><span class="kpi-label">ĐƠN HÀNG ĐANG XỬ LÝ</span> <span--%>
                        <%--                                class="kpi-icon-badge amber"> <span class="material-symbols-outlined ">--%>
                        <%--                                        priority_high--%>
                        <%--                                    </span> </span>--%>
                        <%--                        </div>--%>
                        <div class="kpi-value">
                            <span id="processingOrders">0</span>
                            <span class="unit">đơn</span>
                        </div>
                        <!-- <div class="kpi-subtext positive">
                    <span
                        class="material-symbols-outlined trend-icon">trending_up</span> <span>+8.5% • Tỉ lệ giao
                        thành công 98%</span>
                    </div> -->
                    </div>
                    <!-- Card 3 -->
                    <div class="kpi-card">
                        <div class="kpi-card-header"><span class="kpi-label">ĐẤU GIÁ ĐANG DIỄN RA</span> <span
                                class="kpi-icon-badge red"> <span class="material-symbols-outlined">gavel</span>
                                </span>
                        </div>
                        <div class="kpi-value-inline"> <span class="kpi-value">8 <span
                                class="unit">phiên</span></span>
                        </div>
                        <div class="kpi-subtext neutral"> <span
                                class="material-symbols-outlined trend-icon">schedule</span>
                            <span>2 phiên sắp kết thúc trong 1h</span>
                        </div>
                    </div> <!-- Card 4 -->

                    <!-- <div class="kpi-card">
                <div class="kpi-card-header"> <span class="kpi-label">ĐÁNH GIÁ TÍCH CỰC</span> <span
                        class="kpi-icon-badge amber"> <span class="material-symbols-outlined">thumb_up</span>
                    </span>
                </div>
                <div class="kpi-value">99.4%</div>
                <div class="kpi-subtext amber-text"> <span class="material-symbols-outlined star-icon">star</span>
                    <span>Từ 318 lượt nhận xét</span> </div>
                </div> -->
                </section> <!-- Charts Section (Side-by-side) -->
                <section class="charts-grid"> <!-- BIỂU ĐỒ CỘT: Doanh thu theo thời gian -->
                    <div class="dashboard-panel bar-chart-panel">
                        <div class="panel-header">
                            <div>
                                <h3 class="panel-title">Doanh thu theo thời gian</h3>
                                <p class="panel-subtitle">Phân tích dòng tiền giữa Bán thẳng Manga &amp; Đấu giá</p>
                            </div> <!-- Legend trên biểu đồ cột -->
                            <div class="bar-chart-legend"> <span class="legend-item"> <span
                                    class="dot bar-primary"></span>
                                        <span>Bán thẳng manga</span> </span> <span class="legend-item"> <span
                                    class="dot bar-secondary"></span> <span>Đấu giá manga</span> </span></div>
                        </div> <!-- Chart Area -->
                        <div class="chart-canvas">
                            <div class="y-axis"><span>30M ₫</span> <span>20M ₫</span> <span>10M ₫</span> <span>0M
                                        ₫</span>
                            </div>
                            <div class="bars-container">
                                <div class="grid-line" style="bottom: 0%;"></div>
                                <div class="grid-line" style="bottom: 33.3%;"></div>
                                <div class="grid-line" style="bottom: 66.6%;"></div>
                                <div class="grid-line" style="bottom: 100%;"></div> <!-- Cột Tuần 1 -->
                                <div class="bar-group">
                                    <div class="bar bar-primary" style="height: 43%;" title="Bán thẳng: 13M"></div>
                                    <div class="bar bar-secondary" style="height: 27%;" title="Đấu giá: 8M"></div>
                                    <span class="x-label">Tuần 1</span>
                                </div> <!-- Cột Tuần 2 -->
                                <div class="bar-group">
                                    <div class="bar bar-primary" style="height: 56%;" title="Bán thẳng: 17M"></div>
                                    <div class="bar bar-secondary" style="height: 40%;" title="Đấu giá: 12M"></div>
                                    <span class="x-label">Tuần 2</span>
                                </div> <!-- Cột Tuần 3 (Peak) -->
                                <div class="bar-group highlight">
                                    <div class="bar bar-primary" style="height: 75%;" title="Bán thẳng: 22.5M">
                                    </div>
                                    <div class="bar bar-secondary" style="height: 65%;" title="Đấu giá: 19.5M">
                                    </div>
                                    <span class="x-label">Tuần 3 ★</span>
                                </div> <!-- Cột Tuần 4 -->
                                <div class="bar-group">
                                    <div class="bar bar-primary" style="height: 50%;" title="Bán thẳng: 15M"></div>
                                    <div class="bar bar-secondary" style="height: 44%;" title="Đấu giá: 13M"></div>
                                    <span class="x-label">Tuần 4</span>
                                </div> <!-- Cột Dự phòng -->
                                <div class="bar-group forecast">
                                    <div class="bar bar-primary striped" style="height: 35%;" title="Dự kiến: 10M">
                                    </div>
                                    <div class="bar bar-secondary striped" style="height: 25%;" title="Dự kiến: 7M">
                                    </div>
                                    <span class="x-label">Dự phòng</span>
                                </div>
                            </div>
                        </div>
                        <div class="panel-footer-summary"><span>Tổng cơ cấu doanh thu tháng này:</span> <strong>Bán
                            lẻ:
                            55.400.000₫ (65.5%)</strong> <span class="separator">|</span> <strong>Đấu giá:
                            29.100.000₫
                            (34.5%)</strong></div>
                    </div> <!-- BIỂU ĐỒ TRÒN: Cơ cấu trạng thái đơn hàng -->
                    <div class="dashboard-panel donut-chart-panel">
                        <div class="panel-header">
                            <div>
                                <h3 class="panel-title">Thống kê đơn hàng</h3>
                                <p class="panel-subtitle">Tổng số: 218 đơn</p>
                            </div> <!-- Nút chuyển đổi % và Số lượng theo yêu cầu -->
                            <div class="toggle-mode-group">
                                <button class="btn-toggle active" id="btnPercent">% Tỉ
                                    lệ
                                </button>
                                <button class="btn-toggle" id="btnCount">Số lượng</button>
                            </div>
                        </div> <!-- Donut Graphic Container -->
                        <div class="donut-display-wrapper">
                            <div class="donut-chart-svg-container"> <!-- SVG Donut Chart 5 Phân khúc màu -->
                                <svg
                                        class="donut-svg" viewBox="0 0 160 160"> <!-- Vòng nền xám nhẹ -->
                                    <circle cx="80" cy="80" r="58" class="donut-bg-track"/>
                                    <!-- Hoàn tất: 54% (Xanh ngọc / Emerald) -->
                                    <circle cx="80" cy="80" r="58" class="donut-segment segment-complete"
                                            stroke-dasharray="196.7 364.4" stroke-dashoffset="0"/>
                                    <!-- Đang giao: 18% (Tím chàm / Indigo) -->
                                    <circle cx="80" cy="80" r="58" class="donut-segment segment-shipping"
                                            stroke-dasharray="65.6 364.4" stroke-dashoffset="-196.7"/>
                                    <!-- Chờ gửi hàng: 14% (Xanh dương / Cyan-Blue) -->
                                    <circle cx="80" cy="80" r="58" class="donut-segment segment-pending-ship"
                                            stroke-dasharray="51.0 364.4" stroke-dashoffset="-262.3"/>
                                    <!-- Chờ xác nhận: 8% (Cam vàng / Amber) -->
                                    <circle cx="80" cy="80" r="58" class="donut-segment segment-pending-confirm"
                                            stroke-dasharray="29.1 364.4" stroke-dashoffset="-313.3"/>
                                    <!-- Đã hủy: 6% (Đỏ san hô / Coral-Red) -->
                                    <circle cx="80" cy="80" r="58" class="donut-segment segment-cancelled"
                                            stroke-dasharray="21.9 364.4" stroke-dashoffset="-342.4"/>
                                </svg> <!-- Tâm vòng tròn -->
                                <div class="donut-center-info"> <span class="donut-center-val"
                                                                      id="centerStatValue">54%</span> <span
                                        class="donut-center-lbl">Hoàn
                                            tất</span>
                                </div>
                            </div>
                        </div>
                        <ul class="donut-legend-list">
                            <li class="legend-row"> <span class="legend-mark-group"> <span
                                    class="dot-status bg-complete"></span> <span class="status-name">Hoàn
                                            tất</span>
                                    </span> <span class="status-data val-percent">54%</span> <span
                                    class="status-data val-count hidden">118 đơn</span></li>
                            <li class="legend-row"> <span class="legend-mark-group"> <span
                                    class="dot-status bg-shipping"></span> <span class="status-name">Đang
                                            giao</span>
                                    </span> <span class="status-data val-percent">18%</span> <span
                                    class="status-data val-count hidden">39 đơn</span></li>
                            <li class="legend-row"> <span class="legend-mark-group"> <span
                                    class="dot-status bg-pending-ship"></span> <span class="status-name">Chờ gửi
                                            hàng</span> </span> <span class="status-data val-percent">14%</span> <span
                                    class="status-data val-count hidden">31 đơn</span></li>
                            <li class="legend-row"> <span class="legend-mark-group"> <span
                                    class="dot-status bg-pending-confirm"></span> <span class="status-name">Chờ
                                            xác
                                            nhận</span> </span> <span class="status-data val-percent">8%</span> <span
                                    class="status-data val-count hidden">17 đơn</span></li>
                            <li class="legend-row"> <span class="legend-mark-group"> <span
                                    class="dot-status bg-cancelled"></span> <span class="status-name">Đã
                                            hủy</span>
                                    </span> <span class="status-data val-percent">6%</span> <span
                                    class="status-data val-count hidden">13 đơn</span></li>
                        </ul>
                    </div>
                </section>
                <!-- <section class="dashboard-panel orders-panel">
                    <div class="panel-header table-panel-header">
                        <div class="table-title-area">
                            <h3 class="panel-title">Đơn hàng gần đây</h3> <span class="badge-accent">5 đơn mới
                                nhất</span>
                        </div>
                        <div class="table-actions">
                            <div class="table-filter-tabs"> <button class="filter-tab active">Tất cả</button>
                                <button class="filter-tab">Mua ngay</button> <button class="filter-tab">Đấu giá
                                    thắng</button>
                            </div> <button class="btn-secondary"> <span
                                    class="material-symbols-outlined">download</span>
                                <span>Xuất Excel</span> </button> <a href="#" class="link-view-all">Xem tất cả
                                &rsaquo;</a>
                        </div>
                    </div>
                    <div class="table-responsive">
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th>MÃ ĐƠN</th>
                                    <th>TRUYỆN TRANH / SẢN PHẨM</th>
                                    <th>NGƯỜI MUA</th>
                                    <th>NGÀY ĐẶT</th>
                                    <th>GIÁ TRỊ ĐƠN</th>
                                    <th>TRẠNG THÁI</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td class="order-code">#ORD-99824</td>
                                    <td class="product-cell"> <span class="product-type-tag auction">Đấu giá</span>
                                        <div class="product-desc"> <span class="product-title">One Piece Tập 1 (Bản
                                                in đầu
                                                1997 - Japan)</span> <span class="product-sub">Tình trạng: Near Mint
                                                9.4 •
                                                Kèm bìa lót gốc</span> </div>
                                    </td>
                                    <td class="buyer-name">Phạm Hoàng Minh</td>
                                    <td class="order-date">10 phút trước</td>
                                    <td class="order-amount highlight-price">3.250.000 ₫</td>
                                    <td><span class="tag-status status-pending">Chờ xác nhận</span></td>
                                </tr>
                                <tr>
                                    <td class="order-code">#ORD-99818</td>
                                    <td class="product-cell"> <span class="product-type-tag direct">Mua ngay</span>
                                        <div class="product-desc"> <span class="product-title">Trọn bộ Slam Dunk
                                                Deluxe
                                                Boxset 24 tập</span> <span class="product-sub">Nguyên màng co Seal •
                                                NXB Kim
                                                Đồng</span> </div>
                                    </td>
                                    <td class="buyer-name">Lê Quang Hải</td>
                                    <td class="order-date">2 giờ trước</td>
                                    <td class="order-amount">1.850.000 ₫</td>
                                    <td><span class="tag-status status-shipping">Đang giao</span></td>
                                </tr>
                                <tr>
                                    <td class="order-code">#ORD-99805</td>
                                    <td class="product-cell"> <span class="product-type-tag auction">Đấu giá</span>
                                        <div class="product-desc"> <span class="product-title">Dragon Ball Tập 42 -
                                                Chữ ký
                                                tác giả Akira Toriyama</span> <span class="product-sub">Chứng thư
                                                giám định
                                                CGC Authentic</span> </div>
                                    </td>
                                    <td class="buyer-name">Trần Đình Bảo</td>
                                    <td class="order-date">Hôm qua, 18:30</td>
                                    <td class="order-amount highlight-price">12.500.000 ₫</td>
                                    <td><span class="tag-status status-complete">Hoàn tất</span></td>
                                </tr>
                                <tr>
                                    <td class="order-code">#ORD-99792</td>
                                    <td class="product-cell"> <span class="product-type-tag direct">Mua ngay</span>
                                        <div class="product-desc"> <span class="product-title">Jujutsu Kaisen Vol 0
                                                - Bản
                                                bìa áo đặc biệt Anime Expo</span> <span class="product-sub">Mới 100%
                                                • Quà
                                                tặng kèm bookmark kim loại</span> </div>
                                    </td>
                                    <td class="buyer-name">Nguyễn Thảo My</td>
                                    <td class="order-date">Hôm qua, 14:15</td>
                                    <td class="order-amount">450.000 ₫</td>
                                    <td><span class="tag-status status-complete">Hoàn tất</span></td>
                                </tr>
                                <tr>
                                    <td class="order-code">#ORD-99781</td>
                                    <td class="product-cell"> <span class="product-type-tag direct">Mua ngay</span>
                                        <div class="product-desc"> <span class="product-title">Berserk Deluxe
                                                Edition Vol
                                                1-3 (Tiếng Anh, Bìa da)</span> <span class="product-sub">Dark Horse
                                                Comics •
                                                Khổ lớn</span> </div>
                                    </td>
                                    <td class="buyer-name">Đặng Tuấn Kiệt</td>
                                    <td class="order-date">28/10/2023</td>
                                    <td class="order-amount">2.100.000 ₫</td>
                                    <td><span class="tag-status status-cancelled">Đã hủy</span></td>
                                </tr>
                            </tbody>
                        </table>
                    </div>

                </section> -->
            </div>
        </div>
    </main>
</div>
<!-- Script nhỏ điều khiển toggle % và Số lượng trên biểu đồ tròn -->
<script>
    const btnPercent = document.getElementById('btnPercent');
    const btnCount = document.getElementById('btnCount');
    const percentVals = document.querySelectorAll('.val-percent');
    const countVals = document.querySelectorAll('.val-count');
    const centerStat = document.getElementById('centerStatValue');
    const centerLabel = document.querySelector('.donut-center-lbl');
    const chartSubtitle = document.querySelector('.donut-chart-panel .panel-subtitle');
    const circumference = 2 * Math.PI * 58;
    const chartSegments = [
        {
            key: 'Completed',
            selector: '.segment-complete',
            name: 'Hoàn tất'
        },
        {
            key: 'Shipping',
            selector: '.segment-shipping',
            name: 'Đang giao'
        },
        {
            key: 'Processing',
            selector: '.segment-pending-ship',
            name: 'Chờ gửi hàng'
        },
        {
            key: 'Pending',
            selector: '.segment-pending-confirm',
            name: 'Chờ xác nhận'
        },
        {
            key: 'Cancelled',
            selector: '.segment-cancelled',
            name: 'Đã hủy'
        }
    ];

    let currentStatuses = {
        Completed: 0,
        Shipping: 0,
        Processing: 0,
        Pending: 0,
        Cancelled: 0
    };

    let showingPercent = true;
    let selectedStatus = 'Completed';

    function updateDonutChart(statuses) {
        currentStatuses = statuses;

        const total = chartSegments.reduce(function (sum, segment) {
            return sum + Number(statuses[segment.key] || 0);
        }, 0);

        if (chartSubtitle) {
            chartSubtitle.textContent = 'Tổng số: ' + total + ' đơn';
        }

        let offset = 0;

        chartSegments.forEach(function (segment) {
            const count = Number(statuses[segment.key] || 0);
            const percent = total > 0 ? count / total * 100 : 0;
            const length = circumference * percent / 100;

            const circle = document.querySelector(segment.selector);

            if (circle) {
                circle.setAttribute(
                    'stroke-dasharray',
                    length + ' ' + (circumference - length)
                );

                circle.setAttribute('stroke-dashoffset', -offset);
            }

            offset += length;

            const index = chartSegments.indexOf(segment);
            const row = document.querySelectorAll('.donut-legend-list .legend-row')[index];

            if (row) {
                row.querySelector('.val-percent').textContent =
                    percent.toFixed(1).replace('.0', '') + '%';

                row.querySelector('.val-count').textContent = count + ' đơn';
            }
        });

        updateCenterStat();
    }

    function updateCenterStat() {
        const total = chartSegments.reduce(function (sum, segment) {
            return sum + Number(currentStatuses[segment.key] || 0);
        }, 0);

        const count = Number(currentStatuses[selectedStatus] || 0);
        const percent = total > 0 ? count / total * 100 : 0;

        const selected = chartSegments.find(function (segment) {
            return segment.key === selectedStatus;
        });

        if (centerStat) {
            centerStat.textContent = showingPercent
                ? percent.toFixed(1).replace('.0', '') + '%'
                : String(count);
        }

        if (centerLabel && selected) {
            centerLabel.textContent = selected.name;
        }
    }

    btnPercent.addEventListener('click', function () {
        showingPercent = true;

        btnPercent.classList.add('active');
        btnCount.classList.remove('active');

        percentVals.forEach(function (el) {
            el.classList.remove('hidden');
        });

        countVals.forEach(function (el) {
            el.classList.add('hidden');
        });

        updateCenterStat();
    });

    btnCount.addEventListener('click', function () {
        showingPercent = false;

        btnCount.classList.add('active');
        btnPercent.classList.remove('active');

        percentVals.forEach(function (el) {
            el.classList.add('hidden');
        });

        countVals.forEach(function (el) {
            el.classList.remove('hidden');
        });

        updateCenterStat();
    });
</script>
<script>
    const contextPath = '${pageContext.request.contextPath}';

    async function loadDashboard(startDate = '', endDate = '') {
        const params = new URLSearchParams();
        // Không có ngày nghĩa là ALL.
        if (startDate && endDate) {
            params.set('startDate', startDate);
            params.set('endDate', endDate);
        }
        const query = params.toString();
        const url = contextPath + '/seller/dashboard-data'
            + (query ? '?' + query : '');
        try {
            const response = await fetch(url, {
                method: 'GET',
                headers: {
                    'Accept': 'application/json'
                }
            });
            const data = await response.json();
            if (!response.ok) {
                throw new Error(data.error || 'Không thể tải dữ liệu.');
            }

            // Cập nhật các thẻ KPI.
            const revenueElement = document.getElementById('totalRevenue');
            const completedElement = document.getElementById('completedOrders');
            const processingElement = document.getElementById('processingOrders');

            if (revenueElement) {
                revenueElement.textContent =
                    Number(data.totalRevenue).toLocaleString('vi-VN');
            }

            if (completedElement) {
                completedElement.textContent = data.completedOrders;
            }

            if (processingElement) {
                processingElement.textContent = data.processingOrders;
            }

            // Dữ liệu biểu đồ tròn.
            if (typeof updateDonutChart === 'function') {
                updateDonutChart(data.statuses);
            }

        } catch (error) {
            console.error('Dashboard:', error);
            alert(error.message || 'Có lỗi khi tải dữ liệu dashboard.');
        }
    }

    document.addEventListener('DOMContentLoaded', function () {
        const dateButton = document.getElementById('dateRangeButton');
        const datePopup = document.getElementById('dateRangePopup');
        const datePreset = document.getElementById('datePreset');
        const customFields = document.getElementById('customDateFields');
        const startInput = document.getElementById('startDate');
        const endInput = document.getElementById('endDate');
        const applyButton = document.getElementById('applyDateFilter');
        const dateText = document.getElementById('dateRangeText');

        function formatDate(date) {
            const year = date.getFullYear();
            const month = String(date.getMonth() + 1).padStart(2, '0');
            const day = String(date.getDate()).padStart(2, '0');

            return year + '-' + month + '-' + day;
        }

        function updateDateText(start, end, preset) {
            if (preset === 'all') {
                dateText.textContent = 'ALL (Từ đầu tới giờ)';
            } else if (preset === 'today') {
                dateText.textContent = 'Hôm nay';
            } else if (preset === '7days') {
                dateText.textContent = '7 ngày gần nhất';
            } else if (preset === '30days') {
                dateText.textContent = '30 ngày gần nhất';
            } else {
                dateText.textContent = start + ' → ' + end;
            }
        }

        dateButton.addEventListener('click', function (event) {
            event.stopPropagation();
            datePopup.hidden = !datePopup.hidden;
        });

        datePopup.addEventListener('click', function (event) {
            event.stopPropagation();
        });

        document.addEventListener('click', function () {
            datePopup.hidden = true;
        });

        datePreset.addEventListener('change', function () {
            customFields.hidden = datePreset.value !== 'custom';
        });

        applyButton.addEventListener('click', function () {
            const preset = datePreset.value;
            const today = new Date();

            let start;
            let end = formatDate(today);

            if (preset === 'all') {
                updateDateText('', '', 'all');
                datePopup.hidden = true;
                loadDashboard();
                return;
            }

            if (preset === 'today') {
                start = end;
            } else if (preset === '7days' || preset === '30days') {
                const days = preset === '7days' ? 6 : 29;
                const startDate = new Date(today);

                startDate.setDate(startDate.getDate() - days);
                start = formatDate(startDate);
            } else {
                start = startInput.value;
                end = endInput.value;

                if (!start || !end) {
                    alert('Vui lòng chọn đủ ngày bắt đầu và kết thúc.');
                    return;
                }

                if (start > end) {
                    alert('Ngày bắt đầu không được sau ngày kết thúc.');
                    return;
                }
            }

            updateDateText(start, end, preset);
            datePopup.hidden = true;
            loadDashboard(start, end);
        });

        // Tải số liệu thực tế ngay khi mở giao diện.
        loadDashboard();
    });

</script>
</body>

</html>