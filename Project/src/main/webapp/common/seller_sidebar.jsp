<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<aside class="sidebar">
  <div class="sidebar-header">
    <div class="brand-icon-box"><span class="material-symbols-outlined">menu_book</span></div>
    <div class="brand-text">
      <h1 class="brand-title">MangaZ</h1>
      <p class="brand-subtitle">Cổng thông tin người bán</p>
    </div>
  </div>
  <nav class="sidebar-nav"> <!-- Nhóm Tổng quan -->
    <div class="nav-group"><span class="nav-group-title">TỔNG QUAN</span>
      <a href="${pageContext.request.contextPath}/seller/dashboard" class="nav-item ${activePage == 'sellerDashBoard' ? 'active' : ''}"" data-panel="seller-dashboard-panel">
        <span class="material-symbols-outlined nav-icon">dashboard</span>
        <span class="nav-label">Dashboard</span>
      </a>
    </div> <!-- Nhóm Quản lý bán hàng -->
    <div class="nav-group">
      <span class="nav-group-title">QUẢN LÝ BÁN HÀNG</span>
      <a href="${pageContext.request.contextPath}/seller/posts" class="nav-item ${activePage == 'sellerPosts' ? 'active' : ''}" data-panel="post-management-panel">
        <span class="material-symbols-outlined nav-icon">menu_book</span>
        <span class="nav-label">Quản lý bài đăng</span>
        <span class="badge">48</span>
      </a>
      <a href="${pageContext.request.contextPath}/seller/orders" class="nav-item ${activePage == 'sellerOrders' ? 'active' : ''}" data-panel="order-management-panel">
        <span class="material-symbols-outlined nav-icon">receipt_long</span>
        <span class="nav-label">Quản lý đơn bán</span>
        <span class="badge">15</span>
      </a>
<%--      <a href="${pageContext.request.contextPath}/seller/auctions" class="nav-item ${activePage == 'sellerAuctions' ? 'active' : ''}" data-panel="auction-management-panel">--%>
<%--        <span class="material-symbols-outlined nav-icon">gavel</span>--%>
<%--        <span class="nav-label">Quản lý đấu giá</span>--%>
<%--        <span class="badge">8</span>--%>
<%--      </a>--%>
    </div>
    <!-- Nhóm Cài đặt -->
    <div class="nav-group"><span class="nav-group-title">CÀI ĐẶT</span>
      <a href="#" class="nav-item" data-panel="seller-profile-panel">
        <span class="material-symbols-outlined nav-icon">account_circle</span>
        <span class="nav-label">Hồ sơ người bán</span>
      </a>
      <a href="#" class="nav-item"> <span class="material-symbols-outlined nav-icon">help</span> <span
              class="nav-label">Trợ
                            giúp</span> </a>
    </div>
  </nav> <!-- Sidebar Footer: Hồ sơ người bán tóm tắt -->
  <div class="sidebar-footer">
    <div class="seller-profile-card">
      <img src="${sessionScope.user.avatarUrl}"
           alt="Ảnh đại diện"
           class="seller-avatar">
      <div class="seller-info"><span class="seller-name">${sessionScope.user.fullName}</span >
        <%--                    <span--%>
        <%--                        class="seller-rating">★ Uy tín 4.9 • Đã xác thực</span>--%>
      </div>
    </div>
    <button class="btn-logout" title="Đăng xuất"> <span
            class="material-symbols-outlined">logout</span> <span>Đăng xuất</span></button>
  </div>
</aside> <!-- MAIN CONTENT -->