<!DOCTYPE html>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<html lang="vi">

<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Tìm kiếm</title> <!-- Google Fonts & Material Symbols -->
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin/>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800;900&display=swap"
          rel="stylesheet"/>
    <link
            href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200"
            rel="stylesheet"/>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/Search.css"/>
</head>

<body class="site-body"> <!-- BEGIN: SiteHeader -->
<jsp:include page="/common/header.jsp"/>
<main class="main-page-container"> <!-- Hero Section -->

    <nav class="breadcrumb" aria-label="Breadcrumb">
        <a href="${pageContext.request.contextPath}/main">
            Trang chủ
        </a>

        <span class="breadcrumb-separator">›</span>

        <span class="breadcrumb-current">
                Tìm kiếm
            </span>
    </nav>


    <%--    <div style="display: flex; justify-content: flex-start; flex: 1; width: 100%;">--%>
    <%--        <div class="search-result">--%>
    <%--            <h1>"${keyword}"</h1>--%>
    <%--            <span>--%>
    <%--    (<c:out value="${totalResults}"/> kết quả tìm thấy)--%>
    <%--</span>--%>
    <%--        </div>--%>
    <%--    </div>--%>
    <div class="product-filter-bar">
        <!-- Các tab loại bài đăng -->
        <div class="filter-tabs">
            <button type="button"
                    class="filter-tab ${selectedType eq 'All' ? 'active' : ''}"
                    data-type="All">
                Tất cả (<span id="count-all"><c:out value="${allCount}"/></span>)
            </button>

            <button type="button"
                    class="filter-tab ${selectedType eq 'Sale' ? 'active' : ''}"
                    data-type="Sale">
                Mua ngay (<span id="count-sale"><c:out value="${saleCount}"/></span>)
            </button>

            <button type="button"
                    class="filter-tab ${selectedType eq 'Auction' ? 'active' : ''}"
                    data-type="Auction">
                Đấu giá (<span id="count-auction"><c:out value="${auctionCount}"/></span>)
            </button>
        </div>

        <div class="filter-divider"></div>

        <!-- Các bộ lọc động -->
        <div class="filter-options">
            <select id="filter-genre" class="filter-select ${not empty selectedTagId ? 'has-value' : ''}" aria-label="Thể loại">
                <option value="">Thể loại</option>
                <c:forEach var="tag" items="${availableTags}">
                    <option value="${tag.tagId}" ${selectedTagId eq tag.tagId ? 'selected' : ''}>
                        <c:out value="${tag.tagName}"/>
                    </option>
                </c:forEach>
            </select>

            <select id="filter-condition" class="filter-select ${not empty selectedCondition ? 'has-value' : ''}" aria-label="Tình trạng sách">
                <option value="">Tình trạng sách</option>
                <c:forEach var="cond" items="${availableConditions}">
                    <option value="<c:out value='${cond}'/>" ${selectedCondition eq cond ? 'selected' : ''}>
                        <c:out value="${cond}"/>
                    </option>
                </c:forEach>
            </select>

            <select id="filter-price" class="filter-select ${not empty selectedPriceRange ? 'has-value' : ''}" aria-label="Khoảng giá">
                <option value="">Khoảng giá</option>
                <option value="under-50k" ${selectedPriceRange eq 'under-50k' ? 'selected' : ''}>Dưới 50.000đ</option>
                <option value="50k-100k" ${selectedPriceRange eq '50k-100k' ? 'selected' : ''}>50.000đ - 100.000đ</option>
                <option value="100k-300k" ${selectedPriceRange eq '100k-300k' ? 'selected' : ''}>100.000đ - 300.000đ</option>
                <option value="over-300k" ${selectedPriceRange eq 'over-300k' ? 'selected' : ''}>Trên 300.000đ</option>
            </select>

            <select id="filter-publisher" class="filter-select ${not empty selectedPublisher ? 'has-value' : ''}" aria-label="Nhà xuất bản">
                <option value="">Nhà xuất bản</option>
                <c:forEach var="pub" items="${availablePublishers}">
                    <option value="<c:out value='${pub}'/>" ${selectedPublisher eq pub ? 'selected' : ''}>
                        <c:out value="${pub}"/>
                    </option>
                </c:forEach>
            </select>

            <button type="button" id="reset-filters-btn" class="filter-reset-btn" style="display: none;">
                Xóa lọc
            </button>
        </div>

        <!-- Sắp xếp -->
        <div class="filter-sort">
            <span class="sort-label">Sắp xếp theo:</span>
            <select id="filter-sort" class="sort-select" aria-label="Sắp xếp theo">
                <option value="popular" ${selectedSort eq 'popular' ? 'selected' : ''}>Phổ biến nhất</option>
                <option value="newest" ${selectedSort eq 'newest' ? 'selected' : ''}>Mới nhất</option>
                <option value="price-asc" ${selectedSort eq 'price-asc' ? 'selected' : ''}>Giá: Thấp đến cao</option>
                <option value="price-desc" ${selectedSort eq 'price-desc' ? 'selected' : ''}>Giá: Cao đến thấp</option>
                <option value="best-rated" ${selectedSort eq 'best-rated' ? 'selected' : ''}>Đánh giá tốt nhất</option>
            </select>
        </div>
    </div>

    <!-- Khu vực chứa danh sách sản phẩm -->


    <%--    <div class="product-grid">--%>

    <%--        <c:choose>--%>
    <%--            <c:when test="${not empty products}">--%>

    <%--                <c:forEach var="product" items="${products}">--%>

    <%--                    <div class="product-card">--%>
    <%--                        <div class="product-image">--%>

    <%--                            <c:choose>--%>
    <%--                                <c:when test="${not empty product.imageUrl}">--%>
    <%--                                    <img--%>
    <%--                                            src="<c:out value='${product.imageUrl}'/>"--%>
    <%--                                            alt="<c:out value='${product.title}'/>">--%>
    <%--                                </c:when>--%>
    <%--                                <c:otherwise>--%>
    <%--                                    <img--%>
    <%--                                            src="https://placehold.co/400x500/f0eee9/555555?text=No+Image"--%>
    <%--                                            alt="Chưa có ảnh sản phẩm">--%>
    <%--                                </c:otherwise>--%>
    <%--                            </c:choose>--%>

    <%--                            <span class="product-type">--%>
    <%--                            <c:choose>--%>
    <%--                                <c:when test="${product.listingType eq 'Auction'}">--%>
    <%--                                    Đấu giá--%>
    <%--                                </c:when>--%>
    <%--                                <c:when test="${product.listingType eq 'Trade'}">--%>
    <%--                                    Trao đổi--%>
    <%--                                </c:when>--%>
    <%--                                <c:otherwise>--%>
    <%--                                    Mua ngay--%>
    <%--                                </c:otherwise>--%>
    <%--                            </c:choose>--%>
    <%--                        </span>--%>

    <%--                            <div class="product-condition-and-bookmark">--%>
    <%--                            <span class="product-condition">--%>
    <%--                                Rất tốt--%>
    <%--                            </span>--%>

    <%--                                <button class="bookmark-btn"--%>
    <%--                                        type="button"--%>
    <%--                                        aria-label="Lưu sản phẩm">--%>
    <%--                                <span class="material-symbols-outlined">--%>
    <%--                                    bookmark--%>
    <%--                                </span>--%>
    <%--                                </button>--%>
    <%--                            </div>--%>
    <%--                        </div>--%>

    <%--                        <div class="product-info">--%>

    <%--                            <div class="product-tags">--%>
    <%--                            <span class="product-type-tag">--%>
    <%--                                <c:out value="${product.productTypeName}"/>--%>
    <%--                            </span>--%>

    <%--                                <span class="product-tag">Shonen</span>--%>
    <%--                                <span class="product-tag">Bản giới hạn</span>--%>
    <%--                                <span class="product-tag-more">+3</span>--%>
    <%--                            </div>--%>

    <%--                            <h3 class="product-name">--%>
    <%--                                <c:out value="${product.title}"/>--%>
    <%--                            </h3>--%>

    <%--                            <div class="product-price">--%>
    <%--                                <span>Giá niêm yết</span>--%>

    <%--                                <strong>--%>
    <%--                                    <c:choose>--%>
    <%--                                        <c:when test="${product.price ne null}">--%>
    <%--                                            <fmt:formatNumber--%>
    <%--                                                    value="${product.price}"--%>
    <%--                                                    pattern="#,##0"/> đ--%>
    <%--                                        </c:when>--%>
    <%--                                        <c:otherwise>--%>
    <%--                                            Chưa có giá--%>
    <%--                                        </c:otherwise>--%>
    <%--                                    </c:choose>--%>
    <%--                                </strong>--%>
    <%--                            </div>--%>

    <%--                            <a--%>
    <%--                                    class="buy-btn"--%>
    <%--                                    href="${pageContext.request.contextPath}/product-detail?id=${product.listingId}">--%>
    <%--                                Xem chi tiết--%>
    <%--                            </a>--%>

    <%--                        </div>--%>
    <%--                    </div>--%>

    <%--                </c:forEach>--%>

    <%--            </c:when>--%>

    <%--            <c:otherwise>--%>
    <%--                <div class="search-empty-state">--%>
    <%--                    <h3>Không tìm thấy sản phẩm</h3>--%>
    <%--                    <p>--%>
    <%--                        Không có bài đăng nào phù hợp với từ khóa--%>
    <%--                        "<c:out value="${keyword}"/>".--%>
    <%--                    </p>--%>
    <%--                </div>--%>
    <%--            </c:otherwise>--%>
    <%--        </c:choose>--%>

    <%--    </div>--%>
    <div id="search-results-content">
        <jsp:include page="/SearchResult.jsp"/>
    </div>

