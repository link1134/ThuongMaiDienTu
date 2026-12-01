<!DOCTYPE html>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Seller Center Posts Manager</title> <!-- Google Fonts & Material Symbols Icons -->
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
        request.setAttribute("activePage", "sellerPosts");
    %>
    <jsp:include page="/common/seller_sidebar.jsp"/>
    <main class="main-content">
        <div id="post-management-panel">
            <header class="content-header">
                <div class="header-titles">
                    <h2 class="page-title">Quản lý bài đăng</h2>
                    <p class="page-desc">Tổng hợp các bài đăng bán/đấu giá của bạn</p>
                </div>
            </header>
            <div class="orders-page">
                <!-- Thanh công cụ nằm ngoài bảng -->
                <div class="post-tabs">
                    <button class="post-tab active" type="button" data-filter="Sale">
                        Đăng bài
                    </button>

                    <button class="post-tab" type="button" data-filter="Auction">
                        Đấu giá
                    </button>
                </div>
                    <div class="new-post-group-btn">
                        <button class="btn-create-post" type="button" id="openListingPopup">
                            <span class="material-symbols-outlined">add</span>
                            Đăng bài mới
                        </button>
                    </div>
                </div>
                <div class="orders-toolbar">
                    <div class="orders-search">
                            <span class="material-symbols-outlined search-icon">
                                search
                            </span>
                        <input type="text" placeholder="Tìm kiếm đơn hàng...">
                    </div>

                    <!-- <div class="orders-filters">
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
                    </div> -->
                </div>

                <!-- Container bảng -->

                <div class="orders-table-container">
                    <table class="orders-table">
                        <thead>
                        <tr>
                            <th class="checkbox-col">
                                <input type="checkbox">
                            </th>
                            <th>
                                Mã bài đăng
                                <span class="material-symbols-outlined sort-icon">sort</span>
                            </th>
                            <th>
                                Tên bài đăng
                                <span class="material-symbols-outlined sort-icon">sort</span>
                            </th>
                            <th id="priceColHeader">
                                Giá bán
                                <span class="material-symbols-outlined sort-icon">sort</span>
                            </th>
                            <th>
                                Số lượng
                                <span class="material-symbols-outlined sort-icon">sort</span>
                            </th>
                            <th>
                                Trạng thái
                                <span class="material-symbols-outlined sort-icon">sort</span>
                            </th>
                            <th>
                                Cập nhật lần cuối
                                <span class="material-symbols-outlined sort-icon">sort</span>
                            </th>

                            <th class="detail-col"></th>
                        </tr>
                        </thead>

                        <tbody id="sellerListingsBody">
                        <c:forEach var="listing" items="${sellerListings}">
                            <tr data-type="${empty listing.listingType ? 'Sale' : listing.listingType}">
                                <td class="checkbox-col">
                                    <input type="checkbox">
                                </td>

                                <td class="order-id">
                                    #${listing.listingCode}
                                </td>

                                <td class="product-name">
                                    <c:out value="${listing.title}"/>
                                </td>

                                <td class="amount">
                                    <fmt:formatNumber value="${listing.price}"
                                                      type="number"
                                                      groupingUsed="true"/> ₫
                                </td>

                                <td>${listing.quantity}</td>

                                <td>
                                    <c:choose>
                                        <c:when test="${listing.status == 'Active'}">
                        <span class="listing-status status-active">
                            Đang hiển thị
                        </span>
                                        </c:when>
                                        <c:when test="${listing.status == 'Pending'}">
                        <span class="listing-status status-pending">
                            Chờ duyệt
                        </span>
                                        </c:when>
                                        <c:when test="${listing.status == 'Hidden'}">
                        <span class="listing-status status-hidden">
                            Đã ẩn
                        </span>
                                        </c:when>
                                        <c:otherwise>
                        <span class="listing-status">
                            <c:out value="${listing.status}"/>
                        </span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>

                                <td class="listing-updated">
                                    <c:if test="${not empty listing.updatedAt}">
                                        ${fn:replace(fn:substring(listing.updatedAt.toString(), 0, 16), 'T', ' ')}
                                    </c:if>
                                </td>
                                <td class="command-col">
                                    <button class="detail-btn"
                                            type="button"
                                    >
                                        <span class="material-symbols-outlined">
