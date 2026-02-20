<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ page import="dto.ImageDTO"%>
<%@ page import="service.ImageService"%>
<%@ page import="util.Pagination"%>
<%@ page import="java.util.List"%>
<%@ include file="../admin_category/category_loader.jsp" %>

<%
    // 페이징 및 리스트 조회 로직
    ImageService is = ImageService.getInstance();
    Pagination<ImageDTO> paging = is.getProductPage(request);

    request.setAttribute("paging", paging);
    request.setAttribute("productList", paging.getList());
    
    // 헤더 메뉴 활성화 설정
    request.setAttribute("activeMenu", "product");
%>
  
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta http-equiv="X-UA-Compatible" content="IE=edge">
<meta name="viewport" content="initial-scale=1.0">

<title>상품목록</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">

<link href="https://www.crowdpic.net/boot/bootstrap/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css">
<script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script>

<style type="text/css">
    /* [공통 레이아웃] */
    * { box-sizing: border-box; }
    body { font-family: 'Noto Sans KR', sans-serif; margin: 0; padding: 0; background-color: #F5F6F8; padding-top: 50px; }
    
    #wrap { display: flex; min-height: 100vh; }

    /* [사이드바 스타일] */
    aside { 
        width: 240px; 
        background: #fff; 
        border-right: 1px solid #eee; 
        display: flex; 
        flex-direction: column; 
        position: fixed; 
        top: 50px; 
        bottom: 0; 
        left: 0; 
        z-index: 100; 
        overflow-y: auto;
    }

    /* [메인 콘텐츠 영역] */
    .main-content-wrap { 
        flex: 1; 
        margin-left: 240px; 
        display: flex; 
        flex-direction: column; 
        min-width: 0;
        padding: 30px;
    }
    
    main { 
        background-color: #fff; 
        padding: 30px; 
        border-radius: 8px;
        box-shadow: 0 2px 5px rgba(0,0,0,0.05);
    }

    /* [프로필 영역] */
    .user-profile { 
        margin: 20px; 
        padding: 25px 20px; 
        background-color: #fff; 
        border: 1px solid #eee; 
        border-radius: 10px; 
        text-align: center; 
        display: flex; 
        flex-direction: column; 
        align-items: center; 
        gap: 15px; 
    }
    .user-id-text { font-weight: 700; font-size: 16px; color: #333; }

    /* [로그아웃 버튼] */
    .btn-logout { 
        background: #fff; 
        border: 1px solid #e0e0e0; 
        padding: 8px 20px; 
        font-size: 12px; 
        font-weight: 600; 
        color: #666; 
        cursor: pointer; 
        border-radius: 50px; 
        transition: all 0.3s;
        display: inline-flex;
        align-items: center;
        gap: 8px;
    }
    .btn-logout:hover {
        background: linear-gradient(135deg, #ff6b6b 0%, #ff4757 100%);
        color: #fff;
        border-color: transparent;
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(255, 71, 87, 0.3);
    }
    .btn-logout:hover i { transform: rotate(90deg); }

    /* [사이드 메뉴] */
    .side-menu-item {
        padding: 15px 20px;
        cursor: pointer;
        color: #444;
        font-size: 14px;
        border-left: 4px solid transparent;
        text-align: center;
        border-bottom: 1px solid #f9f9f9;
    }
    .side-menu-item:hover {
        background-color: #f0f7ff;
        color: #2a73ff;
    }
    .side-selected {
        background-color: #E3F2FD;
        color: #1E88E5;
        font-weight: bold;
        border-left: 4px solid #1E88E5;
    }

    /* [폼 테이블 및 리스트 스타일] */
    #table-wrap { width: 100%; margin-bottom: 30px; }
    .mainTable, .product-list {
        width: 100%;
        border-collapse: collapse;
        margin-bottom: 20px;
    }
    .mainTable th, .mainTable td, .product-list th, .product-list td {
        padding: 12px 15px;
        border: 1px solid #eee;
        vertical-align: middle;
        font-size: 13px;
    }
    .mainTable th, .product-list th {
        background-color: #f8f9fa;
        font-weight: 600;
        text-align: left;
    }
    /* 리스트 테이블 헤더는 센터 정렬 */
    .product-list th { text-align: center; }
    .product-list td { text-align: center; }

    input[type="text"], select {
        width: 100%;
        padding: 8px;
        border: 1px solid #ddd;
        border-radius: 4px;
        font-size: 13px;
    }

    /* [라디오 버튼 그룹] */
    .radio-group { padding: 5px 0; }
    .radio-group input[type="radio"] { display: none; }
    .radio-label {
        display: inline-block;
        padding: 6px 15px;
        margin-right: 5px;
        border: 1px solid #ddd;
        border-radius: 20px;
        cursor: pointer;
        background: #fff;
        font-size: 13px;
        transition: all 0.2s;
    }
    .radio-group input[type="radio"]:checked + .radio-label {
        background: #2196F3;
        color: #fff;
        border-color: #2196F3;
    }

    /* [버튼 스타일] */
    .btn-wrap {
        margin-top: 20px;
        display: flex;
        justify-content: flex-end;
        gap: 10px;
    }
    .btn {
        padding: 8px 20px;
        font-size: 13px;
        font-weight: 600;
        border-radius: 4px;
        border: none;
        transition: filter 0.2s;
        cursor: pointer;
    }
    .save-btn { background-color: #2196F3; color: #fff; }
    .cancel-btn { background-color: #ff4b4b; color: #fff; }
    .save-btn:hover, .cancel-btn:hover { filter: brightness(0.9); }

    /* [페이징 스타일] */
    .pagination-wrap {
        display: flex;
        justify-content: center;
        margin-top: 30px;
    }
    .pagination {
        display: flex;
        list-style: none;
        padding: 0;
        gap: 5px;
    }
    .pagination li a {
        display: block;
        padding: 8px 12px;
        border: 1px solid #ddd;
        color: #333;
        text-decoration: none;
        border-radius: 4px;
        background: #fff;
    }
    .pagination li.active a {
        background-color: #2196F3;
        color: white;
        border-color: #2196F3;
    }
    .pagination li a:hover:not(.active) {
        background-color: #f5f5f5;
    }

    .page-title {
        font-size: 20px;
        font-weight: 700;
        margin-bottom: 20px;
        padding-bottom: 15px;
        border-bottom: 2px solid #333;
    }
    
    .label { padding: 4px 8px; border-radius: 4px; font-size: 11px; color: #fff; }
    .label-success { background-color: #28a745; }
    .label-default { background-color: #6c757d; }
</style>
</head>

<body>
    <%@ include file="../common/admin_header.jsp" %>

    <div id="wrap">
        <aside>
            <div class="user-profile">
                <span class="user-id-text">
                    <%= session.getAttribute("adminId") != null ? session.getAttribute("adminId") : "" %>님
                </span>
                <button type="button" class="btn-logout" onclick="location.href='../login/logout.jsp'">
                    <i class="fas fa-power-off"></i> LOGOUT
                </button>
            </div>
            
            <div class="side-menu-item side-selected" onclick="location.href='${pageContext.request.contextPath}/admin_Image/product_main.jsp'">상품목록</div>
            <div class="side-menu-item" onclick="location.href='${pageContext.request.contextPath}/admin_Image/product_add.jsp'">상품등록</div>
            <div class="side-menu-item" onclick="location.href='${pageContext.request.contextPath}/admin_Image/product_update.jsp'">상품수정</div>
            <div class="side-menu-item" onclick="location.href='${pageContext.request.contextPath}/admin_Image/product_category.jsp'">카테고리설정</div>
        </aside>

        <div class="main-content-wrap">
            <main>
                <div class="page-title">상품 목록</div>
                
                <form id="searchForm" action="product_main.jsp" method="GET">
                    <div id="table-wrap">
                        <table class="mainTable">
                            <colgroup>
                                <col style="width: 15%;">
                                <col style="width: 35%;">
                                <col style="width: 15%;">
                                <col style="width: 35%;">
                            </colgroup>
                            <tr>
                                <th>상품명</th>
                                <td><input type="text" name="productName" id="productName" value="${param.productName}"></td>
                                <th>상품코드</th>
                                <td><input type="text" name="productCode" id="productCode" value="${param.productCode}"></td>
                            </tr>
                            <tr>
                                <th>판매가격</th>
                                <td>
                                    <select name="priceRange" id="priceSelect">
                                        <option value="">전체 가격</option>
                                        <option value="3000d" ${param.priceRange == '3000d' ? 'selected' : ''}>3,000p 미만</option>
                                        <option value="5000d" ${param.priceRange == '5000d' ? 'selected' : ''}>3,000 - 5,000p 미만</option>
                                        <option value="10000d" ${param.priceRange == '10000d' ? 'selected' : ''}>5,000 - 10,000p 미만</option>
                                        <option value="10000up" ${param.priceRange == '10000up' ? 'selected' : ''}>10,000p 이상</option>
                                    </select>
                                </td>
                                <th>확장자</th>
                                <td>
                                    <select name="extension" id="extensionSelect">
                                        <option value="">전체</option>
                                        <option value="JPG" ${param.extension == 'JPG' ? 'selected' : ''}>JPG</option>
                                        <option value="PNG" ${param.extension == 'PNG' ? 'selected' : ''}>PNG</option>
                                        <option value="PSD" ${param.extension == 'PSD' ? 'selected' : ''}>PSD</option>
                                        <option value="AI" ${param.extension == 'AI' ? 'selected' : ''}>AI</option>
                                    </select>
                                </td>
                            </tr>
                            <tr>
                                <th>진열상태</th>
                                <td colspan="3">
                                    <div class="radio-group">
                                        <input type="radio" id="displayY" name="displayStatus" value="Y" ${param.displayStatus == 'Y' ? 'checked' : ''}>
                                        <label for="displayY" class="radio-label">진열함</label>
                                        
                                        <input type="radio" id="displayN" name="displayStatus" value="N" ${param.displayStatus == 'N' ? 'checked' : ''}>
                                        <label for="displayN" class="radio-label">진열안함</label>
                                    </div>
                                </td>
                            </tr>
                            <tr>
                                <th>카테고리선택</th>
                                <td colspan="3">
                                    <select name="category" id="categorySelect" style="max-width: 300px;">
                                        <option value="">-- 분류를 선택하세요 --</option>
                                        <c:forEach var="cat" items="${categoryList}">
                                            <option value="${cat.categoryId}" ${param.category == cat.categoryId ? 'selected' : ''}>
                                                ${cat.categoryName}
                                            </option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>
                        </table>
                    </div>
                    
                    <div class="btn-wrap">
                        <input type="submit" value="검색" class="btn save-btn">
                        <button type="button" id="btnDelete" class="btn cancel-btn">선택 삭제</button>
                    </div>
                </form>

                <div id="table-wrap" style="margin-top: 30px;">
                    <table class="product-list">
                        <colgroup>
                            <col style="width: 5%;">
                            <col style="width: 10%;">
                            <col style="width: 35%;">
                            <col style="width: 15%;">
                            <col style="width: 10%;">
                            <col style="width: 10%;">
                            <col style="width: 10%;">
                            <col style="width: 5%;">
                        </colgroup>
                        <thead>
                            <tr>
                                <th><input type="checkbox" id="checkAll"></th> 
                                <th>미리보기</th>
                                <th>상품명</th>
                                <th>카테고리</th>
                                <th>조회수</th>
                                <th>가격</th>
                                <th>상태</th>
                                <th>확장자</th>
                            </tr>
                        </thead>
                        <tbody id="productTableBody">
                            <c:choose>
                                <c:when test="${not empty productList}">
                                   <c:forEach var="product" items="${productList}">
                                        <tr>
                                            <td>
                                                <input type="checkbox" name="productChk" value="${product.imageId}">
                                            </td>
                                            <td>
                                                <c:set var="tUrl" value="${product.thumbnailUrl}" />
                                                <c:set var="finalUrl" value="${tUrl.startsWith('/') ? tUrl : '/'.concat(tUrl)}" />
                                                
                                                <img src="${pageContext.request.contextPath}${finalUrl}" 
                                                     style="width:60px; height:60px; object-fit:cover; border-radius: 4px;"
                                                     onerror="this.src='${pageContext.request.contextPath}/common/images/cam.png'">
                                            </td>
                                            <td style="text-align: left; padding-left: 20px;">${product.title}</td>
                                            <td>${product.categoryName}</td>
                                            <td>${product.views}</td>
                                            <td>${product.price}</td>
                                            <td>
                                                <span class="label ${product.onSale eq 'Y' ? 'label-success' : 'label-default'}">
                                                    ${product.onSale eq 'Y' ? '판매중' : '판매안함'}
                                                </span>
                                            </td>
                                            <td>${product.extension}</td>
                                        </tr>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <tr>
                                        <td colspan="8" style="text-align:center; padding: 50px 0; color: #999;">조회된 상품이 없습니다.</td>
                                    </tr>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>

                <div class="pagination-wrap">
                    <ul class="pagination">
                        <%-- '이전' 버튼 --%>
                        <c:if test="${paging.prev}">
                            <li>
                                <a href="product_main.jsp?currentPage=${paging.startPage - 1}&productName=${param.productName}&productCode=${param.productCode}&priceRange=${param.priceRange}&extension=${param.extension}&displayStatus=${param.displayStatus}&category=${param.category}">&lt;</a>
                            </li>
                        </c:if>

                        <%-- 페이지 번호 출력 --%>
                        <c:forEach var="num" begin="${paging.startPage}" end="${paging.endPage}">
                            <li class="${paging.currentPage == num ? 'active' : ''}">
                                <a href="product_main.jsp?currentPage=${num}&productName=${param.productName}&productCode=${param.productCode}&priceRange=${param.priceRange}&extension=${param.extension}&displayStatus=${param.displayStatus}&category=${param.category}">
                                    ${num}
                                </a>
                            </li>
                        </c:forEach>

                        <%-- '다음' 버튼 --%>
                        <c:if test="${paging.next}">
                            <li>
                                <a href="product_main.jsp?currentPage=${paging.endPage + 1}&productName=${param.productName}&productCode=${param.productCode}&priceRange=${param.priceRange}&extension=${param.extension}&displayStatus=${param.displayStatus}&category=${param.category}">&gt;</a>
                            </li>
                        </c:if>
                    </ul>
                </div>
            </main>
        </div>
    </div>

<script>
$(function(){
    // 1. 전체 선택/해제 기능
    $("#checkAll").click(function(){
        $("input[name='productChk']").prop("checked", this.checked);
    });

    // 2. 삭제 버튼 클릭 이벤트
    $("#btnDelete").click(function(){
        const selectedItems = $("input[name='productChk']:checked");
        
        if(selectedItems.length === 0) {
            alert("삭제할 상품을 선택해주세요.");
            return;
        }

        if(confirm("선택한 " + selectedItems.length + "개의 상품을 삭제하시겠습니까?")) {
            const idList = [];
            selectedItems.each(function() {
                idList.push($(this).val());
            });

            $.ajax({
                url: "product_delete_process.jsp",
                type: "POST",
                traditional: true, // 배열 전송을 위해 필수
                data: { "ids": idList },
                success: function(response) {
                    if(response.trim() === "success") {
                        alert("성공적으로 삭제되었습니다.");
                        location.reload(); // 페이지 새로고침
                    } else {
                        alert("삭제 도중 오류가 발생했습니다.");
                    }
                },
                error: function() {
                    alert("서버 통신 오류가 발생했습니다.");
                }
            });
        }
    });
});
</script>
</body>
</html>