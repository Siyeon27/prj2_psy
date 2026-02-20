<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="service.UsageService" %>
<%@ page import="dto.UsageDTO" %>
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
    int currentPage = 1;
    String pageParam = request.getParameter("page");
    if (pageParam != null && !pageParam.isEmpty()) {
        try { currentPage = Integer.parseInt(pageParam); } catch(Exception e) {}
    }

    String sortParam = request.getParameter("sort");
    if(sortParam == null || sortParam.isEmpty()) sortParam = "recent";

    String sizeParam = request.getParameter("size");
    int pageSize = 12;
    if(sizeParam != null && !sizeParam.isEmpty()) {
        try { pageSize = Integer.parseInt(sizeParam); } catch(Exception e) {}
    }
    

    // --- [2. Service 연동 (변경된 구조 적용)] ---
    UsageService service = new UsageService();
    // 전체 목록을 가져옵니다. (DAO가 정렬된 결과를 반환함)
    List<UsageDTO> fullList = service.getUsageHistory(userId, sortParam);
    
    // --- [3. 페이지네이션 로직 (JSP 처리)] ---
    int totalCount = (fullList != null) ? fullList.size() : 0;
    int totalPages = (int) Math.ceil((double)totalCount / pageSize);

    if (currentPage < 1) currentPage = 1;
    if (currentPage > totalPages && totalPages > 0) currentPage = totalPages;

    int startIndex = (currentPage - 1) * pageSize;
    int endIndex = Math.min(startIndex + pageSize, totalCount);
    
    List<UsageDTO> currentDisplayList = new ArrayList<>();
    if (totalCount > 0 && fullList != null) {
        currentDisplayList = fullList.subList(startIndex, endIndex);
    }

    DecimalFormat df = new DecimalFormat("#,###");
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy.MM.dd HH:mm");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>사용 내역 - Crepic</title>
    <link rel="shortcut icon" href="<%= ctx %>/common/images/favicon.ico">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

    <style type="text/css">
        body { margin: 0; padding: 0; background-color: #f5f6f7; }
        #wrap { display: flex; flex-direction: column; min-height: 100vh; }
        .main-wrapper { display: flex; width: 100%; min-height: calc(100vh - 200px); border-top: 1px solid #eee; }
        .content-body { flex-grow: 1; background: #f5f6f7; padding: 40px; display: flex; flex-direction: column; align-items: center; }
        .usage-container { width: 100%; max-width: 900px; } 
        
        .page-title { text-align: center; font-size: 28px; color: #444; margin-bottom: 40px; font-weight: 300; }
        .filter-wrapper { display: flex; justify-content: flex-end; gap: 10px; margin-bottom: 20px; }
        .custom-select { padding: 6px 12px; border: 1px solid #ddd; border-radius: 4px; font-size: 13px; color: #555; outline: none; background-color: #fff; cursor: pointer; }

        /* --- 리스트 스타일 (기존 디자인 유지) --- */
        .usage-list { display: flex; flex-direction: column; gap: 15px; margin-bottom: 60px; }
        
        .usage-card {
            display: flex;
            align-items: center;
            background: #fff;
            border: 1px solid #e1e1e1;
            border-radius: 12px;
            padding: 20px;
            transition: transform 0.2s, box-shadow 0.2s;
        }
        
        .usage-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
        }

        .card-thumb {
            width: 80px;
            height: 80px;
            border-radius: 8px;
            overflow: hidden;
            flex-shrink: 0;
            border: 1px solid #f0f0f0;
            margin-right: 20px;
        }
        .card-thumb img { width: 100%; height: 100%; object-fit: cover; }

        .card-info { flex-grow: 1; display: flex; flex-direction: column; gap: 4px; }
        .info-title { font-size: 16px; font-weight: bold; color: #333; text-decoration: none; }
        .info-title:hover { text-decoration: underline; }
        .info-meta { font-size: 13px; color: #888; display: flex; gap: 10px; align-items: center; }
        .info-meta span { display: flex; align-items: center; gap: 4px; }

        .card-price-area { text-align: right; min-width: 120px; }
        .price-text { font-size: 18px; font-weight: bold; color: #333; }
        .status-badge { 
            display: inline-block; 
            font-size: 12px; 
            color: #0ca678; /* 기본: 녹색 */
            background-color: #e6fcf5; 
            padding: 3px 8px; 
            border-radius: 20px; 
            margin-top: 5px; 
            font-weight: 600;
        }
        .status-badge.canceled {
            color: #dc3545; /* 취소: 빨강 */
            background-color: #ffe6e6;
        }
        
        /* 페이지네이션 */
        .pagination-wrapper { display: flex; justify-content: center; margin-bottom: 20px; }
        .custom-pagination { display: flex; list-style: none; padding: 0; margin: 0; border-radius: 4px; box-shadow: 0 2px 5px rgba(0,0,0,0.05); }
        .page-item { margin: 0; }
        .page-link { display: flex; align-items: center; justify-content: center; min-width: 40px; height: 40px; border: 1px solid #dee2e6; background-color: #fff; color: #555; text-decoration: none; font-size: 14px; font-weight: 500; margin-left: -1px; transition: all 0.2s; }
        .page-item:first-child .page-link { border-top-left-radius: 4px; border-bottom-left-radius: 4px; }
        .page-item:last-child .page-link { border-top-right-radius: 4px; border-bottom-right-radius: 4px; }
        .page-item.active .page-link { background-color: #3b82f6; border-color: #3b82f6; color: #fff; z-index: 1; font-weight: 600; }
        .page-item.disabled .page-link { color: #ccc; pointer-events: none; background-color: #f9f9f9; }
        .page-item .page-link:hover:not(.active) { background-color: #f1f3f5; color: #333; z-index: 2; }
    </style>

    <script>
        $(document).ready(function() {
            $('#sortSelect, #sizeSelect').on('change', function() {
                const sort = $('#sortSelect').val();
                const size = $('#sizeSelect').val();
                location.href = "usage_history.jsp?sort=" + sort + "&size=" + size + "&page=1";
            });
        });
    </script>
</head>
<body>

<div id="wrap">
    <jsp:include page="../common/header.jsp"/>
    
    <div class="main-wrapper">
        <jsp:include page="../common/sidebar.jsp">
            <jsp:param name="activeMenu" value="usage"/>
        </jsp:include>

        <main class="content-body">
            <div class="usage-container">
                
                <h2 class="page-title">크레딧 사용 내역</h2>

                <div class="filter-wrapper">
                    <select id="sortSelect" class="custom-select">
                        <option value="recent" <%= "recent".equals(sortParam) ? "selected" : "" %>>최신순</option>
                        <option value="oldest" <%= "oldest".equals(sortParam) ? "selected" : "" %>>오래된순</option>
                    </select>
                    <select id="sizeSelect" class="custom-select">
                        <option value="12" <%= pageSize == 12 ? "selected" : "" %>>12개씩 보기</option>
                        <option value="24" <%= pageSize == 24 ? "selected" : "" %>>24개씩 보기</option>
                    </select>
                </div>

                <div class="usage-list">
                    <% 
                    if (currentDisplayList.isEmpty()) { 
                    %>
                        <div style="text-align: center; padding: 80px 0; color: #999; background: #fff; border-radius: 12px; border: 1px solid #e1e1e1;">
                            <i class="fa-regular fa-image" style="font-size: 40px; margin-bottom: 15px; opacity: 0.5;"></i><br>
                            사용 내역이 없습니다.
                        </div>
                    <% 
                    } else {
                        // [변경] UsageDTO 필드명에 맞춰 수정
                        for (UsageDTO dto : currentDisplayList) { 
                            boolean isCanceled = "Y".equals(dto.getIsCanceled());
                            String statusLabel = isCanceled ? "취소됨" : "구매완료";
                            String statusClass = isCanceled ? "canceled" : "";
                    %>
                        <div class="usage-card">
                            <div class="card-thumb">
                                <img src="<%= ctx %><%= dto.getThumbnailUrl() %>" alt="thumb">
                            </div>
                            
                            <div class="card-info">
                                <div class="info-title">
                                    <a href="<%= ctx %>/userImage/ImageDetail.jsp?id=<%= dto.getImageId() %>" class="info-title">
										   <%= dto.getTitle() %>
									</a>
                                </div>
                                <div class="info-meta">
                                    <span>
                                        <i class="fa-regular fa-clock" style="font-size: 11px;"></i> 
                                        <%= sdf.format(dto.getPurchaseDate()) %>
                                    </span>
                                    <span style="color: #ddd;">|</span>
                                    <span>No. <%= dto.getPurchaseId() %></span>
                                </div>
                            </div>
                            
                            <div class="card-price-area">
                                <div class="price-text">
                                    - <%= df.format(dto.getPurchaseCredit()) %> C
                                </div>
                                <div class="status-badge <%= statusClass %>">
                                    <%= statusLabel %>
                                </div>
                            </div>
                        </div>
                    <% 
                        }
                    } 
                    %>
                </div>

                <% if (totalPages > 0) { %>
                <div class="pagination-wrapper">
                    <ul class="custom-pagination">
                        <li class="page-item <%= (currentPage == 1) ? "disabled" : "" %>">
                            <a class="page-link" href="?page=<%= currentPage - 1 %>&sort=<%= sortParam %>&size=<%= pageSize %>">
                                <i class="fa-solid fa-angle-left"></i>
                            </a>
                        </li>
                        <% 
                            int pageStart = Math.max(1, currentPage - 2);
                            int pageEnd = Math.min(totalPages, currentPage + 2);
                            for (int i = pageStart; i <= pageEnd; i++) { 
                        %>
                            <li class="page-item <%= (i == currentPage) ? "active" : "" %>">
                                <a class="page-link" href="?page=<%= i %>&sort=<%= sortParam %>&size=<%= pageSize %>"><%= i %></a>
                            </li>
                        <% } %>
                        <li class="page-item <%= (currentPage == totalPages) ? "disabled" : "" %>">
                            <a class="page-link" href="?page=<%= currentPage + 1 %>&sort=<%= sortParam %>&size=<%= pageSize %>">
                                <i class="fa-solid fa-angle-right"></i>
                            </a>
                        </li>
                    </ul>
                </div>
                <% } %>

            </div>
            <jsp:include page="/common/chat.jsp" />
        </main>
        
    </div>

    <jsp:include page="../common/footer.jsp"/>
</div>

</body>
</html>