<%--    <div class="pagination-section">--%>

<%--        <div class="pagination">--%>

<%--            <button class="pagination-btn pagination-arrow" type="button" aria-label="Trang trước">--%>
<%--                    <span class="material-symbols-outlined">--%>
<%--                        keyboard_arrow_left--%>
<%--                    </span>--%>
<%--            </button>--%>

<%--            <button class="pagination-btn active" type="button">1</button>--%>
<%--            <button class="pagination-btn" type="button">2</button>--%>
<%--            <button class="pagination-btn" type="button">3</button>--%>
<%--            <button class="pagination-btn" type="button">4</button>--%>

<%--            <span class="pagination-dots">...</span>--%>

<%--            <button class="pagination-btn pagination-next" type="button">--%>
<%--                Tiếp theo <span class="material-symbols-outlined">--%>
<%--                        keyboard_arrow_right--%>
<%--                    </span>--%>
<%--            </button>--%>

<%--        </div>--%>

<%--    </div>--%>


</main>
<footer class="site-main-footer">
    <div class="footer-inner-shell">
        <div class="footer-top-columns"> <!-- Brand Description -->
            <div class="footer-brand-column">
                <div class="footer-brand-title">MangaVault</div>
                <p class="footer-brand-mission"> Sàn giao dịch truyện tranh, ấn bản hiếm &amp; vật phẩm sưu tầm
                    xác thực bản quyền số 1 tại Đông Nam Á. </p>
                <div class="escrow-cert-tag"><span class="material-symbols-outlined">verified_user</span>
                    <span>100% Bảo Chứng Escrow</span>
                </div>
            </div> <!-- Col 1 -->
            <div class="footer-nav-column">
                <h4 class="footer-col-header">DANH MỤC LƯU TRỮ</h4>
                <ul class="footer-nav-list">
                    <li><a class="footer-link-item" href="#">Shonen Originals</a></li>
                    <li><a class="footer-link-item" href="#">Seinen Masterpieces</a></li>
                    <li><a class="footer-link-item" href="#">Shojo Vintage Classics</a></li>
                    <li><a class="footer-link-item" href="#">Tankōbon First Editions</a></li>
                </ul>
            </div> <!-- Col 2 -->
            <div class="footer-nav-column">
                <h4 class="footer-col-header">DỊCH VỤ COLLECTOR</h4>
                <ul class="footer-nav-list">
                    <li><a class="footer-link-item" href="#">Đấu Giá Trực Tiếp</a></li>
                    <li><a class="footer-link-item" href="#">Thẩm Định &amp; Đóng Slab</a></li>
                    <li><a class="footer-link-item" href="#">Lịch Private Drops</a></li>
                    <li><a class="footer-link-item" href="#">Ký Quỹ Ví Vault</a></li>
                </ul>
            </div> <!-- Col 3 -->
            <div class="footer-nav-column">
                <h4 class="footer-col-header">KÝ QUỸ &amp; PHÁP LÝ</h4>
                <ul class="footer-nav-list">
                    <li><a class="footer-link-item" href="#">Bảo Hiểm Ký Quỹ Escrow</a></li>
                    <li><a class="footer-link-item" href="#">Quy Trình Giám Định CGC/CBCS</a></li>
                    <li><a class="footer-link-item" href="#">Chính Sách Hoàn Tiền 100%</a></li>
                    <li><a class="footer-link-item" href="#">Điều Khoản Sử Dụng Sàn</a></li>
                </ul>
            </div> <!-- Col 4 -->
            <div class="footer-nav-column">
                <h4 class="footer-col-header">TRUNG TÂM HỖ TRỢ</h4>
                <ul class="footer-nav-list">
                    <li><a class="footer-link-item" href="#">Yêu Cầu Hỗ Trợ 24/7</a></li>
                    <li><a class="footer-link-item" href="#">Quy Chuẩn Đóng Gói Manga</a></li>
                    <li><a class="footer-link-item" href="#">Tra Cứu Mã Chứng Thư (API)</a></li>
                    <li><a class="footer-link-item" href="#">Quan Hệ Đối Tác &amp; NXB</a></li>
                </ul>
            </div>
        </div> <!-- Footer Bottom Bar -->
        <div class="footer-legal-bar">
            <p>© 2025 MangaVault Exchange Inc. Mọi quyền được bảo lưu.</p>
            <p class="footer-security-tags"><span>Bảo mật dữ liệu ISO 27001</span> <span>•</span> <span>Chứng
                        thực chữ ký số SHA-256</span></p>
        </div>
    </div>
