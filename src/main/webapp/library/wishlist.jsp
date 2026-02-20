<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="service.WishService" %>
<%@ page import="dto.WishDTO" %>
<%
    String ctx = request.getContextPath();

	//[로그인 체크]
	// 1. 세션에서 아이디 가져오기
	String userId = (String) session.getAttribute("loginId");
	
	// 2. 로그인되어 있지 않다면 로그인 페이지로 이동
	if (userId == null) {
	    // alert을 띄우고 이동하려면 아래 방식 사용, 바로 이동하려면 response.sendRedirect 사용
	    out.println("<script>");
	    out.println("alert('로그인이 필요한 서비스입니다.');");
	    out.println("location.href='" + ctx + "/login/login.jsp';"); // 로그인 페이지 경로 확인 필요
	    out.println("</script>");
	    return; // 중요: 아래 코드가 실행되지 않도록 여기서 멈춤
	}

    // --- [1. 파라미터 수신] ---
    // 정렬 기준 (기본값: recent)
    String sortParam = request.getParameter("sort");
    if(sortParam == null || sortParam.isEmpty()) {
        sortParam = "recent";
    }

    // 페이지당 개수 (기본값: 12)
    String sizeParam = request.getParameter("size");
    int itemsPerPage = 12; 
    if(sizeParam != null && !sizeParam.isEmpty()) {
        try {
            itemsPerPage = Integer.parseInt(sizeParam);
        } catch(NumberFormatException e) {
            itemsPerPage = 12;
        }
    }

    // --- [2. Service 연동] ---
    // DAO 직접 호출 대신 Service를 통해 조회
    WishService ws = new WishService();
    List<WishDTO> wishList = ws.getWishList(userId, sortParam);

    // --- [3. 페이지네이션 로직] ---
    String pageParam = request.getParameter("page");
    int currentPage = 1;
    if (pageParam != null && !pageParam.isEmpty()) {
        try {
            currentPage = Integer.parseInt(pageParam);
        } catch(NumberFormatException e) {
            currentPage = 1;
        }
    }

    int totalItems = wishList.size();
    int totalPages = (int) Math.ceil((double)totalItems / itemsPerPage);

    if (currentPage < 1) currentPage = 1;
    if (currentPage > totalPages && totalPages > 0) currentPage = totalPages;

    int startIndex = (currentPage - 1) * itemsPerPage;
    int endIndex = Math.min(startIndex + itemsPerPage, totalItems);
    
    List<WishDTO> currentDisplayList = new ArrayList<>();
    if (totalItems > 0) {
        currentDisplayList = wishList.subList(startIndex, endIndex);
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>좋아하는 이미지 - Crepic</title>
    <link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script>
    <style>
        /* 기존 CSS 유지 */
        body { margin: 0; padding: 0; background-color: #f5f6f7; }
        #wrap { display: flex; flex-direction: column; min-height: 100vh; }
        .main-wrapper { display: flex; width: 100%; min-height: calc(100vh - 200px); border-top: 1px solid #eee; }
        .content-body { flex-grow: 1; background: #f5f6f7; padding: 40px; display: flex; flex-direction: column; align-items: center; }
        .likes-container { width: 100%; max-width: 1000px; }
        .page-header-bar { text-align: center; font-size: 28px; color: #444; margin-bottom: 40px; font-weight: 300; }
        
        .filter-wrapper { display: flex; justify-content: flex-end; gap: 10px; margin-bottom: 20px; }
        .custom-select { padding: 8px 12px; border: 1px solid #ddd; border-radius: 4px; font-size: 13px; color: #555; outline: none; cursor: pointer; background-color: #fff; }
        
        .image-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 20px; margin-bottom: 60px; }
        .image-card { position: relative; background: #fff; padding: 12px; border-radius: 12px; box-shadow: 0 2px 8px rgba(0,0,0,0.06); transition: transform 0.2s, box-shadow 0.2s; cursor: pointer; }
        .image-card:hover { transform: translateY(-5px); box-shadow: 0 8px 20px rgba(0,0,0,0.12); }
        .image-card img { width: 100%; height: 180px; object-fit: cover; border-radius: 6px; display: block; }
        
        .heart-icon { position: absolute; top: 22px; left: 22px; font-size: 24px; color: #ff4757; z-index: 10; transition: color 0.3s, transform 0.2s; filter: drop-shadow(0 0 2px rgba(0,0,0,0.2)); }
        .image-card.unliked .heart-icon { color: #fff; text-shadow: 0 0 3px rgba(0,0,0,0.5); transform: scale(0.9); }
        
        /* 페이지네이션 CSS */
        .pagination-wrapper { display: flex; justify-content: center; margin-bottom: 20px; }
        .custom-pagination { display: flex; list-style: none; padding: 0; margin: 0; border-radius: 4px; box-shadow: 0 2px 5px rgba(0,0,0,0.05); }
        .page-link { display: flex; align-items: center; justify-content: center; min-width: 40px; height: 40px; border: 1px solid #dee2e6; background-color: #fff; color: #555; text-decoration: none; font-size: 14px; font-weight: 500; margin-left: -1px; transition: all 0.2s; }
        .page-item:first-child .page-link { border-top-left-radius: 4px; border-bottom-left-radius: 4px; }
        .page-item:last-child .page-link { border-top-right-radius: 4px; border-bottom-right-radius: 4px; }
        .page-item.active .page-link { background-color: #3b82f6; border-color: #3b82f6; color: #fff; z-index: 1; font-weight: 600; }
        .page-item.disabled .page-link { color: #ccc; pointer-events: none; background-color: #f9f9f9; }
        .page-item .page-link:hover:not(.active) { background-color: #f1f3f5; color: #333; z-index: 2; }
    </style>
    
    <script>
        $(document).ready(function() {
            // [기존] 이미지 카드 클릭 이벤트 (하트 토글)
            $('.image-card').on('click', function(e) {
                e.preventDefault();
                const $card = $(this);
                const imageId = $card.data('id'); 
                
                $.ajax({
                    url: 'wish_process.jsp', 
                    type: 'POST',
                    data: { imageId: imageId },
                    dataType: 'json', 
                    success: function(response) {
                        if (response.success) {
                            if (response.status === 'removed') {
                                $card.addClass('unliked');
                            } else if (response.status === 'added') {
                                $card.removeClass('unliked');
                            }
                        } else {
                            alert("오류 발생: " + response.message);
                        }
                    },
                    error: function(xhr, status, error) {
                        console.error("AJAX Error:", error);
                        alert("서버 통신 중 오류가 발생했습니다.");
                    }
                });
            });

            // [신규] 필터/정렬 변경 시 페이지 이동 스크립트
            $('#sortSelect, #sizeSelect').on('change', function() {
                const sort = $('#sortSelect').val();
                const size = $('#sizeSelect').val();
                // 페이지는 1페이지로 초기화
                location.href = "wishlist.jsp?sort=" + sort + "&size=" + size + "&page=1";
            });
        });
    </script>
</head>
<body>

<div id="wrap">
    <jsp:include page="../common/header.jsp"/>
    
    <div class="main-wrapper">
        <jsp:include page="../common/sidebar.jsp">
            <jsp:param name="activeMenu" value="likes"/>
        </jsp:include>

        <main class="content-body">
            <div class="likes-container">
                <div class="page-header-bar">
                    좋아하는 이미지
                </div>

                <div class="filter-wrapper">
                    <select id="sortSelect" class="custom-select">
                        <option value="recent" <%= "recent".equals(sortParam) ? "selected" : "" %>>최신순</option>
                        <option value="oldest" <%= "oldest".equals(sortParam) ? "selected" : "" %>>오래된순</option>
                    </select>
                    
                    <select id="sizeSelect" class="custom-select">
                        <option value="12" <%= itemsPerPage == 12 ? "selected" : "" %>>12개씩 보기</option>
                        <option value="24" <%= itemsPerPage == 24 ? "selected" : "" %>>24개씩 보기</option>
                    </select>
                </div>

                <div class="image-grid">
                    <% if (currentDisplayList.isEmpty()) { %>
                        <div style="grid-column: span 4; text-align: center; padding: 50px; color: #999;">
                            좋아하는 이미지가 없습니다.
                        </div>
                    <% } else { 
                        for (WishDTO dto : currentDisplayList) { 
                    %>
                        <div class="image-card" data-id="<%= dto.getImageId() %>">
                            <i class="fa-solid fa-heart heart-icon"></i>
                            <img src="<%= ctx %><%= dto.getThumbnailUrl() %>" alt="<%= dto.getTitle() %>">
                        </div>
                    <% 
                        }
                    } 
                    %>
                </div>

                <div class="pagination-wrapper">
                    <ul class="custom-pagination">
                        <%-- 이전 버튼 --%>
                        <li class="page-item <%= (currentPage == 1) ? "disabled" : "" %>">
                            <a class="page-link" href="?page=<%= currentPage - 1 %>&sort=<%= sortParam %>&size=<%= itemsPerPage %>" aria-label="Previous">
                                <i class="fa-solid fa-angle-left"></i>
                            </a>
                        </li>
                        
                        <%-- 페이지 번호 --%>
                        <% for (int i = 1; i <= totalPages; i++) { %>
                            <li class="page-item <%= (i == currentPage) ? "active" : "" %>">
                                <a class="page-link" href="?page=<%= i %>&sort=<%= sortParam %>&size=<%= itemsPerPage %>"><%= i %></a>
                            </li>
                        <% } %>
                        
                        <%-- 다음 버튼 --%>
                        <li class="page-item <%= (currentPage == totalPages) ? "disabled" : "" %>">
                            <a class="page-link" href="?page=<%= currentPage + 1 %>&sort=<%= sortParam %>&size=<%= itemsPerPage %>" aria-label="Next">
                                <i class="fa-solid fa-angle-right"></i>
                            </a>
                        </li>
                    </ul>
                </div>
                
            </div>
            <jsp:include page="/common/chat.jsp" />
        </main>
    </div>
    <jsp:include page="../common/footer.jsp"/>
</div>

</body>
</html>