visibility
</span>
                                    </button>
                                    <button class="edit-btn"
                                            type="button"
                                    >
                                        <span class="material-symbols-outlined">
edit
</span>
                                    </button>
                                    <button class="delete-btn"
                                            type="button"
                                    >
                                        <span class="material-symbols-outlined">
delete</span>
                                    </button>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>

            </div>
        </div>
    </main>
</div>

<div class="listing-modal" id="listingModal">

    <div class="listing-popup" role="dialog" aria-modal="true" aria-labelledby="popupTitle">

        <!-- Header -->
        <header class="popup-header">
            <div class="popup-heading">
                <h2 id="popupTitle">Tạo bài đăng mới</h2>
                <p>Điền thông tin sản phẩm bạn muốn bán trên MangaZ.</p>
            </div>

            <button type="button" class="close-popup-button" id="closeListingPopup" aria-label="Đóng popup">
                ×
            </button>
        </header>

        <!-- Nội dung có thanh cuộn -->
        <form action="${pageContext.request.contextPath}/seller/create-listing"
              method="POST"
              enctype="multipart/form-data">

            <div class="popup-body">

                <!-- 01. Thông tin cơ bản -->
                <section class="form-section">

                    <div class="section-heading">
                        <div class="section-number">01</div>
                        <div>
                            <h3>Thông tin cơ bản</h3>
                            <p>Thông tin nhận diện sản phẩm.</p>
                        </div>
                    </div>

                    <div class="form-grid">

                        <div class="form-group full-width">
                            <label for="productType">
                                Loại sản phẩm <span class="required">*</span>
                            </label>

                            <select id="productType" name="productTypeId" required>
                                <option value="">Chọn loại sản phẩm</option>
                            </select>
                        </div>

                        <div class="form-group full-width">
                            <label for="title">
                                Tên sản phẩm <span class="required">*</span>
                            </label>

                            <input type="text" id="title" name="title" maxlength="200"
                                   placeholder="Ví dụ: Chuyển Sinh Thành Slime - Tập 1" required>
                        </div>

                        <div class="form-group full-width">
                            <div class="label-with-action">
                                <label>Tác giả</label>
                                <button type="button" class="add-person-button" data-add-target="authors">
                                    + Thêm tác giả
                                </button>
                            </div>

                            <div class="person-list" id="authors">
                                <div class="person-row">
                                    <input type="text" name="authors[]" placeholder="Tên tác giả">

                                    <button type="button" class="remove-person-button" disabled>−</button>
                                </div>
                            </div>
                        </div>

                    </div>
                </section>

                <!-- 02. Ảnh bìa -->
                <section class="form-section">

                    <div class="section-heading">
                        <div class="section-number">02</div>
                        <div>
                            <h3>Ảnh bìa sản phẩm</h3>
                            <p>Chọn ảnh đại diện cho bài đăng.</p>
                        </div>
                    </div>

                    <div class="cover-upload">

                        <div class="cover-preview">
                            <div class="cover-placeholder" id="coverPlaceholder">
                                Chưa có ảnh bìa
                            </div>

                            <img id="coverImage" alt="Ảnh bìa xem trước" hidden>
                        </div>

                        <div class="cover-upload-info">
                            <p>
                                Chọn ảnh rõ nét, thể hiện đúng sản phẩm.
                                Hỗ trợ JPG, PNG, WEBP, tối đa 5 MB.
                            </p>

                            <label for="coverFile" class="upload-button">
                                ↑ Chọn ảnh bìa
                            </label>

                            <input type="file" id="coverFile" name="coverImage"
                                   accept="image/jpeg,image/png,image/webp" hidden>

                            <p id="coverFileName"></p>

                            <button type="button" class="remove-cover-button" id="removeCover" hidden>
                                Xóa ảnh đã chọn
                            </button>
                        </div>

                    </div>
                </section>

                <!-- 03. Tình trạng -->
                <!-- 03. Tình trạng -->
                <section class="form-section">

                    <div class="section-heading">
                        <div class="section-number">03</div>
                        <div>
                            <h3>Tình trạng sản phẩm</h3>
                            <p>Mô tả thực tế tình trạng của sản phẩm.</p>
                        </div>
                    </div>

                    <div class="attribute-grid" id="conditionAttributes">
                        <!-- Thuộc tính sẽ được JavaScript sinh ra -->
                    </div>

                </section>

                <!-- 04. Mô tả -->
                <section class="form-section">

                    <div class="section-heading">
                        <div class="section-number">04</div>
                        <div>
                            <h3>Mô tả sản phẩm</h3>
                            <p>Giới thiệu ngắn gọn và cung cấp thông tin chi tiết.</p>
                        </div>
                    </div>

                    <div class="form-grid">

                        <div class="form-group full-width">
                            <label for="shortDescription">
                                Mô tả ngắn <span class="required">*</span>
                            </label>

                            <textarea id="shortDescription" name="shortDescription" rows="2" maxlength="300"
                                      placeholder="Giới thiệu ngắn về sản phẩm..." required></textarea>

                            <div class="field-footer">
                                <span>Hiển thị trên thẻ sản phẩm.</span>
                                <span id="shortDescriptionCount">0/300</span>
                            </div>
                        </div>

                        <div class="form-group full-width">
                            <label for="description">Mô tả chi tiết</label>

                            <textarea id="description" name="description" rows="4"
                                      placeholder="Thông tin bổ sung dành cho người mua..."></textarea>
                        </div>

                    </div>
                </section>

                <!-- 05. Giá bán -->

                <!-- 05. Thông tin bán hàng -->
                <section class="form-section">

                    <div class="section-heading">
                        <div class="section-number">05</div>
                        <div>
                            <h3>Thông tin bán hàng</h3>
                            <p>Thiết lập hình thức giao dịch cho sản phẩm.</p>
                        </div>
                    </div>

                    <!-- Chọn hình thức giao dịch -->
                    <div class="auction-toggle">
                        <label class="auction-checkbox">
                            <input type="checkbox" id="auctionMode">
                            <span>Đăng dưới hình thức đấu giá</span>
                        </label>
                        <p>Cho phép người mua tham gia trả giá để sở hữu sản phẩm.</p>
                    </div>

                    <!-- Giá trị gửi về Servlet -->
                    <input type="hidden" id="listingType" name="listingType" value="Sale">

                    <!-- Hình thức bán thông thường -->
                    <div class="form-grid" id="saleFields">

                        <div class="form-group">
                            <label for="price">
                                Giá bán (VNĐ) <span class="required">*</span>
                            </label>

                            <div class="price-input">
                                <input type="number" id="price" name="price"
                                       min="1" step="1" placeholder="65000" required>
                                <span>₫</span>
                            </div>
                        </div>

                        <div class="form-group">
                            <label for="originalPrice">Giá gốc (VNĐ)</label>

                            <div class="price-input">
                                <input type="number" id="originalPrice" name="originalPrice"
                                       min="0" step="1" placeholder="85000">
                                <span>₫</span>
                            </div>
                        </div>

                        <div class="form-group full-width">
                            <label for="quantity">
                                Số lượng <span class="required">*</span>
                            </label>

                            <input type="number" id="quantity" name="quantity"
                                   min="1" step="1" value="1" required>
                        </div>

                    </div>

                    <!-- Hình thức đấu giá -->
                    <div class="form-grid" id="auctionFields" hidden>

                        <div class="form-group">
                            <label for="startingPrice">
                                Giá khởi điểm (VNĐ) <span class="required">*</span>
                            </label>

                            <div class="price-input">
                                <input type="number" id="startingPrice" name="startingPrice"
                                       min="1" step="1" placeholder="50000" disabled required>
                                <span>₫</span>
                            </div>
                        </div>

                        <div class="form-group">
                            <label for="bidStep">
                                Bước giá (VNĐ) <span class="required">*</span>
                            </label>

                            <div class="price-input">
                                <input type="number" id="bidStep" name="bidStep"
                                       min="1" step="1" placeholder="5000" disabled required>
                                <span>₫</span>
                            </div>
                        </div>

                        <div class="form-group">
                            <label for="startTime">
                                Thời gian bắt đầu <span class="required">*</span>
                            </label>

                            <input type="datetime-local" id="startTime"
                                   name="startTime" disabled required>
                        </div>

                        <div class="form-group">
                            <label for="endTime">
                                Thời gian kết thúc <span class="required">*</span>
                            </label>

                            <input type="datetime-local" id="endTime"
                                   name="endTime" disabled required>
                        </div>

                    </div>

                </section>


            </div>

            <!-- Footer luôn nằm dưới popup -->
            <footer class="popup-footer">
                <p>
                    <span class="required">*</span> Trường bắt buộc
                </p>

                <div class="footer-actions">
                    <button type="button" class="button-secondary" id="cancelListing">
                        Hủy
                    </button>

                    <button type="submit" class="button-primary">
                        Gửi duyệt →
                    </button>
                </div>
            </footer>

        </form>
    </div>
