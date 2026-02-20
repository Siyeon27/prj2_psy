<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List"%>
<%@ page import="java.text.SimpleDateFormat"%>
<%@ page import="dto.CommentDTO"%>
<%@ page import="service.CommentService"%>
<%
    /* ==================================================================
       [보안 및 로직 처리]
       ================================================================== */
    if (session.getAttribute("adminId") == null) {
%>
        <script>
            alert("관리자 로그인이 필요한 페이지입니다.");
            location.href = "../login/admin_login.jsp"; 
        </script>
<%
        return; 
    }

    String ctx = request.getContextPath();
    request.setCharacterEncoding("UTF-8");

    // --- [파라미터 수신] ---
    String startDate = request.getParameter("startDate");
    String endDate = request.getParameter("endDate");
    String category = request.getParameter("category");
    String keyword = request.getParameter("keyword");
    String pageStr = request.getParameter("page");
    String mode = request.getParameter("mode");
    String delId = request.getParameter("delId");

    // 기본값 설정
    if(startDate == null) startDate = "";
    if(endDate == null) endDate = "";
    if(category == null) category = "";
    if(keyword == null) keyword = "";

    // 현재 페이지 번호
    int pageNum = 1;
    if (pageStr != null && !pageStr.isEmpty()) {
        try {
            pageNum = Integer.parseInt(pageStr);
        } catch (NumberFormatException e) {
            pageNum = 1;
        }
    }

    CommentService service = new CommentService();

    // --- [삭제 로직: 개별 삭제] ---
    if ("delete".equals(mode) && delId != null) {
        int id = Integer.parseInt(delId);
        service.removeComment(id);
%>
        <script>
            alert("삭제되었습니다.");
            location.href = "comment.jsp";
        </script>
<%
        return;
    }

    // --- [삭제 로직: 일괄 삭제] ---
    if ("multiDelete".equals(mode)) {
        String[] chkIds = request.getParameterValues("chkId");
        int delCount = 0;
        if (chkIds != null && chkIds.length > 0) {
            for (String idStr : chkIds) {
                int id = Integer.parseInt(idStr);
                service.removeComment(id);
                delCount++;
            }
        }
%>
        <script>
            alert("<%=delCount%>건이 삭제되었습니다.");
            location.href = "comment.jsp";
        </script>
<%
        return;
    }

    // --- [DB에서 카테고리 목록 가져오기] ---
    // 하드코딩 대신 DB 조회
    List<String> categoryList = service.getCategoryNameList();

    // --- [페이징 계산 로직] ---
    int pageSize = 10;     
    int pageBlock = 5;     
    
    int totalCount = service.getTotalCount(startDate, endDate, category, keyword);
    int totalPage = (int)Math.ceil((double)totalCount / pageSize);
    
    int startPage = ((pageNum - 1) / pageBlock) * pageBlock + 1;
    int endPage = startPage + pageBlock - 1;
    if (endPage > totalPage) {
        endPage = totalPage;
    }

    // --- [목록 조회] ---
    List<CommentDTO> list = service.getAdminCommentList(startDate, endDate, category, keyword, pageNum);
    
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
%>

<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>댓글 관리</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+KR:wght@400;500;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css">

<%-- [헤더 설정] --%>
<% request.setAttribute("activeMenu", "inquiry"); %>

