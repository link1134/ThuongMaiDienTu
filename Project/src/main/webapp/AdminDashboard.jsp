<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard Thống Kê - MangaVault Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:ital,wght@0,600;0,700;0,800;1,600&family=Plus+Jakarta+Sans:wght@400;500;600;700;800;900&display=swap"
          rel="stylesheet">
    <link rel="stylesheet"
          href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200"/>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/QuanLyNguoiDung.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/AdminDashboard.css">
</head>

<body class="site-body">
<jsp:include page="/common/header.jsp"/>

<main class="admin-page-container">
    <div class="admin-layout-grid">

        <!-- SIDEBAR QUẢN TRỊ -->
        <aside class="admin-sidebar">
            <div class="admin-brand-badge-card">
                <div class="admin-shield-icon-box">
                    <span class="material-symbols-outlined">shield_person</span>
                </div>
                <div class="admin-badge-meta">
                    <span class="admin-badge-title">MangaVault Admin</span>
                    <span class="admin-badge-subtitle">Collector Exchange Portal</span>
                </div>
            </div>

            <div class="admin-nav-card">
                <ul class="admin-nav-list">
                    <li>
                        <a href="${pageContext.request.contextPath}/admin/dashboard" class="admin-nav-item active">
                            <span class="material-symbols-outlined">dashboard</span>
                            <span>Dashboard Thống kê</span>
                        </a>
                    </li>
                    <li>
                        <a href="${pageContext.request.contextPath}/admin/categories" class="admin-nav-item">
                            <span class="material-symbols-outlined">category</span>
                            <span>Quản lý Danh mục</span>
                        </a>
                    </li>
                    <li>
                        <a href="#" class="admin-nav-item">
                            <span class="material-symbols-outlined">menu_book</span>
                            <span>Master Catalog</span>
                        </a>
                    </li>
                    <li>
                        <a href="${pageContext.request.contextPath}/admin/orderManager" class="admin-nav-item">
                            <span class="material-symbols-outlined">local_shipping</span>
                            <span>Quản lý Đơn hàng</span>
                        </a>
                    </li>
                    <li>
                        <a href="${pageContext.request.contextPath}/admin/userManager" class="admin-nav-item">
                            <span class="material-symbols-outlined">group</span>
                            <span>Quản lý Người dùng</span>
                        </a>
                    </li>
                </ul>
            </div>

            <div class="admin-secondary-nav-card">
                <ul class="admin-nav-list">
                    <li>
                        <a href="#" class="admin-nav-item">
                            <span class="material-symbols-outlined">verified</span>
                            <span>Báo cáo kiểm toán</span>
                        </a>
                    </li>
                    <li>
                        <a href="#" class="admin-nav-item">
                            <span class="material-symbols-outlined">settings</span>
                            <span>Cài đặt hệ thống</span>
                        </a>
                    </li>
                </ul>
            </div>
        </aside>

        <!-- NỘI DUNG CHÍNH DASHBOARD -->
        <section class="admin-main-content">
            <!-- Header & Bộ lọc thời gian -->
            <div class="admin-page-header">
                <div class="admin-header-titles">
                    <h1 class="admin-page-title">Dashboard Thống Kê Toàn Sàn</h1>
                    <p style="font-size: 13px; color: var(--color-text-slate-500);">
                        Tổng hợp doanh thu giao dịch, lưu lượng đơn hàng và tăng trưởng hệ thống MangaZ
                    </p>
                </div>

                <div class="date-filter-wrapper">
                    <button type="button" class="date-range-selector" id="dateRangeButton">
                        <span class="material-symbols-outlined date-icon">calendar_today</span>
                        <span id="dateRangeText">ALL (Từ đầu tới giờ)</span>
                        <span class="material-symbols-outlined">expand_more</span>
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

                        <button type="button" id="applyDateFilter">Áp dụng</button>
                    </div>
                </div>
            </div>

            <!-- 4 Thẻ KPI Tổng Quan -->
            <div class="admin-metrics-grid">
                <div class="metric-kpi-card">
                    <div class="metric-info-col">
                        <span class="metric-kpi-label">Tổng doanh thu hoàn tất</span>
                        <span class="metric-kpi-value"><span id="totalRevenue">0</span> ₫</span>
                        <span class="metric-kpi-subtext">
                            <span id="completedOrders">0</span> đơn giao thành công
                        </span>
                    </div>
                    <div class="metric-icon-box emerald-box">
                        <span class="material-symbols-outlined">payments</span>
                    </div>
                </div>

                <div class="metric-kpi-card">
                    <div class="metric-info-col">
                        <span class="metric-kpi-label">Tổng đơn hàng toàn sàn</span>
                        <span class="metric-kpi-value" id="totalOrders">0</span>
                        <span class="metric-kpi-subtext blue-text">
                            <span id="processingOrders">0</span> đơn đang chuẩn bị
                        </span>
                    </div>
                    <div class="metric-icon-box blue-box">
                        <span class="material-symbols-outlined">receipt_long</span>
                    </div>
                </div>

                <div class="metric-kpi-card">
                    <div class="metric-info-col">
                        <span class="metric-kpi-label">Thành viên &amp; Người bán</span>
                        <span class="metric-kpi-value" id="activeUsers">0</span>
                        <span class="metric-kpi-subtext amber-text">
                            <span id="approvedSellers">0</span> người bán đã duyệt
                        </span>
                    </div>
                    <div class="metric-icon-box amber-box">
                        <span class="material-symbols-outlined">group</span>
                    </div>
                </div>

                <div class="metric-kpi-card">
                    <div class="metric-info-col">
                        <span class="metric-kpi-label">Bài đăng đang mở bán</span>
                        <span class="metric-kpi-value" id="activeListings">0</span>
                        <span class="metric-kpi-subtext">
                            <span id="pendingListings">0</span> bài đang chờ duyệt
                        </span>
                    </div>
                    <div class="metric-icon-box">
                        <span class="material-symbols-outlined">inventory_2</span>
                    </div>
                </div>
            </div>

            <!-- Khu vực 2 Biểu đồ (Giống Seller Center) -->
            <section class="charts-grid">
                <!-- Biểu đồ cột: Doanh thu theo thời gian -->
                <div class="dashboard-panel bar-chart-panel">
                    <div class="panel-header">
                        <div>
                            <h3 class="panel-title">Doanh thu toàn sàn theo thời gian</h3>
                            <p class="panel-subtitle">Phân bổ dòng tiền giữa Bán thẳng &amp; Đấu giá (đơn Completed)</p>
                        </div>
                        <div class="bar-chart-legend">
                            <span class="legend-item">
                                <span class="dot bar-primary"></span>
                                <span>Bán thẳng</span>
                            </span>
                            <span class="legend-item">
                                <span class="dot bar-secondary"></span>
                                <span>Đấu giá</span>
                            </span>
                        </div>
                    </div>

                    <div class="chart-canvas">
                        <div class="y-axis" id="revenueYAxis">
                            <span>0 ₫</span>
                            <span>0 ₫</span>
                            <span>0 ₫</span>
                            <span>0 ₫</span>
                        </div>
                        <div class="bars-container" id="revenueBarsContainer">
                            <div class="grid-line" style="bottom: 0%;"></div>
                            <div class="grid-line" style="bottom: 33.3%;"></div>
                            <div class="grid-line" style="bottom: 66.6%;"></div>
                            <div class="grid-line" style="bottom: 100%;"></div>
                        </div>
                    </div>

                    <div class="panel-footer-summary">
                        <span>Cơ cấu doanh thu trong kỳ:</span>
                        <strong>Bán thẳng: <span id="saleRevenueSummary">0 ₫ (0%)</span></strong>
                        <span class="separator">|</span>
                        <strong>Đấu giá: <span id="auctionRevenueSummary">0 ₫ (0%)</span></strong>
                    </div>
                </div>

                <!-- Biểu đồ tròn SVG: Cơ cấu trạng thái đơn hàng -->
                <div class="dashboard-panel donut-chart-panel">
                    <div class="panel-header">
                        <div>
                            <h3 class="panel-title">Thống kê trạng thái đơn hàng</h3>
                            <p class="panel-subtitle" id="donutSubtitle">Tổng số: 0 đơn</p>
                        </div>
                        <div class="toggle-mode-group">
                            <button type="button" class="btn-toggle active" id="btnPercent">% Tỉ lệ</button>
                            <button type="button" class="btn-toggle" id="btnCount">Số lượng</button>
                        </div>
                    </div>

                    <div class="donut-display-wrapper">
                        <div class="donut-chart-svg-container">
                            <svg class="donut-svg" viewBox="0 0 160 160">
                                <circle cx="80" cy="80" r="58" class="donut-bg-track"/>
                                <circle cx="80" cy="80" r="58" class="donut-segment segment-complete"
                                        stroke-dasharray="0 364.4" stroke-dashoffset="0"/>
                                <circle cx="80" cy="80" r="58" class="donut-segment segment-shipping"
                                        stroke-dasharray="0 364.4" stroke-dashoffset="0"/>
                                <circle cx="80" cy="80" r="58" class="donut-segment segment-pending-ship"
                                        stroke-dasharray="0 364.4" stroke-dashoffset="0"/>
                                <circle cx="80" cy="80" r="58" class="donut-segment segment-pending-confirm"
                                        stroke-dasharray="0 364.4" stroke-dashoffset="0"/>
                                <circle cx="80" cy="80" r="58" class="donut-segment segment-cancelled"
                                        stroke-dasharray="0 364.4" stroke-dashoffset="0"/>
                            </svg>
                            <div class="donut-center-info">
                                <span class="donut-center-val" id="centerStatValue">0%</span>
                                <span class="donut-center-lbl" id="centerStatLabel">Hoàn tất</span>
                            </div>
                        </div>
                    </div>

                    <ul class="donut-legend-list">
                        <li class="legend-row" data-status-key="Completed">
                            <span class="legend-mark-group">
                                <span class="dot-status bg-complete"></span>
                                <span class="status-name">Hoàn tất</span>
                            </span>
                            <span class="status-data val-percent">0%</span>
                            <span class="status-data val-count hidden">0 đơn</span>
                        </li>
                        <li class="legend-row" data-status-key="Shipping">
                            <span class="legend-mark-group">
                                <span class="dot-status bg-shipping"></span>
                                <span class="status-name">Đang giao</span>
                            </span>
                            <span class="status-data val-percent">0%</span>
                            <span class="status-data val-count hidden">0 đơn</span>
                        </li>
                        <li class="legend-row" data-status-key="Processing">
                            <span class="legend-mark-group">
                                <span class="dot-status bg-pending-ship"></span>
                                <span class="status-name">Đang chuẩn bị</span>
                            </span>
                            <span class="status-data val-percent">0%</span>
                            <span class="status-data val-count hidden">0 đơn</span>
                        </li>
                        <li class="legend-row" data-status-key="Pending">
                            <span class="legend-mark-group">
                                <span class="dot-status bg-pending-confirm"></span>
                                <span class="status-name">Chờ xác nhận</span>
                            </span>
                            <span class="status-data val-percent">0%</span>
                            <span class="status-data val-count hidden">0 đơn</span>
                        </li>
                        <li class="legend-row" data-status-key="Cancelled">
                            <span class="legend-mark-group">
                                <span class="dot-status bg-cancelled"></span>
                                <span class="status-name">Đã hủy</span>
                            </span>
                            <span class="status-data val-percent">0%</span>
                            <span class="status-data val-count hidden">0 đơn</span>
                        </li>
                    </ul>
                </div>
            </section>

            <!-- Bảng Top Người Bán Doanh Thu Cao Nhất -->
            <div class="admin-table-card">
                <div style="padding: 16px 20px; border-bottom: 1px solid var(--color-border-default); display: flex; justify-content: space-between; align-items: center;">
                    <div>
                        <h3 class="panel-title">Top Người Bán Doanh Thu Cao Nhất</h3>
                        <p class="panel-subtitle">Xếp hạng theo giá trị đơn hàng đã hoàn tất trong kỳ</p>
                    </div>
                </div>
                <div class="table-responsive-wrapper">
                    <table class="admin-data-table">
                        <thead>
                        <tr>
                            <th>HẠNG</th>
                            <th>NGƯỜI BÁN</th>
                            <th>EMAIL LIÊN HỆ</th>
                            <th>SỐ ĐƠN HOÀN TẤT</th>
                            <th>DOANH THU ĐÓNG GÓP</th>
                        </tr>
                        </thead>
                        <tbody id="topSellersBody">
                        <tr>
                            <td colspan="5" style="text-align: center; padding: 24px; color: var(--color-text-slate-400);">
                                Đang tải dữ liệu...
                            </td>
                        </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </section>
    </div>
