<%@page import="dto.AnswerDTO"%>
<%@page import="service.AnswerService"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List"%>
<%@ page import="dto.InquiryDTO"%>
<%@ page import="service.InquiryService"%>
<%@ page import="java.net.URLEncoder"%>
<%@ page import="java.text.DecimalFormat"%>
<%
    /* ==================================================================
    [보안 및 로직 처리]
    ================================================================== */
    // 관리자 세션 체크
    if (session.getAttribute("adminId") == null) {
    %>
     <script>
         alert("관리자 로그인이 필요한 페이지입니다.");
         location.href = "../login/admin_login.jsp"; 
     </script>
    <%
     return;
    }

    request.setCharacterEncoding("UTF-8");
    String ctx = request.getContextPath();
    DecimalFormat df = new DecimalFormat("#,###");

    // 1. 파라미터 수신
    String startDate = request.getParameter("startDate");
    String endDate = request.getParameter("endDate");
    String category = request.getParameter("category");
    String replyStatus = request.getParameter("replyStatus"); 
    String pageStr = request.getParameter("page");
    String mode = request.getParameter("mode");
    String delId = request.getParameter("delId");

    if(startDate == null) startDate = "";
    if(endDate == null) endDate = "";
    if(category == null) category = "";
    if(replyStatus == null) replyStatus = "전체";

    int pageNum = 1;
    if (pageStr != null && !pageStr.isEmpty()) {
        try { pageNum = Integer.parseInt(pageStr); } catch(Exception e) {}
    }

    InquiryService service = InquiryService.getInstance();
    AnswerService answerService = AnswerService.getInstance();

    // 쿼리스트링 생성
    String qs = "startDate=" + startDate + "&endDate=" + endDate + 
                "&category=" + category + "&replyStatus=" + replyStatus + "&page=" + pageNum;

    // 2. [삭제 로직]
    if ("delete".equals(mode) && delId != null) {
        int id = Integer.parseInt(delId);
        boolean isDeleted = service.removeInquiry(id);
        
        if(isDeleted) {
%>
            <script>
                alert("삭제되었습니다.");
                location.href = "inquiry.jsp?<%=qs%>";
            </script>
<%
        } else {
%>
            <script>
                alert("삭제 실패했습니다.");
                history.back();
            </script>
<%
        }
        return;
    }

    // 3. [답변 등록 및 수정 로직]
    if ("reply".equals(mode) || "modify".equals(mode)) {
        String replyId = request.getParameter("replyId");
        String replyContent = request.getParameter("replyContent");
        String adminId = (String)session.getAttribute("adminId"); 
        if(adminId == null) adminId = "admin";
        
        if(replyId != null && !replyId.isEmpty() && replyContent != null) {
            boolean isSuccess = false;
            String msg = "";

            if("reply".equals(mode)){
                isSuccess = answerService.registerAnswer(Integer.parseInt(replyId), adminId, replyContent);
                msg = "답변이 등록되었습니다.";
            } else {
                isSuccess = answerService.modifyAnswer(Integer.parseInt(replyId), replyContent);
                msg = "답변이 수정되었습니다.";
            }

            if(isSuccess) {
%>
                <script>
                    alert("<%=msg%>");
                    location.href = "inquiry.jsp?<%=qs%>";
                </script>
<%
            } else {
%>
                <script>
                    alert("처리 실패했습니다.");
                    history.back();
                </script>
<%
            }
        }
        return;
    }

    // 4. 목록 조회
    List<InquiryDTO> list = service.getAdminInquiryList(startDate, endDate, category, replyStatus, pageNum);

    // 5. 페이징 처리
    int totalCount = service.getAdminInquiryCount(startDate, endDate, category, replyStatus);
    int pageSize = 10;
    int maxPage = (int) Math.ceil((double)totalCount / pageSize);
    int pageBlock = 5; 
    int startPage = ((pageNum - 1) / pageBlock) * pageBlock + 1;
    int endPage = startPage + pageBlock - 1;
    if (endPage > maxPage) endPage = maxPage;
    
    String searchParams = "&startDate=" + startDate + "&endDate=" + endDate + 
                          "&category=" + category + "&replyStatus=" + replyStatus;