<style>
    /* [기본 스타일] */
    * { box-sizing: border-box; }
    body { font-family: 'Noto Sans KR', sans-serif; margin: 0; padding: 0; background-color: #F5F6F8; color: #333; font-size: 13px; }
    a { text-decoration: none; color: inherit; }
    ul, li { list-style: none; padding: 0; margin: 0; }
    input, select, button { font-family: inherit; font-size: 13px; outline: none; }
    
    #wrap { display: flex; min-height: 100vh; padding-top: 50px; }
    
    /* 사이드바 */
    aside { 
        width: 240px; background: #fff; border-right: 1px solid #eee; 
        display: flex; flex-direction: column; position: fixed; 
        top: 50px; bottom: 0; left: 0; z-index: 100; overflow-y: auto;
    }
    
    /* 메인 컨텐츠 */
    .main-content-wrap { flex: 1; margin-left: 240px; display: flex; flex-direction: column; min-width: 0; }
    main { flex: 1; padding: 30px; background-color: #fff; }

    /* 프로필 */
    .user-profile { margin: 20px; padding: 25px 20px; background-color: #fff; border: 1px solid #eee; border-radius: 10px; text-align: center; display: flex; flex-direction: column; align-items: center; gap: 15px; }
    .user-id-text { font-weight: 700; font-size: 16px; color: #333; }
    .btn-logout { background: #fff; border: 1px solid #e0e0e0; padding: 8px 20px; font-size: 12px; font-weight: 600; color: #666; cursor: pointer; border-radius: 50px; }

    /* 사이드 메뉴 */
    .side-menu li { padding: 15px 20px; cursor: pointer; color: #444; font-size: 14px; border-left: 4px solid transparent; }
    .side-menu li.active { background-color: #E3F2FD; color: #1E88E5; font-weight: bold; border-left: 4px solid #1E88E5; }

    /* 검색 영역 */
    .search-area { background: #fff; border-top: 2px solid #333; border-bottom: 1px solid #ddd; margin-bottom: 20px; }
    .search-table { width: 100%; border-collapse: collapse; }
    .search-table th { background-color: #F9F9F9; padding: 12px 15px; text-align: left; border-bottom: 1px solid #eee; width: 120px; }
    .search-table td { padding: 10px 15px; border-bottom: 1px solid #eee; }
    .btn-search-blue { background-color: #2196F3; color: white; border: none; padding: 8px 25px; border-radius: 3px; cursor: pointer; }

    /* 테이블 */
    .list-table-wrap { border-top: 1px solid #ddd; background: #fff; overflow-x: auto; }
    .list-table { width: 100%; border-collapse: collapse; text-align: center; min-width: 1000px; }
    .list-table th { background-color: #F5F7FA; padding: 12px 5px; border-bottom: 1px solid #ddd; }
    .list-table td { padding: 12px 5px; border-bottom: 1px solid #eee; }
    .thumb-img { width: 40px; height: 40px; object-fit: cover; border-radius: 4px; }

    /* 페이징 스타일 */
    .pagination { 
        display: flex !important; 
        flex-direction: row !important; 
        justify-content: center; 
        align-items: center; 
        margin-top: 30px; 
        gap: 5px; 
    }
    .pagination a { 
        display: inline-flex !important; 
        width: 32px; 
        height: 32px; 
        align-items: center; 
        justify-content: center; 
        border: 1px solid #ddd; 
        color: #555; 
        background: #fff; 
        text-decoration: none;
        flex-shrink: 0;
    }
    .pagination a.active { 
        background-color: #2196F3; 
        color: white; 
        border-color: #2196F3; 
    }
    .pagination a:hover:not(.active) { background-color: #f5f5f5; }
</style>

<script>
    function deleteOne(id) {
        if(confirm("정말 이 댓글을 삭제하시겠습니까?")) {
            location.href = "comment.jsp?mode=delete&delId=" + id;
        }
    }
    function toggleAll(source) {
        const checkboxes = document.getElementsByName('chkId');
        for(let i=0; i < checkboxes.length; i++) {
            checkboxes[i].checked = source.checked;
        }
    }
    function deleteSelected() {
        const checkboxes = document.querySelectorAll('input[name="chkId"]:checked');
        if(checkboxes.length === 0) {
            alert("삭제할 댓글을 선택해주세요.");
            return;
        }
        if(confirm("선택한 " + checkboxes.length + "개의 댓글을 삭제하시겠습니까?")) {
            const form = document.frmList;
            form.mode.value = "multiDelete"; 
            form.submit(); 
        }
    }
</script>
</head>
<body>

<jsp:include page="../common/admin_header.jsp" />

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
        <ul class="side-menu">
            <li onclick="location.href='inquiry.jsp'">문의 관리</li>
            <li class="active" onclick="location.href='comment.jsp'">댓글 관리</li>
        </ul>
    </aside>

    <div class="main-content-wrap">
        <main>
            <div class="page-header">
                <div class="page-title">댓글 관리</div>
            </div>

            <form action="comment.jsp" method="get">
                <div class="search-area">
                    <table class="search-table">
                        <tr>
                            <th>작성일</th>
                            <td>
                                <input type="date" name="startDate" value="<%=startDate%>"> ~ 
                                <input type="date" name="endDate" value="<%=endDate%>">
                            </td>
                        </tr>
                        <tr>
                            <th>카테고리</th>
                            <td>
                                <select name="category" class="ipt-select">
                                    <option value="" <%= "".equals(category) ? "selected" : "" %>>전체</option>
                                    <% 
                                        // DB에서 가져온 리스트로 옵션 생성
                                        if (categoryList != null) {
                                            for(String catName : categoryList) {
                                    %>
                                        <option value="<%=catName%>" <%= catName.equals(category) ? "selected" : "" %>>
                                            <%=catName%>
                                        </option>
                                    <% 
                                            }
                                        }
                                    %>
                                </select>
                            </td>
                        </tr>
                        <tr>
                            <th>상품명</th>
                            <td><input type="text" name="keyword" class="ipt-text" value="<%=keyword%>"></td>
                        </tr>
                    </table>
                </div>
                <div style="text-align: right; margin-bottom: 20px;">
                     <button type="submit" class="btn-search-blue">검색</button>
                </div>
            </form>

            <div class="list-box">
                <div class="list-header" style="display:flex; justify-content:space-between; margin-bottom:10px;">
                    <span style="font-weight:bold;">총 <%=totalCount%>건</span>
                    <button type="button" class="btn-del-all" onclick="deleteSelected()">선택 삭제</button>
                </div>

                <form name="frmList" action="comment.jsp" method="post">
                    <input type="hidden" name="mode" value="">
                    <div class="list-table-wrap">
                        <table class="list-table">
                            <thead>
                                <tr>
                                    <th><input type="checkbox" onclick="toggleAll(this)"></th>
                                    <th>No.</th>
                                    <th>관련 상품</th>
                                    <th>댓글 내용</th>
                                    <th>작성자</th>
                                    <th>작성일</th>
                                    <th>관리</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% if (list == null || list.isEmpty()) { %>
                                    <tr><td colspan="7" style="height:100px;">검색된 댓글이 없습니다.</td></tr>
                                <% } else { 
                                    for(CommentDTO dto : list) { 
                                %>
                                    <tr>
                                        <td><input type="checkbox" name="chkId" value="<%=dto.getCommentId()%>"></td>
                                        <td><%=dto.getCommentId()%></td>
                                        <td style="text-align:left;">
                                            <% if(dto.getThumbnailUrl() != null) { %>
                                                <img src="<%=ctx%>/<%=dto.getThumbnailUrl()%>" class="thumb-img">
                                            <% } %>
                                            [<%=dto.getCategory()%>] <%=dto.getTitle()%>
                                        </td>
                                        <td><%=dto.getContent()%></td>
                                        <td><%=dto.getUserName()%></td>
                                        <td><%= (dto.getCommentDate() != null) ? sdf.format(dto.getCommentDate()) : "" %></td>
                                        <td><button type="button" onclick="deleteOne(<%=dto.getCommentId()%>)">삭제</button></td>
                                    </tr>
                                <% } } %>
                            </tbody>
                        </table>
                    </div>
                </form>
                
                <% if(totalCount > 0) { %>
                <div class="pagination">
                    <% if(startPage > pageBlock) { %>
                        <a href="comment.jsp?page=<%=startPage-pageBlock%>&startDate=<%=startDate%>&endDate=<%=endDate%>&category=<%=category%>&keyword=<%=keyword%>">&lt;</a>
                    <% } %>

                    <% for(int i=startPage; i<=endPage; i++) { %>
                        <a href="comment.jsp?page=<%=i%>&startDate=<%=startDate%>&endDate=<%=endDate%>&category=<%=category%>&keyword=<%=keyword%>" 
                           class="<%= (i==pageNum) ? "active" : "" %>"><%=i%></a>
                    <% } %>

                    <% if(endPage < totalPage) { %>
                        <a href="comment.jsp?page=<%=startPage+pageBlock%>&startDate=<%=startDate%>&endDate=<%=endDate%>&category=<%=category%>&keyword=<%=keyword%>">&gt;</a>
                    <% } %>
                </div>
                <% } %>
            </div> 
        </main>
    </div>
</div>
</body>
</html>