</footer> <!-- END: SiteFooter -->
<input type="hidden"
       id="search-keyword"
       value="<c:out value='${keyword}'/>">
<script>
    const contextPath = '${pageContext.request.contextPath}';
    const searchUrl = contextPath + '/search';

    const genreSelect = document.getElementById('filter-genre');
    const conditionSelect = document.getElementById('filter-condition');
    const priceSelect = document.getElementById('filter-price');
    const publisherSelect = document.getElementById('filter-publisher');
    const sortSelect = document.getElementById('filter-sort');
    const resetBtn = document.getElementById('reset-filters-btn');

    function syncFilterHighlight() {
        const filterSelects = [genreSelect, conditionSelect, priceSelect, publisherSelect];
        let hasActiveFilter = false;

        filterSelects.forEach(sel => {
            if (!sel) return;
            const active = sel.value !== '';
            sel.classList.toggle('has-value', active);
            if (active) hasActiveFilter = true;
        });

        if (resetBtn) {
            resetBtn.style.display = hasActiveFilter ? 'inline-block' : 'none';
        }
    }

    async function fetchFilteredResults() {
        const activeTab = document.querySelector('.filter-tab.active');
        const selectedType = activeTab ? activeTab.dataset.type : 'All';
        const keyword = document.getElementById('search-keyword').value;

        syncFilterHighlight();

        const queryParams = new URLSearchParams({
            keyword: keyword,
            type: selectedType,
            tagId: genreSelect.value,
            condition: conditionSelect.value,
            priceRange: priceSelect.value,
            publisher: publisherSelect.value,
            sort: sortSelect.value
        });

        // Cập nhật URL trình duyệt để giữ trạng thái khi F5
        window.history.replaceState(null, '', searchUrl + '?' + queryParams.toString());

        queryParams.set('partial', 'true');

        const resultsContainer = document.getElementById('search-results-content');
        resultsContainer.style.opacity = '0.5';

        try {
            const response = await fetch(searchUrl + '?' + queryParams.toString());
            const html = await response.text();

            if (!response.ok) {
                throw new Error('Server trả về HTTP ' + response.status);
            }

            const parser = new DOMParser();
            const doc = parser.parseFromString(html, 'text/html');
            const newContent = doc.querySelector('.search-results-content');

            if (!newContent) {
                throw new Error('Không tìm thấy .search-results-content trong response.');
            }

            resultsContainer.innerHTML = newContent.innerHTML;

            // Cập nhật lại số đếm trên 3 tab
            if (newContent.dataset.allCount !== undefined) {
                document.getElementById('count-all').textContent = newContent.dataset.allCount;
                document.getElementById('count-sale').textContent = newContent.dataset.saleCount;
                document.getElementById('count-auction').textContent = newContent.dataset.auctionCount;
            }
        } catch (error) {
            console.error(error);
            alert('Không thể tải kết quả lọc. Vui lòng thử lại.');
        } finally {
            resultsContainer.style.opacity = '1';
        }
    }

    document.querySelectorAll('.filter-tab').forEach(button => {
        button.addEventListener('click', function () {
            document.querySelectorAll('.filter-tab').forEach(tab => tab.classList.remove('active'));
            this.classList.add('active');
            fetchFilteredResults();
        });
    });

    [genreSelect, conditionSelect, priceSelect, publisherSelect, sortSelect].forEach(selectEl => {
        if (selectEl) {
            selectEl.addEventListener('change', fetchFilteredResults);
        }
    });

    if (resetBtn) {
        resetBtn.addEventListener('click', function () {
            genreSelect.value = '';
            conditionSelect.value = '';
            priceSelect.value = '';
            publisherSelect.value = '';
            sortSelect.value = 'popular';
            fetchFilteredResults();
        });
    }

    // Event delegation cho nút lưu yêu thích (hoạt động cả sau khi AJAX reload danh sách)
    document.addEventListener('click', async function (e) {
        const button = e.target.closest('.bookmark-btn');
        if (!button) return;

        const listingId = button.dataset.listingId;
        if (!listingId) return;

        try {
            const response = await fetch(contextPath + '/favorite/toggle', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: new URLSearchParams({ listingId: listingId })
            });

            if (response.status === 401) {
                window.location.href = contextPath + '/login';
                return;
            }

            const result = await response.json();
            if (response.ok && result.success) {
                button.classList.toggle('active', result.isFavorite);
                button.setAttribute('aria-pressed', result.isFavorite);
            }
        } catch (err) {
            console.error('Favorite error:', err);
        }
    });

    syncFilterHighlight();
</script>
</body>

</html>