</div>

</body>
<script>
    document.addEventListener("DOMContentLoaded", function () {

        var modal = document.getElementById("listingModal");
        var openButton = document.getElementById("openListingPopup");
        var closeButton = document.getElementById("closeListingPopup");
        var cancelButton = document.getElementById("cancelListing");
        var form = document.getElementById("createListingForm");

        // Mở và đóng popup
        function openPopup() {
            modal.classList.add("show");
            document.body.style.overflow = "hidden";
        }

        function closePopup() {
            modal.classList.remove("show");
            document.body.style.overflow = "";
        }

        openButton.addEventListener("click", openPopup);
        closeButton.addEventListener("click", closePopup);
        cancelButton.addEventListener("click", closePopup);

        // Nhấn vào nền bên ngoài khung popup để đóng
        modal.addEventListener("click", function (event) {
            if (event.target === modal) {
                closePopup();
            }
        });

        // Đóng bằng phím Escape
        document.addEventListener("keydown", function (event) {
            if (event.key === "Escape" && modal.classList.contains("show")) {
                closePopup();
            }
        });

        // Thêm tác giả / họa sĩ
        document.querySelectorAll("[data-add-target]").forEach(function (button) {

            button.addEventListener("click", function () {
                var targetId = button.getAttribute("data-add-target");
                var list = document.getElementById(targetId);

                var row = document.createElement("div");
                row.className = "person-row";

                var input = document.createElement("input");
                input.type = "text";

                input.name = "authors[]";
                input.placeholder = "Tên tác giả";

                var removeButton = document.createElement("button");
                removeButton.type = "button";
                removeButton.className = "remove-person-button";
                removeButton.textContent = "−";
                removeButton.setAttribute("aria-label", "Xóa dòng");

                removeButton.addEventListener("click", function () {
                    row.remove();
                    updateRemoveButtons(list);
                });

                row.appendChild(input);
                row.appendChild(removeButton);
                list.appendChild(row);

                updateRemoveButtons(list);
                input.focus();
            });
        });

        // Xóa các dòng có sẵn
        document.querySelectorAll(".person-list").forEach(function (list) {

            list.querySelectorAll(".remove-person-button").forEach(function (button) {

                button.addEventListener("click", function () {
                    var rows = list.querySelectorAll(".person-row");

                    if (rows.length > 1) {
                        button.closest(".person-row").remove();
                        updateRemoveButtons(list);
                    }
                });
            });

            updateRemoveButtons(list);
        });

        function updateRemoveButtons(list) {
            var rows = list.querySelectorAll(".person-row");

            rows.forEach(function (row) {
                row.querySelector(".remove-person-button").disabled =
                    rows.length === 1;
            });
        }

        // Xem trước ảnh bìa
        var coverFile = document.getElementById("coverFile");
        var coverImage = document.getElementById("coverImage");
        var coverPlaceholder = document.getElementById("coverPlaceholder");
        var coverFileName = document.getElementById("coverFileName");
        var removeCover = document.getElementById("removeCover");

        var currentImageUrl = null;

        coverFile.addEventListener("change", function () {
            var file = coverFile.files[0];

            if (!file) {
                return;
            }

            var allowedTypes = [
                "image/jpeg",
                "image/png",
                "image/webp"
            ];

            if (!allowedTypes.includes(file.type)) {
                alert("Vui lòng chọn ảnh JPG, PNG hoặc WEBP.");
                coverFile.value = "";
                return;
            }

            if (file.size > 5 * 1024 * 1024) {
                alert("Ảnh bìa không được vượt quá 5 MB.");
                coverFile.value = "";
                return;
            }

            if (currentImageUrl) {
                URL.revokeObjectURL(currentImageUrl);
            }

            currentImageUrl = URL.createObjectURL(file);

            coverImage.src = currentImageUrl;
            coverImage.hidden = false;
            coverPlaceholder.hidden = true;
            coverFileName.textContent = file.name;
            removeCover.hidden = false;
        });

        removeCover.addEventListener("click", function () {
            coverFile.value = "";
            coverImage.removeAttribute("src");
            coverImage.hidden = true;
            coverPlaceholder.hidden = false;
            coverFileName.textContent = "";
            removeCover.hidden = true;

            if (currentImageUrl) {
                URL.revokeObjectURL(currentImageUrl);
                currentImageUrl = null;
            }
        });

        // Đếm ký tự mô tả ngắn
        var shortDescription = document.getElementById("shortDescription");
        var counter = document.getElementById("shortDescriptionCount");

        shortDescription.addEventListener("input", function () {
            counter.textContent = shortDescription.value.length + "/300";
        });




// Chuyển đổi giữa bán thông thường và đấu giá
        var auctionMode = document.getElementById("auctionMode");
        var saleFields = document.getElementById("saleFields");
        var auctionFields = document.getElementById("auctionFields");
        var listingType = document.getElementById("listingType");

        var saleInputs = saleFields.querySelectorAll("input");
        var auctionInputs = auctionFields.querySelectorAll("input");

        auctionMode.addEventListener("change", function () {

            if (auctionMode.checked) {

                // Chuyển sang đấu giá
                saleFields.hidden = true;
                auctionFields.hidden = false;

                listingType.value = "Auction";

                saleInputs.forEach(function (input) {
                    input.disabled = true;
                });

                auctionInputs.forEach(function (input) {
                    input.disabled = false;
                });

            } else {

                // Chuyển về bán thông thường
                saleFields.hidden = false;
                auctionFields.hidden = true;

                listingType.value = "Sale";

                auctionInputs.forEach(function (input) {
                    input.disabled = true;
                });

                saleInputs.forEach(function (input) {
                    input.disabled = false;
                });
            }
        });

// Tải danh sách loại sản phẩm từ database
        var productType = document.getElementById("productType");
        var conditionAttributes = document.getElementById("conditionAttributes");

        var contextPath = "${pageContext.request.contextPath}";

// Tải loại sản phẩm
        function loadProductTypes() {

            fetch(contextPath + "/seller/product-attributes?action=types")
                .then(function (response) {
                    if (!response.ok) {
                        throw new Error("Không thể tải loại sản phẩm.");
                    }

                    return response.json();
                })
                .then(function (types) {

                    productType.innerHTML =
                        '<option value="">Chọn loại sản phẩm</option>';

                    types.forEach(function (type) {
                        var option = document.createElement("option");

                        option.value = type.id;
                        option.textContent = type.name;

                        productType.appendChild(option);
                    });
                })
                .catch(function (error) {
                    console.error(error);
                    alert("Không thể tải danh sách loại sản phẩm.");
                });
        }

// Khi chọn loại sản phẩm
        productType.addEventListener("change", function () {

            var productTypeId = productType.value;

            // Xóa các trường cũ
            conditionAttributes.innerHTML = "";

            if (!productTypeId) {
                return;
            }

            fetch(
                contextPath +
                "/seller/product-attributes?action=attributes&productTypeId=" +
                encodeURIComponent(productTypeId)
            )
                .then(function (response) {
                    if (!response.ok) {
                        throw new Error("Không thể tải thuộc tính.");
                    }

                    return response.json();
                })
                .then(function (attributes) {

                    conditionAttributes.innerHTML = "";

                    attributes.forEach(function (attribute) {

                        var group = document.createElement("div");
                        group.className = "form-group";

                        var label = document.createElement("label");
                        var inputId = "attribute_" + attribute.id;

                        label.htmlFor = inputId;
                        label.textContent = attribute.name;

                        if (attribute.required) {
                            var requiredMark = document.createElement("span");
                            requiredMark.className = "required";
                            requiredMark.textContent = " *";

                            label.appendChild(requiredMark);
                        }

                        var input;

                        // Sinh trường theo DataType
                        if (attribute.dataType === "Text") {

                            input = document.createElement("textarea");
                            input.rows = 3;

                        } else if (attribute.dataType === "Number") {

                            input = document.createElement("input");
                            input.type = "number";
                            input.step = "any";

                        } else if (attribute.dataType === "Date") {

                            input = document.createElement("input");
                            input.type = "date";

                        } else if (attribute.dataType === "Boolean") {

                            input = document.createElement("select");

                            var emptyOption = document.createElement("option");
                            emptyOption.value = "";
                            emptyOption.textContent = "Chọn lựa chọn";
                            input.appendChild(emptyOption);

                            var yesOption = document.createElement("option");
                            yesOption.value = "true";
                            yesOption.textContent = "Có";
                            input.appendChild(yesOption);

                            var noOption = document.createElement("option");
                            noOption.value = "false";
                            noOption.textContent = "Không";
                            input.appendChild(noOption);

                        } else {
                            return;
                        }

                        input.id = inputId;
                        input.name = "attributes[" + attribute.id + "]";

                        if (attribute.required) {
                            input.required = true;
                        }

                        if (attribute.description && attribute.dataType !== "Boolean"
                            && attribute.dataType !== "Date") {
                            input.placeholder = attribute.description;
                        }

                        group.appendChild(label);
                        group.appendChild(input);

                        // Hiển thị đơn vị nếu có
                        if (attribute.unit) {
                            var unit = document.createElement("small");
                            unit.textContent = "Đơn vị: " + attribute.unit;
                            group.appendChild(unit);
                        }

                        conditionAttributes.appendChild(group);
                    });
                })
                .catch(function (error) {
                    console.error(error);
                    conditionAttributes.innerHTML = "";
                    alert("Không thể tải thuộc tính của loại sản phẩm này.");
                });
        });

// Tải danh sách ngay khi mở trang
        loadProductTypes();

    });
    // Phân tách tab Đăng bài (Sale) và Đấu giá (Auction)
    var postTabs = document.querySelectorAll(".post-tab");
    var listingRows = document.querySelectorAll("#sellerListingsBody tr");
    var priceColHeader = document.getElementById("priceColHeader");
    var searchInput = document.querySelector(".orders-search input");
    var currentTabType = "Sale";

    function filterSellerListings() {
        var keyword = searchInput ? searchInput.value.trim().toLowerCase() : "";

        listingRows.forEach(function (row) {
            var rowType = row.getAttribute("data-type") || "Sale";
            var rowText = row.textContent.toLowerCase();

            var matchType = (rowType === currentTabType);
            var matchKeyword = !keyword || rowText.includes(keyword);

            row.style.display = (matchType && matchKeyword) ? "" : "none";
        });

        if (priceColHeader) {
            priceColHeader.firstChild.textContent =
                currentTabType === "Auction" ? "Giá khởi điểm " : "Giá bán ";
        }
    }

    postTabs.forEach(function (tab) {
        tab.addEventListener("click", function () {
            postTabs.forEach(function (t) {
                t.classList.remove("active");
            });
            tab.classList.add("active");

            currentTabType = tab.getAttribute("data-filter") || "Sale";
            filterSellerListings();
        });
    });

    if (searchInput) {
        searchInput.addEventListener("input", filterSellerListings);
    }

    // Lọc mặc định ngay khi mở trang (tab Đăng bài chỉ hiện bài Sale)
    filterSellerListings();
</script>
</html>