</main>

<footer class="site-main-footer">
    <div class="footer-inner-shell">
        <div class="footer-legal-bar" style="margin-top: 0; border-top: none; padding-top: 0;">
            <p>© 2025 MangaVault Exchange Inc. Mọi quyền được bảo lưu.</p>
            <p class="footer-security-tags">
                <span>Bảo mật dữ liệu ISO 27001</span>
                <span>•</span>
                <span>Chứng thực chữ ký số SHA-256</span>
            </p>
        </div>
    </div>
</footer>

<script>
    const contextPath = '${pageContext.request.contextPath}';

    // 1. Điều khiển biểu đồ tròn Donut (kế thừa từ SellerCenter)
    const btnPercent = document.getElementById('btnPercent');
    const btnCount = document.getElementById('btnCount');
    const percentVals = document.querySelectorAll('.val-percent');
    const countVals = document.querySelectorAll('.val-count');
    const centerStat = document.getElementById('centerStatValue');
    const centerLabel = document.getElementById('centerStatLabel');
    const chartSubtitle = document.getElementById('donutSubtitle');

    const circumference = 2 * Math.PI * 58;
    const chartSegments = [
        { key: 'Completed', selector: '.segment-complete', name: 'Hoàn tất' },
        { key: 'Shipping', selector: '.segment-shipping', name: 'Đang giao' },
        { key: 'Processing', selector: '.segment-pending-ship', name: 'Đang chuẩn bị' },
        { key: 'Pending', selector: '.segment-pending-confirm', name: 'Chờ xác nhận' },
        { key: 'Cancelled', selector: '.segment-cancelled', name: 'Đã hủy' }
    ];

    let currentStatuses = { Completed: 0, Shipping: 0, Processing: 0, Pending: 0, Cancelled: 0 };
    let showingPercent = true;
    let selectedStatus = 'Completed';

    function updateDonutChart(statuses) {
        currentStatuses = statuses || currentStatuses;
        const total = chartSegments.reduce((sum, seg) => sum + Number(currentStatuses[seg.key] || 0), 0);

        chartSubtitle.textContent = 'Tổng số: ' + total + ' đơn';
        let offset = 0;

        chartSegments.forEach((segment, index) => {
            const count = Number(currentStatuses[segment.key] || 0);
            const percent = total > 0 ? (count / total) * 100 : 0;
            const length = (circumference * percent) / 100;

            const circle = document.querySelector(segment.selector);
            if (circle) {
                circle.setAttribute('stroke-dasharray', length + ' ' + (circumference - length));
                circle.setAttribute('stroke-dashoffset', -offset);
            }
            offset += length;

            const row = document.querySelectorAll('.donut-legend-list .legend-row')[index];
            if (row) {
                row.querySelector('.val-percent').textContent = percent.toFixed(1).replace('.0', '') + '%';
                row.querySelector('.val-count').textContent = count + ' đơn';
            }
        });

        updateCenterStat();
    }

    function updateCenterStat() {
        const total = chartSegments.reduce((sum, seg) => sum + Number(currentStatuses[seg.key] || 0), 0);
        const count = Number(currentStatuses[selectedStatus] || 0);
        const percent = total > 0 ? (count / total) * 100 : 0;
        const selected = chartSegments.find(seg => seg.key === selectedStatus);

        centerStat.textContent = showingPercent
            ? percent.toFixed(1).replace('.0', '') + '%'
            : String(count);

        if (selected) {
            centerLabel.textContent = selected.name;
        }
    }

    document.querySelectorAll('.donut-legend-list .legend-row').forEach(row => {
        row.addEventListener('click', function () {
            selectedStatus = this.dataset.statusKey;
            updateCenterStat();
        });
    });

    btnPercent.addEventListener('click', function () {
        showingPercent = true;
        btnPercent.classList.add('active');
        btnCount.classList.remove('active');
        percentVals.forEach(el => el.classList.remove('hidden'));
        countVals.forEach(el => el.classList.add('hidden'));
        updateCenterStat();
    });

    btnCount.addEventListener('click', function () {
        showingPercent = false;
        btnCount.classList.add('active');
        btnPercent.classList.remove('active');
        percentVals.forEach(el => el.classList.add('hidden'));
        countVals.forEach(el => el.classList.remove('hidden'));
        updateCenterStat();
    });

    // 2. Vẽ động biểu đồ cột doanh thu
    function formatShortMoney(val) {
        if (val >= 1000000) return (val / 1000000).toFixed(1).replace('.0', '') + 'M ₫';
        if (val >= 1000) return Math.round(val / 1000) + 'K ₫';
        return Math.round(val) + ' ₫';
    }

    function renderBarChart(series, saleTotal, auctionTotal) {
        const container = document.getElementById('revenueBarsContainer');
        const yAxis = document.getElementById('revenueYAxis');

        const gridLines = `
            <div class="grid-line" style="bottom: 0%;"></div>
            <div class="grid-line" style="bottom: 33.3%;"></div>
            <div class="grid-line" style="bottom: 66.6%;"></div>
            <div class="grid-line" style="bottom: 100%;"></div>
        `;

        if (!series || series.length === 0) {
            yAxis.innerHTML = '<span>0 ₫</span><span>0 ₫</span><span>0 ₫</span><span>0 ₫</span>';
            container.innerHTML = gridLines + '<div class="chart-empty-state">Chưa có doanh thu hoàn tất trong khoảng thời gian này</div>';
        } else {
            let maxVal = 0;
            series.forEach(item => {
                maxVal = Math.max(maxVal, Number(item.saleRevenue || 0), Number(item.auctionRevenue || 0));
            });
            if (maxVal <= 0) maxVal = 100000;

            yAxis.innerHTML =
                '<span>' + formatShortMoney(maxVal) + '</span>' +
                '<span>' + formatShortMoney(maxVal * 2 / 3) + '</span>' +
                '<span>' + formatShortMoney(maxVal / 3) + '</span>' +
                '<span>0 ₫</span>';

            let barsHtml = gridLines;
            series.forEach(item => {
                const sale = Number(item.saleRevenue || 0);
                const auction = Number(item.auctionRevenue || 0);
                const salePct = Math.min(100, (sale / maxVal) * 100);
                const auctionPct = Math.min(100, (auction / maxVal) * 100);

                barsHtml +=
                    '<div class="bar-group">' +
                    '  <div class="bar bar-primary" style="height:' + salePct + '%;" title="Bán thẳng: ' + sale.toLocaleString('vi-VN') + ' ₫"></div>' +
                    '  <div class="bar bar-secondary" style="height:' + auctionPct + '%;" title="Đấu giá: ' + auction.toLocaleString('vi-VN') + ' ₫"></div>' +
                    '  <span class="x-label">' + item.label + '</span>' +
                    '</div>';
            });
            container.innerHTML = barsHtml;
        }

        const totalRev = Number(saleTotal || 0) + Number(auctionTotal || 0);
        const saleShare = totalRev > 0 ? ((Number(saleTotal || 0) / totalRev) * 100).toFixed(1).replace('.0', '') : 0;
        const auctionShare = totalRev > 0 ? ((Number(auctionTotal || 0) / totalRev) * 100).toFixed(1).replace('.0', '') : 0;

        document.getElementById('saleRevenueSummary').textContent =
            Number(saleTotal || 0).toLocaleString('vi-VN') + ' ₫ (' + saleShare + '%)';
        document.getElementById('auctionRevenueSummary').textContent =
            Number(auctionTotal || 0).toLocaleString('vi-VN') + ' ₫ (' + auctionShare + '%)';
    }

    // 3. Render bảng Top Sellers
    function renderTopSellers(sellers) {
        const tbody = document.getElementById('topSellersBody');
        if (!sellers || sellers.length === 0) {
            tbody.innerHTML = '<tr><td colspan="5" style="text-align:center; padding:24px; color:var(--color-text-slate-400);">Chưa có dữ liệu giao dịch hoàn tất trong kỳ.</td></tr>';
            return;
        }

        tbody.innerHTML = sellers.map((s, idx) => `
            <tr>
                <td><span class="collector-id-code">#\${idx + 1}</span></td>
                <td><strong style="color: var(--color-text-dark);">\${s.sellerName}</strong></td>
                <td style="color: var(--color-text-slate-500);">\${s.email}</td>
                <td>\${s.orderCount} đơn</td>
                <td><strong style="color: #059669;">\${Number(s.revenue).toLocaleString('vi-VN')} ₫</strong></td>
            </tr>
        `).join('');
    }

    // 4. Gọi API lấy dữ liệu Dashboard
    async function loadAdminDashboard(startDate = '', endDate = '') {
        const params = new URLSearchParams();
        if (startDate && endDate) {
            params.set('startDate', startDate);
            params.set('endDate', endDate);
        }

        const url = contextPath + '/admin/dashboard-data' + (params.toString() ? '?' + params.toString() : '');

        try {
            const response = await fetch(url, {
                method: 'GET',
                headers: { 'Accept': 'application/json' }
            });
            const data = await response.json();

            if (!response.ok) {
                throw new Error(data.error || 'Không thể tải dữ liệu thống kê.');
            }

            document.getElementById('totalRevenue').textContent = Number(data.totalRevenue || 0).toLocaleString('vi-VN');
            document.getElementById('completedOrders').textContent = data.completedOrders || 0;
            document.getElementById('totalOrders').textContent = data.totalOrders || 0;
            document.getElementById('processingOrders').textContent = data.processingOrders || 0;
            document.getElementById('activeUsers').textContent = data.activeUsers || 0;
            document.getElementById('approvedSellers').textContent = data.approvedSellers || 0;
            document.getElementById('activeListings').textContent = data.activeListings || 0;
            document.getElementById('pendingListings').textContent = data.pendingListings || 0;

            updateDonutChart(data.statuses);
            renderBarChart(data.revenueSeries, data.saleRevenue, data.auctionRevenue);
            renderTopSellers(data.topSellers);

        } catch (error) {
            console.error('Admin Dashboard Error:', error);
            alert(error.message || 'Có lỗi xảy ra khi tải dữ liệu dashboard.');
        }
    }

    // 5. Bộ lọc ngày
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
            const y = date.getFullYear();
            const m = String(date.getMonth() + 1).padStart(2, '0');
            const d = String(date.getDate()).padStart(2, '0');
            return y + '-' + m + '-' + d;
        }

        dateButton.addEventListener('click', function (e) {
            e.stopPropagation();
            datePopup.hidden = !datePopup.hidden;
        });

        datePopup.addEventListener('click', e => e.stopPropagation());
        document.addEventListener('click', () => { datePopup.hidden = true; });

        datePreset.addEventListener('change', function () {
            customFields.hidden = datePreset.value !== 'custom';
        });

        applyButton.addEventListener('click', function () {
            const preset = datePreset.value;
            const today = new Date();
            let start = '';
            let end = formatDate(today);

            if (preset === 'all') {
                dateText.textContent = 'ALL (Từ đầu tới giờ)';
                datePopup.hidden = true;
                loadAdminDashboard();
                return;
            }

            if (preset === 'today') {
                start = end;
                dateText.textContent = 'Hôm nay';
            } else if (preset === '7days' || preset === '30days') {
                const days = preset === '7days' ? 6 : 29;
                const d = new Date(today);
                d.setDate(d.getDate() - days);
                start = formatDate(d);
                dateText.textContent = preset === '7days' ? '7 ngày gần nhất' : '30 ngày gần nhất';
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
                dateText.textContent = start + ' → ' + end;
            }

            datePopup.hidden = true;
            loadAdminDashboard(start, end);
        });

        loadAdminDashboard();
    });
</script>
</body>
</html>