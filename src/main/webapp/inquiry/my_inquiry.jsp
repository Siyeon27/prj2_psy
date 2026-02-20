<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="service.InquiryService" %>
<%@ page import="dto.InquiryDTO" %>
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
	    out.println("location.href='" + request.getContextPath() + "/login/login.jsp';"); // 로그인 페이지 경로 확인 필요
	    out.println("</script>");
	    return; // 중요: 아래 코드가 실행되지 않도록 여기서 멈춤
	}

    // 2. 파라미터 수신
    // 페이지
    int currentPage = 1;
    String pageParam = request.getParameter("page");
    if (pageParam != null && !pageParam.isEmpty()) {
        try { currentPage = Integer.parseInt(pageParam); } catch(Exception e) {}
    }
    
    // 개수 (기본 12개)
    int pageSize = 12;
    String sizeParam = request.getParameter("size");
    if(sizeParam != null && !sizeParam.isEmpty()) {
        try { pageSize = Integer.parseInt(sizeParam); } catch(Exception e) {}
    }

    // 검색 조건
    String searchField = request.getParameter("searchField");
    String searchText = request.getParameter("searchText");
    String searchType = request.getParameter("searchType");
    
    if(searchField == null) searchField = "title";
    if(searchText == null) searchText = "";
    if(searchType == null) searchType = "all";

    // 3. Service 호출
    InquiryService service = InquiryService.getInstance();
    
    // 총 개수 및 리스트 조회
    int totalCount = service.getInquiryCount(userId, searchField, searchText, searchType);
    List<InquiryDTO> list = service.getMyInquiryList(userId, currentPage, pageSize, searchField, searchText, searchType);

    // 총 페이지 수 계산
    int totalPages = (int) Math.ceil((double)totalCount / pageSize);
    if (currentPage > totalPages && totalPages > 0) currentPage = totalPages;
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>문의 내역 - Crepic</title>
    <link rel="shortcut icon" href="<%= ctx %>/common/images/favicon.ico">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

    <style type="text/css">
        /* 레이아웃 및 공통 스타일 */
        body { margin: 0; padding: 0; background-color: #f5f6f7; }
        #wrap { display: flex; flex-direction: column; min-height: 100vh; }
        .main-wrapper { display: flex; width: 100%; min-height: calc(100vh - 200px); border-top: 1px solid #eee; }
        .content-body { flex-grow: 1; background: #fff; padding: 0; display: flex; flex-direction: column; align-items: center; }
        
        .board-container { width: 100%; max-width: 1000px; padding: 50px 20px; }
        .page-header { text-align: center; margin-bottom: 40px; }
        .page-title { font-size: 24px; font-weight: bold; color: #333; margin-bottom: 10px; }
        
        /* 필터 영역 */
        .filter-wrapper { display: flex; justify-content: flex-end; gap: 10px; margin-bottom: 15px; }
        .custom-select { padding: 6px 12px; border: 1px solid #ddd; border-radius: 4px; font-size: 13px; color: #555; outline: none; cursor: pointer; background-color: #fff; }

        /* 테이블 스타일 */
        .custom-table { width: 100%; border-collapse: collapse; border-top: 2px solid #333; }
        .custom-table th, .custom-table td { padding: 15px 10px; text-align: center; border-bottom: 1px solid #eee; font-size: 14px; color: #555; }
        .custom-table th { background-color: #fff; font-weight: 600; color: #333; }
        
        .col-title { text-align: left !important; padding-left: 20px !important; }
        .title-link { text-decoration: none; color: #333; cursor: pointer; }
        .title-link:hover { text-decoration: underline; }
        
        /* 상태 뱃지 */
        .status-badge { display: inline-block; padding: 4px 8px; border-radius: 4px; font-size: 12px; font-weight: 500; }
        .badge-pending { background-color: #f1f3f5; color: #888; }
        .badge-complete { background-color: #e3f2fd; color: #1976d2; }

        /* 하단 검색 영역 */
        .board-footer { display: flex; justify-content: center; margin-top: 30px; }
        .search-area { display: flex; gap: 5px; }
        .form-control-sm { border-radius: 0; }
        .btn-dark-sm { background: #333; color: #fff; border: none; padding: 5px 15px; font-size: 13px; border-radius: 0; }
        
        /* 페이지네이션 */
        .pagination-wrapper { display: flex; justify-content: center; margin-top: 30px; }
        .custom-pagination { display: flex; list-style: none; padding: 0; margin: 0; border-radius: 4px; box-shadow: 0 2px 5px rgba(0,0,0,0.05); }
        .page-link { display: flex; align-items: center; justify-content: center; min-width: 32px; height: 32px; border: 1px solid #dee2e6; background-color: #fff; color: #555; text-decoration: none; font-size: 13px; margin-left: -1px; }
        .page-item:first-child .page-link { border-top-left-radius: 4px; border-bottom-left-radius: 4px; }
        .page-item:last-child .page-link { border-top-right-radius: 4px; border-bottom-right-radius: 4px; }
        .page-item.active .page-link { background-color: #333; border-color: #333; color: #fff; font-weight: bold; }
        .page-item.disabled .page-link { color: #ccc; pointer-events: none; }
    </style>
    
    <script>
        $(document).ready(function() {
            // 필터 변경 시 자동 검색
            $('#sizeSelect, #typeSelect').on('change', function() {
                search();
            });
            
            // 검색 버튼 클릭
            $('#btnSearch').on('click', function() {
                search();
            });
            
            // 엔터키 입력
            $('#searchText').on('keyup', function(e) {
                if(e.key === 'Enter') search();
            });
            
            // 통합 검색 함수
            function search() {
                const size = $('#sizeSelect').val();
                const type = $('#typeSelect').val();
                const field = $('#searchField').val();
                const text = $('#searchText').val();
                
                location.href = "my_inquiry.jsp?page=1"
                              + "&size=" + size
                              + "&searchType=" + type
                              + "&searchField=" + field
                              + "&searchText=" + text;
            }
        });
    </script>
</head>
<body>

<div id="wrap">
    <jsp:include page="../common/header.jsp"/>
    
    <div class="main-wrapper">
        <jsp:include page="../common/sidebar.jsp">
            <jsp:param name="activeMenu" value="inquiry"/>
        </jsp:include>

        <main class="content-body">
            <div class="board-container">
                <div class="page-header">
                    <h2 class="page-title">Q & A</h2>
                    <p style="color:#888; font-size: 13px;">상품 및 이용 관련 문의 내역입니다.</p>
                </div>

                <div class="filter-wrapper">
                    <select id="typeSelect" class="custom-select" style="margin-right: 5px;">
                        <option value="all" <%= "all".equals(searchType) ? "selected" : "" %>>전체 분류</option>
                        <option value="LIC" <%= "LIC".equals(searchType) ? "selected" : "" %>>상품/라이선스</option>
                        <option value="ORD" <%= "ORD".equals(searchType) ? "selected" : "" %>>결제/주문</option>
                    </select>

                    <select id="sizeSelect" class="custom-select">
                        <option value="12" <%= pageSize == 12 ? "selected" : "" %>>12개씩 보기</option>
                        <option value="24" <%= pageSize == 24 ? "selected" : "" %>>24개씩 보기</option>
                    </select>
                </div>

                <table class="custom-table">
                    <colgroup>
                        <col width="8%"> <col width="15%"> <col width="*"> <col width="12%"> <col width="15%"> <col width="12%">
                    </colgroup>
                    <thead>
                        <tr>
                            <th>문의번호</th>
                            <th>분류</th>
                            <th class="col-title">제목</th>
                            <th>작성자</th>
                            <th>작성일</th>
                            <th>상태</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (list.isEmpty()) { %>
                            <tr>
                                <td colspan="6" style="padding: 50px 0;">문의 내역이 없습니다.</td>
                            </tr>
                        <% } else {
                            for (InquiryDTO dto : list) {
                                // DAO 서브쿼리를 통해 설정된 status 값 ("답변완료" or "답변대기")
                                boolean isComplete = "답변완료".equals(dto.getStatus());
                                String typeLabel = dto.getType();
                                // 화면 표시용 라벨 변환 (DB 코드 -> 사용자 친화적 텍스트)
                                if("LIC".equals(typeLabel)) typeLabel = "상품/라이선스";
                                else if("ORD".equals(typeLabel)) typeLabel = "결제/주문";
                        %>
                            <tr>
                                <td><%= dto.getInquiryId() %></td>
                                <td><%= typeLabel %></td>
                                <td class="col-title">
                                    <a href="inquiry_detail.jsp?seq=<%= dto.getInquiryId() %>" class="title-link">
                                        <%= dto.getTitle() %>
                                    </a>
                                </td>
                                <td><%= userId %></td>
                                <td><%= dto.getWriteDate() %></td>
                                <td>
                                    <% if (isComplete) { %>
                                        <span class="status-badge badge-complete">답변완료</span>
                                    <% } else { %>
                                        <span class="status-badge badge-pending">답변대기</span>
                                    <% } %>
                                </td>
                            </tr>
                        <%  } 
                           } %>
                    </tbody>
                </table>

                <div class="board-footer">
                    <div class="search-area">
                        <select id="searchField" class="form-select form-select-sm" style="width: 100px;">
                            <option value="title" <%= "title".equals(searchField) ? "selected" : "" %>>제목</option>
                            <option value="content" <%= "content".equals(searchField) ? "selected" : "" %>>내용</option>
                        </select>
                        <input type="text" id="searchText" class="form-control form-control-sm" style="width: 200px;" value="<%= searchText %>">
                        <button id="btnSearch" class="btn btn-dark-sm">찾기</button>
                    </div>
                </div>
                
                <% if (totalPages > 0) { %>
                <div class="pagination-wrapper">
                    <ul class="custom-pagination">
                        <li class="page-item <%= (currentPage == 1) ? "disabled" : "" %>">
                            <a class="page-link" href="?page=<%= currentPage - 1 %>&size=<%= pageSize %>&searchType=<%=searchType%>&searchField=<%=searchField%>&searchText=<%=searchText%>">&lt;</a>
                        </li>
                        <% 
                            int pageStart = Math.max(1, currentPage - 2);
                            int pageEnd = Math.min(totalPages, currentPage + 2);
                            for (int i = pageStart; i <= pageEnd; i++) { 
                        %>
                            <li class="page-item <%= (i == currentPage) ? "active" : "" %>">
                                <a class="page-link" href="?page=<%= i %>&size=<%= pageSize %>&searchType=<%=searchType%>&searchField=<%=searchField%>&searchText=<%=searchText%>"><%= i %></a>
                            </li>
                        <% } %>
                        <li class="page-item <%= (currentPage == totalPages) ? "disabled" : "" %>">
                            <a class="page-link" href="?page=<%= currentPage + 1 %>&size=<%= pageSize %>&searchType=<%=searchType%>&searchField=<%=searchField%>&searchText=<%=searchText%>">&gt;</a>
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