%>

<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>문의 관리</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+KR:wght@400;500;700&display=swap" rel="stylesheet">

<%-- [헤더 설정] 활성화할 메뉴명을 지정합니다. --%>
<% request.setAttribute("activeMenu", "inquiry"); %>

<style>
    /* [레이아웃 수정] 헤더가 fixed이므로 body 상단 여백 필요 */
    * { box-sizing: border-box; }
    body { font-family: 'Noto Sans KR', sans-serif; margin: 0; padding: 0; background-color: #F5F6F8; color: #333; font-size: 13px; }
    a { text-decoration: none; color: inherit; }
    ul, li { list-style: none; padding: 0; margin: 0; }
    input, select, button, textarea { font-family: inherit; font-size: 13px; outline: none; }
    
    /* 전체 래퍼 */
    #wrap { display: flex; min-height: 100vh; padding-top: 50px; /* 헤더 높이만큼 여백 */ }

    /* 사이드바 스타일 (헤더 아래 고정) */
    aside { 
        width: 240px; 
        background: #fff; 
        border-right: 1px solid #eee; 
        display: flex; 
        flex-direction: column; 
        position: fixed; 
        top: 50px; /* 헤더 높이 */
        bottom: 0;
        left: 0;
        z-index: 100;
        overflow-y: auto;
    }
    
    /* 메인 컨텐츠 (사이드바 옆으로 밀기) */
    .main-content-wrap { 
        flex: 1; 
        margin-left: 240px; /* 사이드바 너비 */
        display: flex; 
        flex-direction: column; 
        min-width: 0;
    }

    main { padding: 30px; background-color: #fff; flex: 1; }

    /* 유저 프로필 및 로그아웃 버튼 (사이드바 내부) */
    .user-profile { 
        margin: 20px; 
        padding: 25px 20px; 
        background-color: #fff; 
        border: 1px solid #eee; 
        border-radius: 10px; 
        box-shadow: 0 2px 10px rgba(0,0,0,0.03); 
        color: #555; 
        text-align: center; 
        display: flex;
        flex-direction: column;
        align-items: center;
        gap: 15px;
    }
    .user-id-text { font-weight: 700; font-size: 16px; color: #333; display: block; }
    
    .btn-logout { 
        background: #fff; border: 1px solid #e0e0e0; padding: 8px 20px; 
        font-size: 12px; font-weight: 600; color: #666; cursor: pointer; 
        border-radius: 50px; transition: all 0.3s cubic-bezier(0.25, 0.8, 0.25, 1);
        display: inline-flex; align-items: center; gap: 8px; 
        box-shadow: 0 2px 4px rgba(0,0,0,0.05);
    }
    .btn-logout:hover {
        background: linear-gradient(135deg, #ff6b6b 0%, #ff4757 100%); 
        color: #fff; border-color: transparent; transform: translateY(-2px); 
        box-shadow: 0 4px 12px rgba(255, 71, 87, 0.3);
    }
    .btn-logout i { font-size: 11px; transition: transform 0.3s; }
    .btn-logout:hover i { transform: rotate(90deg); }

    /* 사이드 메뉴 */
    .side-menu li { padding: 15px 20px; cursor: pointer; color: #444; font-size: 14px; border-left: 4px solid transparent; }
    .side-menu li:hover { background-color: #f0f8ff; }
    .side-menu li.active { background-color: #E3F2FD; color: #1E88E5; font-weight: bold; border-left: 4px solid #1E88E5; }

    /* 페이지 타이틀 및 검색 영역 */
    .page-header { display: flex; align-items: center; margin-bottom: 20px; border-bottom: 1px solid #eee; padding-bottom: 10px; flex-wrap: wrap; gap: 10px; }
    .page-title { font-size: 18px; font-weight: bold; margin-right: 10px; }
    .breadcrumb { font-size: 12px; color: #888; margin-left: auto; }

    .search-area { background: #fff; border-top: 2px solid #333; border-bottom: 1px solid #ddd; margin-bottom: 20px; overflow-x: auto; }
    .search-table { width: 100%; border-collapse: collapse; min-width: 600px; }
    .search-table th { background-color: #F9F9F9; padding: 12px 15px; text-align: left; border-bottom: 1px solid #eee; width: 120px; font-weight: 500; }
    .search-table td { padding: 10px 15px; border-bottom: 1px solid #eee; }
    .ipt-date, .ipt-select { padding: 5px; border: 1px solid #ddd; }
    .btn-search-blue { background-color: #2196F3; color: white; border: none; padding: 8px 25px; border-radius: 3px; cursor: pointer; }
    
    /* 리스트 테이블 */
    .list-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px; margin-top: 30px; }
    .btn-del { background: #fff; border: 1px solid #ccc; padding: 5px 10px; cursor: pointer; font-size: 12px; color: #333; }
    
    .list-table-wrap { border-top: 1px solid #ddd; background: #fff; overflow-x: auto; }
    .list-table { width: 100%; border-collapse: collapse; text-align: center; min-width: 1000px; }
    .list-table th { background-color: #F5F7FA; padding: 12px 5px; border-bottom: 1px solid #ddd; color: #555; font-weight: 600; white-space: nowrap; }
    .list-table td { padding: 12px 5px; border-bottom: 1px solid #eee; vertical-align: middle; color: #666; }
    
    .col-title { text-align: left; padding-left: 10px !important; display: flex; align-items: center; gap: 10px; min-width: 300px; }
    .title-link { cursor: pointer; font-weight: bold; color: #333; text-decoration: none; }
    .title-link:hover { color: #2196F3; text-decoration: underline; }

    .thumb-img { width: 50px; height: 50px; background-color: #eee; border-radius: 4px; object-fit: cover; flex-shrink: 0; }
    .post-info div:first-child { font-weight: bold; color: #333; margin-bottom: 3px; }
    .post-info div:last-child { color: #888; font-size: 12px; }

    /* [수정됨] 페이징 스타일 - 이름 충돌 방지를 위해 paging-wrap 사용 */
    .paging-wrap { display: inline-flex; gap: 5px; }
    .paging-wrap a { 
        width: 30px; 
        height: 30px; 
        display: flex; 
        align-items: center; 
        justify-content: center; 
        border: 1px solid #ddd; 
        color: #555; 
        background-color: #fff;
        text-decoration: none;
    }
    .paging-wrap a.active { 
        background-color: #2196F3; 
        color: white; 
        border-color: #2196F3; 
    }

    /* 모달 관련 */
    .modal-overlay { display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0, 0, 0, 0.5); z-index: 1000; justify-content: center; align-items: center; }
    .modal-window { background: #fff; width: 800px; max-height: 90vh; overflow-y: auto; border-radius: 5px; box-shadow: 0 4px 15px rgba(0,0,0,0.2); position: relative; }
    .modal-header { padding: 15px 20px; border-bottom: 1px solid #ddd; display: flex; justify-content: space-between; align-items: center; background: #f8f9fa; }
    .modal-title { font-size: 16px; font-weight: bold; }
    .close-btn { cursor: pointer; font-size: 20px; color: #999; }
    .modal-body { padding: 20px; }
    .detail-table { width: 100%; border-collapse: collapse; margin-bottom: 20px; border-top: 2px solid #ddd; }
    .detail-table th { width: 120px; background: #f9f9f9; padding: 10px; text-align: left; border-bottom: 1px solid #eee; font-weight: normal; color: #555; }
    .detail-table td { padding: 10px; border-bottom: 1px solid #eee; color: #333; }
    .question-content { background: #fdfdfd; border: 1px solid #eee; padding: 15px; min-height: 100px; margin-bottom: 20px; color: #444; line-height: 1.6; white-space: pre-wrap; }
    .reply-section { border: 1px solid #a8c6e8; padding: 15px; background: #f0f7ff33; }
    .section-tab { display: inline-block; padding: 8px 20px; background: #eef6fd; border: 1px solid #a8c6e8; border-bottom: none; color: #3b82f6; font-weight: bold; margin-bottom: -1px; position: relative; z-index: 1; margin-left: 1px; }
    .reply-form-wrap { border: 1px solid #a8c6e8; padding: 20px; background: #fff; }
    .reply-row { display: flex; align-items: center; margin-bottom: 10px; }
    .reply-label { width: 80px; font-weight: bold; color: #555; }
    .reply-input { flex: 1; padding: 6px; border: 1px solid #ddd; border-radius: 3px; }
    .reply-textarea { width: 100%; height: 150px; padding: 10px; border: 1px solid #ddd; resize: none; margin-top: 10px; margin-bottom: 10px; }
    .reply-actions { text-align: center; margin-top: 20px; }
    .btn-reply-submit { background: #3b82f6; color: white; border: none; padding: 10px 40px; cursor: pointer; border-radius: 3px; font-size: 14px; }
    .btn-reply-submit.modify-btn { background-color: #2CB3A7; } 
    
    .prod-card-mini { display: flex; align-items: center; gap: 15px; border: 1px solid #eee; padding: 10px; border-radius: 5px; background: #fafafa; margin-top: 5px; }
    .prod-thumb-mini { width: 60px; height: 60px; border-radius: 4px; object-fit: cover; border: 1px solid #ddd; background: #fff; }
    .prod-info-mini { flex: 1; }
    .prod-title-mini { font-weight: bold; font-size: 13px; color: #333; margin-bottom: 2px; }
    .prod-price-mini { color: #3b82f6; font-size: 13px; font-weight: bold; }
    .btn-prod-go { font-size: 11px; padding: 3px 8px; border: 1px solid #ccc; background: #fff; color: #555; text-decoration: none; border-radius: 3px; }
    .btn-prod-go:hover { background: #eee; }
</style>
<script>
    function deleteOne(id) {
        if(confirm("정말 이 문의글을 삭제하시겠습니까?")) {
            location.href = "inquiry.jsp?mode=delete&delId=" + id + "&startDate=<%=startDate%>&endDate=<%=endDate%>&category=<%=category%>&replyStatus=<%=replyStatus%>&page=<%=pageNum%>";
        }
    }

    function openModal(element) {
        // 데이터 속성 가져오기
        const id = element.getAttribute('data-id');
        const title = element.getAttribute('data-title');
        const writer = element.getAttribute('data-writer');
        const date = element.getAttribute('data-date');
        const content = element.getAttribute('data-content');
        const category = element.getAttribute('data-category');
        const filename = element.getAttribute('data-filename');
        const prodTitle = element.getAttribute('data-prod-title');
        const prodImg = element.getAttribute('data-prod-img');
        const prodPrice = element.getAttribute('data-prod-price');
        const prodId = element.getAttribute('data-prod-id');
        const ansStatus = element.getAttribute('data-ans-status');
        const ansContent = element.getAttribute('data-ans-content');

        // 모달 텍스트 세팅
        document.getElementById('m_category').innerText = category ? category : '-';
        document.getElementById('m_title').innerText = title;
        document.getElementById('m_writer').innerText = writer;
        document.getElementById('m_date').innerText = date;
        document.getElementById('m_content').textContent = content; 
        
        // 첨부파일
        const fileArea = document.getElementById('m_file_area');
        const fileLink = document.getElementById('m_file_link');
        if (filename && filename !== "null" && filename.trim() !== "") {
            fileArea.style.display = "table-row";
            fileLink.innerText = filename;
            const encodedFilename = encodeURIComponent(filename).replace(/'/g, "%27");
            fileLink.href = "<%=ctx%>/inquiry_uploads/" + encodedFilename;
        } else {
            fileArea.style.display = "none";
        }
        
        // 상품 정보
        const prodArea = document.getElementById('m_prod_area');
        if (prodTitle && prodTitle !== "null" && prodTitle.trim() !== "") {
            prodArea.style.display = "table-row";
            document.getElementById('m_prod_img').src = "<%=ctx%>" + prodImg;
            document.getElementById('m_prod_title').innerText = prodTitle;
            document.getElementById('m_prod_price').innerText = prodPrice;
            document.getElementById('m_prod_link').href = "<%=ctx%>/product/detail.jsp?id=" + prodId;
        } else {
            prodArea.style.display = "none";
        }
        
        // 답변 폼 세팅
        document.getElementById('reply_inquiry_id').value = id;
        const modeInput = document.getElementById('reply_mode');
        const submitBtn = document.getElementById('reply_submit_btn');
        const textarea = document.getElementById('reply_textarea');

        if(ansStatus === "답변완료") {
            modeInput.value = "modify";
            submitBtn.innerText = "답변 수정";
            submitBtn.classList.add("modify-btn");
            textarea.value = ansContent ? ansContent : ""; 
        } else {
            modeInput.value = "reply";
            submitBtn.innerText = "답변 등록";
            submitBtn.classList.remove("modify-btn");
            textarea.value = "";
        }
        document.getElementById('inquiryModal').style.display = 'flex';
    }

    function closeModal() { 
        document.getElementById('inquiryModal').style.display = 'none'; 
        document.getElementById('reply_form').reset();
    }
    
    window.onclick = function(event) {
        var modal = document.getElementById('inquiryModal');
        if (event.target == modal) { 
            closeModal(); 
        }
    }
</script>
</head>
<body>

<%-- [헤더 포함] 상단 메뉴바 --%>
<jsp:include page="../common/admin_header.jsp" />

<div id="wrap">
    <aside>
        <div class="user-profile">
            <span class="user-id-text">
                <%= session.getAttribute("adminId") != null ? session.getAttribute("adminId") : "admin" %>님
            </span>
            <button type="button" class="btn-logout" onclick="location.href='../login/logout.jsp'">
                <i class="fas fa-power-off"></i> LOGOUT
            </button>
        </div>
        <ul class="side-menu">
            <li class="active" onclick="location.href='inquiry.jsp'">문의 관리</li>
            <li onclick="location.href='comment.jsp'">댓글 관리</li>
        </ul>
    </aside>

    <div class="main-content-wrap">
        <main>
            <div class="page-header">
                <div class="page-title">문의 관리</div>
                <div class="breadcrumb">홈 > 문의 관리 > 문의 목록</div>
            </div>
            
            <form action="inquiry.jsp" method="get">
            <div class="search-area">
                <table class="search-table">
                    <tr>
                        <th>등록일</th>
                        <td>
                            <div class="search-input-group">
                                <input type="date" name="startDate" class="ipt-date" value="<%=startDate%>"> ~ 
                                <input type="date" name="endDate" class="ipt-date" value="<%=endDate%>">
                            </div>
                        </td>
                    </tr>
                    <tr>
                        <th>카테고리</th>
                        <td>
                            <select name="category" class="ipt-select">
                                <option value="" <%= "".equals(category) ? "selected" : "" %>>전체 카테고리</option>
                                <option value="LIC" <%= "LIC".equals(category) ? "selected" : "" %>>상품/라이선스</option>
                                <option value="ORD" <%= "ORD".equals(category) ? "selected" : "" %>>결제/주문</option>
                            </select>
                        </td>
                    </tr>
                    <tr>
                        <th>답변 여부</th>
                        <td>
                            <label><input type="radio" name="replyStatus" value="전체" <%= "전체".equals(replyStatus) ? "checked" : "" %>> 전체</label>
                            <label style="margin-left:15px;"><input type="radio" name="replyStatus" value="답변완료" <%= "답변완료".equals(replyStatus) ? "checked" : "" %>> 답변완료</label>
                            <label style="margin-left:15px;"><input type="radio" name="replyStatus" value="미답변" <%= "미답변".equals(replyStatus) ? "checked" : "" %>> 미답변</label>
                        </td>
                    </tr>
                </table>
            </div>
            <div style="text-align: right; margin-bottom: 30px;">
                 <button type="submit" class="btn-search-blue">검색하기</button>
            </div>
            </form>

            <div class="list-box">
                <div class="list-header">
                    <span style="font-weight:bold;">문의 목록</span>
                </div>
                <div class="list-table-wrap">
                    <table class="list-table">
                        <colgroup>
                            <col width="50"> <col width="60"> <col width="120"> <col width="*"> <col width="100"> <col width="120"> <col width="150"> <col width="80">
                        </colgroup>
                        <thead>
                            <tr>
                                <th><input type="checkbox"></th>
                                <th>No.</th>
                                <th>유형</th>
                                <th>제목</th>
                                <th>답변여부</th>
                                <th>작성자</th>
                                <th>작성일</th>
                                <th>관리</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                if (list == null || list.isEmpty()) {
                            %>
                                <tr>
                                    <td colspan="8" style="height: 100px; color: #999;">검색된 문의글이 없습니다.</td>
                                </tr>
                            <%
                                } else {
                                    for(InquiryDTO dto : list) {
                                        String type = dto.getTypeLabel();
                                        String status = dto.getStatus();
                                        String statusColor = "답변완료".equals(status) ? "#2CB3A7" : "#FF5252";
                                        
                                        String fileName = dto.getFileName();
                                        if(fileName == null) fileName = "";
                                        
                                        String prodTitle = dto.getImageTitle();
                                        String prodThumb = dto.getImageThumbnail();
                                        String prodPrice = "";
                                        String prodId = String.valueOf(dto.getImageId());
                                        if(prodTitle != null) prodPrice = df.format(dto.getImagePrice()) + "원";

                                        String existingAnswer = "";
                                        if("답변완료".equals(status)) {
                                            AnswerDTO ans = answerService.getAnswer(dto.getInquiryId());
                                            if(ans != null) existingAnswer = ans.getContent();
                                        }
                            %>
                                <tr>
                                    <td><input type="checkbox" name="chkId" value="<%=dto.getInquiryId()%>"></td>
                                    <td><%=dto.getInquiryId()%></td>
                                    <td><%=type%></td>
                                    <td class="col-title">
                                        <div class="post-info">
                                            <div>
                                                <a href="javascript:void(0)" class="title-link" 
                                                   onclick="openModal(this)"
                                                   data-id="<%=dto.getInquiryId()%>"
                                                   data-title="<%=dto.getTitle()%>"
                                                   data-writer="<%=dto.getUserName()%>"
                                                   data-date="<%=dto.getWriteDate()%>"
                                                   data-content="<%=dto.getContent()%>"
                                                   data-category="<%=type%>"
                                                   data-filename="<%=fileName%>"
                                                   data-prod-title="<%= prodTitle != null ? prodTitle : "null" %>"
                                                   data-prod-img="<%= prodThumb != null ? prodThumb : "" %>"
                                                   data-prod-price="<%= prodPrice %>"
                                                   data-prod-id="<%= prodId %>"
                                                   data-ans-status="<%=status%>"
                                                   data-ans-content="<%=existingAnswer%>">
                                                    <%=dto.getTitle()%>
                                                </a>
                                            </div>
                                            <% if(prodTitle != null) { %>
                                                <div style="font-size:11px; color:#3b82f6;">
                                                    <i class="fa-solid fa-box-open"></i> <%= prodTitle %>
                                                </div>
                                            <% } %>
                                        </div>
                                    </td>
                                    <td>
                                        <span style="font-weight:bold; color:<%=statusColor%>"><%=status%></span>
                                    </td>
                                    <td><%=dto.getUserName()%><br><span style="font-size:11px; color:#888;">(<%=dto.getUserId()%>)</span></td>
                                    <td><%=dto.getWriteDate()%></td>
                                    <td><button class="btn-del" onclick="deleteOne(<%=dto.getInquiryId()%>)">삭제</button></td>
                                </tr>
                            <%
                                    } 
                                } 
                            %>
                        </tbody>
                    </table>
                </div>
                
                <%-- [수정됨] 페이징 영역 클래스를 paging-wrap으로 변경 --%>
                <div style="text-align: center; margin-top: 30px;">
                    <div class="paging-wrap">
                        <%-- [이전] 버튼 --%>
                        <% if (startPage > 1) { %>
                            <a href="inquiry.jsp?page=<%= startPage - 1 %><%= searchParams %>">&lt;</a>
                        <% } %>

                        <%-- 페이지 번호 출력 --%>
                        <% for (int i = startPage; i <= endPage; i++) { %>
                            <a href="inquiry.jsp?page=<%= i %><%= searchParams %>" 
                               class="<%= (i == pageNum) ? "active" : "" %>">
                               <%= i %>
                            </a>
                        <% } %>

                        <%-- [다음] 버튼 --%>
                        <% if (endPage < maxPage) { %>
                            <a href="inquiry.jsp?page=<%= endPage + 1 %><%= searchParams %>">&gt;</a>
                        <% } %>
                    </div>
                </div>
            </div>
        </main>
    </div>
</div>

<div id="inquiryModal" class="modal-overlay">
    <div class="modal-window">
        <div class="modal-header">
            <span class="modal-title">문의 상세 내역</span>
            <span class="close-btn" onclick="closeModal()">&times;</span>
        </div>
        <div class="modal-body">
            <table class="detail-table">
                <tr><th>카테고리</th><td id="m_category"></td></tr>
                
                <tr id="m_prod_area" style="display:none;">
                    <th>문의 상품</th>
                    <td>
                        <div class="prod-card-mini">
                            <img id="m_prod_img" src="" class="prod-thumb-mini">
                            <div class="prod-info-mini">
                                <div id="m_prod_title" class="prod-title-mini"></div>
                                <div id="m_prod_price" class="prod-price-mini"></div>
                            </div>
                            <a id="m_prod_link" href="#" target="_blank" class="btn-prod-go">상품보기 <i class="fa-solid fa-arrow-up-right-from-square"></i></a>
                        </div>
                    </td>
                </tr>

                <tr><th>제목</th><td><strong id="m_title"></strong></td></tr>
                <tr><th>작성자</th><td id="m_writer"></td></tr>
                <tr><th>작성일</th><td id="m_date"></td></tr>
                
                <tr id="m_file_area" style="display:none;">
                    <th>첨부파일</th>
                    <td><a id="m_file_link" href="#" style="color:#3b82f6; text-decoration:underline;" download></a></td>
                </tr>
            </table>

            <div class="question-content" id="m_content"></div>

            <form action="inquiry.jsp" method="post" id="reply_form">
                <input type="hidden" name="mode" id="reply_mode" value="reply">
                <input type="hidden" name="replyId" id="reply_inquiry_id">
                
                <input type="hidden" name="startDate" value="<%=startDate%>">
                <input type="hidden" name="endDate" value="<%=endDate%>">
                <input type="hidden" name="category" value="<%=category%>">
                <input type="hidden" name="replyStatus" value="<%=replyStatus%>">
                <input type="hidden" name="page" value="<%=pageNum%>">
                
                <div style="margin-top:20px;">
                    <div class="section-tab">게시글 답변</div>
                    <div class="reply-form-wrap">
                        <div class="reply-row">
                            <span class="reply-label">이름</span>
                            <input type="text" class="reply-input" value="관리자(admin)" readonly>
                        </div>
                        <div class="reply-row">
                            <span class="reply-label">제목</span>
                            <input type="text" class="reply-input" name="replyTitle" value="문의 답변 드립니다">
                        </div>
                        
                        <textarea class="reply-textarea" name="replyContent" id="reply_textarea" placeholder="답변 내용을 입력하세요."></textarea>
                        
                        <div class="reply-actions">
                            <button type="submit" id="reply_submit_btn" class="btn-reply-submit">답변 등록</button>
                        </div>
                    </div>
                </div>
            </form>
        </div> 
    </div>
</div>
</body>
</html>