<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<style>
    .admin-sidebar {
        display: flex;
        flex-direction: column;
        gap: 20px;
        position: sticky;
        top:0;
        padding-top: 10px;
    }

    /* Thẻ Brand Badge MangaVault Admin */
    .admin-brand-badge-card {
        background: #ffffff;
        border: 1px solid var(--color-border-default);
        border-radius: 16px;
        padding: 16px;
        display: flex;
        align-items: center;
        gap: 12px;
        box-shadow: var(--shadow-sm);
    }

    .admin-shield-icon-box {
        width: 42px;
        height: 42px;
        border-radius: 12px;
        background: linear-gradient(135deg, #fef3c7, #fde68a);
        color: #b45309;
        display: flex;
        align-items: center;
        justify-content: center;
        flex-shrink: 0;
        border: 1px solid #fcd34d;
    }

    .admin-shield-icon-box .material-symbols-outlined {
        font-size: 22px;
    }

    .admin-badge-meta {
        display: flex;
        flex-direction: column;
    }

    .admin-badge-title {
        font-size: 14px;
        font-weight: 800;
        color: var(--color-text-dark);
        line-height: 1.2;
    }

    .admin-badge-subtitle {
        font-size: 11px;
        color: var(--color-text-slate-500);
        font-weight: 500;
        margin-top: 2px;
    }

    /* Menu Điều Hướng Admin */
    .admin-nav-card {
        background: #ffffff;
        border: 1px solid var(--color-border-default);
        border-radius: 16px;
        padding: 12px;
        box-shadow: var(--shadow-sm);
    }

    .admin-nav-list {
        display: flex;
        flex-direction: column;
        gap: 4px;
        list-style: none;
    }

    .admin-nav-item {
        display: flex;
        align-items: center;
        gap: 12px;
        padding: 10px 14px;
        border-radius: 10px;
        font-size: 13px;
        font-weight: 600;
        color: var(--color-text-slate-600);
        text-decoration: none;
        transition: all 0.15s ease;
    }

    .admin-nav-item:hover {
        background-color: var(--color-bg-slate-100);
        color: var(--color-text-dark);
    }

    .admin-nav-item.active {
        background-color: #fef3c7;
        color: #92400e;
        font-weight: 700;
    }

    .admin-nav-item .material-symbols-outlined {
        font-size: 20px;
        color: var(--color-text-slate-500);
    }

    .admin-nav-item.active .material-symbols-outlined {
        color: #b45309;
    }

    /* Menu phụ bên dưới (Kiểm toán, cài đặt, Escrow) */
    .admin-secondary-nav-card {
        background: #ffffff;
        border: 1px solid var(--color-border-default);
        border-radius: 16px;
        padding: 12px;
        box-shadow: var(--shadow-sm);
    }

</style>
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
            <li><a href="${pageContext.request.contextPath}/admin/dashboard"
                   class="admin-nav-item ${activePage == 'adminDashboard' ? 'active' : ''}">
                <span class="material-symbols-outlined ">dashboard</span>
                <span>Dashboard Thống kê</span>
            </a></li>
            <li><a href="${pageContext.request.contextPath}/admin/categories"
                   class="admin-nav-item ${activePage == 'adminCategories' ? 'active' : ''}">
                <span class="material-symbols-outlined ">tag</span>
                <span>Quản lý Danh mục</span>
            </a></li>
            <li><a href="${pageContext.request.contextPath}/admin/orderListings"
                   class="admin-nav-item ${activePage == 'adminListings' ? 'active' : ''}">
                <span class="material-symbols-outlined ">article</span>
                <span>Quản lý bài đăng</span>
            </a></li>
            <li>
                <a href="${pageContext.request.contextPath}/admin/orderManager"
                   class="admin-nav-item ${activePage == 'adminOrders' ? 'active' : ''}">
                    <span class="material-symbols-outlined">local_shipping</span>
                    <span>Quản lý Đơn hàng</span>
                </a>
            </li>
            <li><a href="${pageContext.request.contextPath}/admin/userManager"
                   class="admin-nav-item ${activePage == 'adminUsers' ? 'active' : ''}">
                <span class="material-symbols-outlined">group</span>
                <span>Quản lý Người dùng</span>
            </a></li>
            <li>
                <a href="${pageContext.request.contextPath}/admin/auctions"
                   class="admin-nav-item ${activePage == 'adminAuctions' ? 'active' : ''}">
                    <span class="material-symbols-outlined">gavel</span>
                    <span>Quản lý Đấu giá</span>
                </a>
            </li>
        </ul>
    </div>

    <div class="admin-secondary-nav-card">
        <ul class="admin-nav-list">

            <li>
                <a href="${pageContext.request.contextPath}/main"
                   class="admin-nav-item">
                    <span class="material-symbols-outlined">storefront</span>
                    <span>Quay lại trang mua sắm</span>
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
