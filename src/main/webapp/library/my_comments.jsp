<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="service.CommentService" %>
<%@ page import="dto.CommentDTO" %>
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
    
    // 2. 파라미터 수신
    int currentPage = 1;
    String pageParam = request.getParameter("page");
    if (pageParam != null && !pageParam.isEmpty()) {
        try { currentPage = Integer.parseInt(pageParam); } catch(Exception e) {}
    }

    // [추가] 개수 선택 (10 -> 12로 기본값 변경 권장, 그리드에 맞추기 위해)
    int itemsPerPage = 12; 
    String sizeParam = request.getParameter("size");
    if(sizeParam != null && !sizeParam.isEmpty()) {
        try { itemsPerPage = Integer.parseInt(sizeParam); } catch(Exception e) {}
    }

    // 3. Service 호출
    CommentService cs = new CommentService();
    List<CommentDTO> commentList = cs.getMyComments(userId);

    // 4. 페이지네이션 (메모리 페이징 방식 유지)
    int totalItems = commentList.size();
    int totalPages = (int) Math.ceil((double)totalItems / itemsPerPage);

    if (currentPage < 1) currentPage = 1;
    if (currentPage > totalPages && totalPages > 0) currentPage = totalPages;

    int startIndex = (currentPage - 1) * itemsPerPage;
    int endIndex = Math.min(startIndex + itemsPerPage, totalItems);
    
    List<CommentDTO> currentDisplayList = new ArrayList<>();
    if (totalItems > 0) {
        currentDisplayList = commentList.subList(startIndex, endIndex);
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>내 댓글 보기 - Crepic</title>
    <link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

    <style type="text/css">
        body { margin: 0; padding: 0; background-color: #f5f6f7; }
        #wrap { display: flex; flex-direction: column; min-height: 100vh; }
        .main-wrapper { display: flex; width: 100%; min-height: calc(100vh - 200px); border-top: 1px solid #eee; }
        .content-body { flex-grow: 1; background: #f5f6f7; padding: 40px; display: flex; flex-direction: column; align-items: center; }
        
        .comments-container { width: 100%; max-width: 1000px; }
        .page-title { text-align: center; font-size: 28px; color: #444; margin-bottom: 40px; font-weight: 300; }
        
        /* [추가] 필터 영역 */
        .filter-wrapper { display: flex; justify-content: flex-end; margin-bottom: 20px; }
        .custom-select { padding: 6px 12px; border: 1px solid #ddd; border-radius: 4px; font-size: 13px; color: #555; outline: none; background-color: #fff; cursor: pointer; }

        .comment-box { background: #fff; border: 1px solid #ddd; margin-bottom: 40px; }
        .comment-item { display: flex; align-items: center; padding: 30px; border-bottom: 1px solid #eee; gap: 20px; }
        .comment-item:last-child { border-bottom: none; }
        .target-thumb { width: 80px; height: 80px; object-fit: cover; border-radius: 4px; border: 1px solid #f0f0f0; }
        .profile-avatar { width: 50px; height: 50px; background-color: #ccc; border-radius: 50%; display: flex; align-items: center; justify-content: center; color: #fff; font-size: 24px; }
        .comment-content-area { flex: 1; display: flex; flex-direction: column; gap: 5px; }
        .comment-text { font-size: 16px; color: #333; }
        .comment-text strong { font-weight: 600; color: #333; }
        .comment-date { font-size: 13px; color: #999; }
        
        .pagination-wrapper { display: flex; justify-content: center; margin-bottom: 20px; }
        .custom-pagination { display: flex; list-style: none; padding: 0; margin: 0; border-radius: 4px; box-shadow: 0 2px 5px rgba(0,0,0,0.05); }
        .page-link { display: flex; align-items: center; justify-content: center; min-width: 32px; height: 32px; border: 1px solid #dee2e6; background-color: #fff; color: #555; text-decoration: none; font-size: 13px; margin-left: -1px; }
        .page-item:first-child .page-link { border-top-left-radius: 4px; border-bottom-left-radius: 4px; }
        .page-item:last-child .page-link { border-top-right-radius: 4px; border-bottom-right-radius: 4px; }
        .page-item.active .page-link { background-color: #3b82f6; border-color: #3b82f6; color: #fff; font-weight: bold; }
        .page-item.disabled .page-link { color: #ccc; pointer-events: none; background-color: #f9f9f9; }
		.title-link { text-decoration: none; color: #333; transition: color 0.2s; }
		.title-link:hover { color: #3b82f6; text-decoration: underline; }
    </style>
    
    <script>
        $(document).ready(function() {
            // [추가] 개수 변경 시 이동
            $('#sizeSelect').on('change', function() {
                const size = $(this).val();
                location.href = "my_comments.jsp?size=" + size + "&page=1";
            });
        });
    </script>
</head>
<body>

<div id="wrap">
    <jsp:include page="../common/header.jsp"/>
    
    <div class="main-wrapper">
        <jsp:include page="../common/sidebar.jsp">
            <jsp:param name="activeMenu" value="comments"/>
        </jsp:include>

        <main class="content-body">
            <div class="comments-container">
                <h2 class="page-title">내 댓글 보기</h2>

                <div class="filter-wrapper">
                    <select id="sizeSelect" class="custom-select">
                        <option value="12" <%= itemsPerPage == 12 ? "selected" : "" %>>12개씩 보기</option>
                        <option value="24" <%= itemsPerPage == 24 ? "selected" : "" %>>24개씩 보기</option>
                    </select>
                </div>

                <div class="comment-box">
                    <% if (currentDisplayList.isEmpty()) { %>
                        <div style="text-align: center; padding: 50px; color: #999;">작성한 댓글이 없습니다.</div>
                    <% } else {
                        for (CommentDTO dto : currentDisplayList) { 
                    %>
                        <div class="comment-item">
                            <img src="<%= ctx %><%= dto.getThumbnailUrl() %>" class="target-thumb" alt="Thumbnail">
                            <div class="profile-avatar">
                                <i class="fa-solid fa-user"></i>
                            </div>
                            <div class="comment-content-area">
                                <div class="comment-text">
                                    <a href="<%= ctx %>/userImage/ImageDetail.jsp?id=<%= dto.getImageId() %>" class="title-link">
								        <strong><%= dto.getTitle() %></strong>
								    </a> 이미지에 댓글을 달았습니다.<br/>
                                    <span style="color: #666; font-size: 14px;">"<%= dto.getContent() %>"</span>
                                </div>
                                <div class="comment-date">
                                    <%= dto.getCommentDate() %>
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
                            <a class="page-link" href="?page=<%= currentPage - 1 %>&size=<%= itemsPerPage %>">
                                <i class="fa-solid fa-angle-left"></i>
                            </a>
                        </li>
                        <% 
                            int pageStart = Math.max(1, currentPage - 2);
                            int pageEnd = Math.min(totalPages, currentPage + 2);
                            for (int i = pageStart; i <= pageEnd; i++) { 
                        %>
                            <li class="page-item <%= (i == currentPage) ? "active" : "" %>">
                                <a class="page-link" href="?page=<%= i %>&size=<%= itemsPerPage %>"><%= i %></a>
                            </li>
                        <% } %>
                        <li class="page-item <%= (currentPage == totalPages) ? "disabled" : "" %>">
                            <a class="page-link" href="?page=<%= currentPage + 1 %>&size=<%= itemsPerPage %>">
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