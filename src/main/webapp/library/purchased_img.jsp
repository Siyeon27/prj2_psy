<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="service.DownloadService" %> <%-- [변경] Service 교체 --%>
<%@ page import="dto.DownloadDTO" %>         <%-- [변경] DTO 교체 --%>
<%
    String ctx = request.getContextPath();
    // [로그인 체크]
    String userId = (String) session.getAttribute("loginId");
    
    if (userId == null) {
        out.println("<script>");
        out.println("alert('로그인이 필요한 서비스입니다.');");
        out.println("location.href='" + ctx + "/login/login.jsp';");
        out.println("</script>");
        return;
    }
    
    // --- [1. 파라미터 수신] ---
    String sortParam = request.getParameter("sort");
    if(sortParam == null || sortParam.isEmpty()) {
        sortParam = "recent";
    }

    String sizeParam = request.getParameter("size");
    int itemsPerPage = 12; 
    if(sizeParam != null && !sizeParam.isEmpty()) {
        try {
            itemsPerPage = Integer.parseInt(sizeParam);
        } catch(NumberFormatException e) {
            itemsPerPage = 12;
        }
    }

    // --- [2. Service 연동 (변경됨)] ---
    // 기존 PurchasedImgService 대신 DownloadService 사용
    DownloadService ds = new DownloadService(); 
    
    // Service를 통해 리스트 조회 (정렬 파라미터 전달)
    List<DownloadDTO> purchasedList = ds.getDownloadList(userId, sortParam);

    // --- [3. 페이지네이션 로직 (기존 유지)] ---
    String pageParam = request.getParameter("page");
    int currentPage = 1;
    if (pageParam != null && !pageParam.isEmpty()) {
        try {
            currentPage = Integer.parseInt(pageParam);
        } catch(NumberFormatException e) {
            currentPage = 1;
        }
    }

    int totalItems = purchasedList != null ? purchasedList.size() : 0;
    int totalPages = (int) Math.ceil((double)totalItems / itemsPerPage);

    if (currentPage < 1) currentPage = 1;
    if (currentPage > totalPages && totalPages > 0) currentPage = totalPages;

    int startIndex = (currentPage - 1) * itemsPerPage;
    int endIndex = Math.min(startIndex + itemsPerPage, totalItems);
    
    List<DownloadDTO> currentDisplayList = new ArrayList<>();
    if (totalItems > 0 && purchasedList != null) {
        currentDisplayList = purchasedList.subList(startIndex, endIndex);
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>구매한 이미지 - Crepic</title>
    <link rel="shortcut icon" href="<%= ctx %>/common/images/favicon.ico">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    
    <style type="text/css">
        /* 기존 CSS 스타일 유지 */
        body { margin: 0; padding: 0; background-color: #f5f6f7; }
        #wrap { display: flex; flex-direction: column; min-height: 100vh; }
        .main-wrapper { display: flex; width: 100%; min-height: calc(100vh - 200px); border-top: 1px solid #eee; }
        .content-body { flex-grow: 1; background: #f5f6f7; padding: 40px; display: flex; flex-direction: column; align-items: center; }
        .purchased-container { width: 100%; max-width: 1000px; }
        .page-title { text-align: center; font-size: 28px; color: #444; margin-bottom: 40px; font-weight: 300; }
        
        .filter-wrapper { display: flex; justify-content: flex-end; gap: 10px; margin-bottom: 20px; }
        .custom-select { padding: 6px 12px; border: 1px solid #ddd; border-radius: 4px; font-size: 13px; color: #555; outline: none; background-color: #fff; cursor: pointer; }
        
        .purchase-list { display: flex; flex-direction: column; gap: 20px; margin-bottom: 60px; }
        .purchase-item { background: #fff; border: 1px solid #ddd; border-radius: 0; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
        .item-row { display: flex; align-items: center; text-align: center; }
        
        .col-download-no { flex: 2; }
        .col-image { flex: 2; }
        .col-ext { flex: 1; }
        .col-date { flex: 2; }
        .col-period { flex: 1.5; }
        .col-status { flex: 1.5; }

        .item-header { background-color: #e9ecef; padding: 12px 0; border-bottom: 1px solid #ddd; font-size: 13px; font-weight: bold; color: #555; }
        .item-body { padding: 20px 0; font-size: 14px; color: #333; }
        .thumb-img { width: 100px; height: 60px; object-fit: cover; border-radius: 4px; border: 1px solid #eee; }
        .text-date { color: #888; font-size: 13px; }
        .text-period { color: #333; font-weight: bold; }
        .btn-redownload { color: #3b82f6; font-weight: bold; font-size: 13px; text-decoration: none; cursor: pointer; }
        .btn-redownload:hover { text-decoration: underline; }
        .status-expired { color: #999; font-size: 13px; }

        .pagination-wrapper { display: flex; justify-content: center; margin-bottom: 20px; }
        .custom-pagination { display: flex; list-style: none; padding: 0; margin: 0; border-radius: 4px; box-shadow: 0 2px 5px rgba(0,0,0,0.05); }
        .page-link { display: flex; align-items: center; justify-content: center; min-width: 40px; height: 40px; border: 1px solid #dee2e6; background-color: #fff; color: #555; text-decoration: none; font-size: 14px; font-weight: 500; margin-left: -1px; transition: all 0.2s; }
        .page-item:first-child .page-link { border-top-left-radius: 4px; border-bottom-left-radius: 4px; }
        .page-item:last-child .page-link { border-top-right-radius: 4px; border-bottom-right-radius: 4px; }
        .page-item.active .page-link { background-color: #3b82f6; border-color: #3b82f6; color: #fff; z-index: 1; font-weight: 600; }
        .page-item.disabled .page-link { color: #ccc; pointer-events: none; background-color: #f9f9f9; }
        .page-item .page-link:hover:not(.active) { background-color: #f1f3f5; color: #333; z-index: 2; }
        .page-link i { font-size: 12px; }
    </style>
    
    <script>
        $(document).ready(function() {
            $('#sortSelect, #sizeSelect').on('change', function() {
                const sort = $('#sortSelect').val();
                const size = $('#sizeSelect').val();
                location.href = "purchased_img.jsp?sort=" + sort + "&size=" + size + "&page=1";
            });
        });
    </script>
</head>
<body>

<div id="wrap">
    <jsp:include page="../common/header.jsp"/>
    
    <div class="main-wrapper">
        <jsp:include page="../common/sidebar.jsp">
            <jsp:param name="activeMenu" value="purchased"/>
        </jsp:include>

        <main class="content-body">
            <div class="purchased-container">
                
                <h2 class="page-title">구매한 이미지</h2>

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

                <div class="purchase-list">
                    <% 
                    if (currentDisplayList.isEmpty()) {
                    %>
                        <div style="text-align: center; padding: 50px; color: #999;">구매한 이미지가 없습니다.</div>
                    <%
                    } else {
                        // [변경] DownloadDTO 사용
                        for (DownloadDTO dto : currentDisplayList) { 
                            boolean isActive = dto.getRemainingDays() >= 0;
                    %>
                        <div class="purchase-item">
                            <div class="item-row item-header">
                                <div class="col-download-no">다운로드 번호</div>
                                <div class="col-image">이미지</div>
                                <div class="col-ext">확장자</div>
                                <div class="col-date">구매 날짜</div>
                                <div class="col-period">재다운로드 잔여일</div>
                                <div class="col-status">상태</div>
                            </div>
                            <div class="item-row item-body">
                                <div class="col-download-no"><%= dto.getDownloadId() %></div>
                                <div class="col-image">
                                    <img src="<%= ctx %><%= dto.getThumbnailUrl() %>" class="thumb-img" alt="Thumbnail">
                                </div>
                                <div class="col-ext"><%= dto.getExtension() %></div>
                                <div class="col-date text-date"><%= dto.getStartDate() %></div>
                                <div class="col-period text-period">
                                    <%= isActive ? dto.getRemainingDays() + "일" : "-" %>
                                </div>
                                <div class="col-status">
                                    <% if (isActive) { %>
                                        <a href="<%= ctx %>/userImage/ImageDetail.jsp?id=<%= dto.getImageId() %>" class="btn-redownload">
										    재다운로드 가능
										</a>
                                    <% } else { %>
                                        <span class="status-expired">기간 만료</span>
                                    <% } %>
                                </div>
                            </div>
                        </div>
                    <% 
                        }
                    } 
                    %>
                </div>

                <div class="pagination-wrapper">
                    <ul class="custom-pagination">
                        
                        <li class="page-item <%= (currentPage == 1) ? "disabled" : "" %>">
                            <a class="page-link" href="?page=<%= currentPage - 1 %>&sort=<%= sortParam %>&size=<%= itemsPerPage %>" aria-label="Previous">
                                <i class="fa-solid fa-angle-left"></i>
                            </a>
                        </li>
                        
                        <% for (int i = 1; i <= totalPages; i++) { %>
                            <li class="page-item <%= (i == currentPage) ? "active" : "" %>">
                                <a class="page-link" href="?page=<%= i %>&sort=<%= sortParam %>&size=<%= itemsPerPage %>"><%= i %></a>
                            </li>
                        <% } %>
                        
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