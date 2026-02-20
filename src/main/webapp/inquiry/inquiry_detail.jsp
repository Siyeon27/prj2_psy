<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.InquiryService" %>
<%@ page import="dto.InquiryDTO" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.net.URLEncoder" %>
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

    String seqParam = request.getParameter("seq");
    if (seqParam == null || seqParam.isEmpty()) {
        response.sendRedirect("my_inquiry.jsp");
        return;
    }

    int inquiryId = Integer.parseInt(seqParam);
    
    // Service 호출
    InquiryService service = InquiryService.getInstance();
    InquiryDTO dto = service.getInquiryDetail(inquiryId);
    
    if (dto == null) {
        out.println("<script>alert('존재하지 않는 문의입니다.'); history.back();</script>");
        return;
    }
    
    DecimalFormat df = new DecimalFormat("#,###");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>문의 상세 - Crepic</title>
    <link rel="shortcut icon" href="<%= ctx %>/common/images/favicon.ico">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style type="text/css">
        body { margin: 0; padding: 0; background-color: #f5f6f7; }
        #wrap { display: flex; flex-direction: column; min-height: 100vh; }
        .main-wrapper { display: flex; width: 100%; min-height: calc(100vh - 200px); border-top: 1px solid #eee; }
        .content-body { flex-grow: 1; padding: 40px; display: flex; flex-direction: column; align-items: center; }
        
        .detail-container { width: 100%; max-width: 900px; }
        
        .page-header-row { display: flex; align-items: center; margin-bottom: 20px; }
        .btn-back { font-size: 20px; color: #333; margin-right: 15px; cursor: pointer; }
        .page-title { font-size: 22px; font-weight: bold; margin: 0; }

        /* 공통 박스 스타일 */
        .info-box { background: #fff; border-radius: 12px; padding: 30px; margin-bottom: 20px; box-shadow: 0 2px 8px rgba(0,0,0,0.03); border: 1px solid #eee; }
        
        /* 1. 질문 섹션 */
        .q-title { font-size: 18px; font-weight: bold; margin-bottom: 10px; color: #333; }
        .q-meta { font-size: 13px; color: #888; margin-bottom: 20px; display: flex; gap: 15px; }
        .q-meta i { margin-right: 5px; }
        .q-content { font-size: 15px; line-height: 1.6; color: #444; white-space: pre-wrap; margin-bottom: 20px;}

        /* [추가] 첨부파일 스타일 */
        .attach-area { 
            margin-top: 20px; padding-top: 20px; border-top: 1px dashed #eee; 
            display: flex; align-items: center; font-size: 14px;
        }
        .attach-label { color: #888; margin-right: 10px; font-weight: bold; }
        .btn-download {
            text-decoration: none; color: #333; background-color: #f8f9fa; 
            padding: 8px 15px; border-radius: 6px; border: 1px solid #ddd;
            display: inline-flex; align-items: center; gap: 8px; transition: all 0.2s;
        }
        .btn-download:hover { background-color: #e9ecef; color: #000; }

        /* 2. 상품 정보 섹션 */
        .prod-label { font-size: 14px; font-weight: bold; margin-bottom: 15px; color: #333; }
        .prod-card { display: flex; gap: 20px; align-items: center; }
        .prod-thumb { width: 100px; height: 100px; object-fit: cover; border-radius: 8px; border: 1px solid #eee; }
        .prod-info h4 { font-size: 16px; margin: 0 0 5px 0; font-weight: bold; }
        .prod-price { color: #3b82f6; font-weight: bold; font-size: 16px; margin-bottom: 5px; }
        .prod-desc { font-size: 13px; color: #888; }
        .btn-prod-link { 
            display: block; width: 100%; background-color: #81d4c8; color: #fff; 
            text-align: center; padding: 12px; border-radius: 6px; margin-top: 15px; 
            text-decoration: none; font-weight: bold; transition: background 0.2s;
        }
        .btn-prod-link:hover { background-color: #6bc0b3; color: #fff; }

        /* 3. 답변 섹션 */
        .a-header { display: flex; align-items: center; margin-bottom: 15px; }
        .a-title { font-size: 16px; font-weight: bold; color: #333; margin-right: 10px; }
        .a-meta { font-size: 13px; color: #888; }
        .a-meta i { margin-right: 5px; }
        .a-content { font-size: 15px; line-height: 1.6; color: #444; background-color: #f9f9f9; padding: 20px; border-radius: 8px; }
        
        .no-answer { text-align: center; color: #999; padding: 20px; font-size: 14px; }
    </style>
</head>
<body>

<div id="wrap">
    <jsp:include page="../common/header.jsp"/>
    
    <div class="main-wrapper">
        <jsp:include page="../common/sidebar.jsp">
            <jsp:param name="activeMenu" value="inquiry"/>
        </jsp:include>

        <main class="content-body">
            <div class="detail-container">
                
                <div class="page-header-row">
                    <a href="my_inquiry.jsp" class="btn-back"><i class="fa-solid fa-arrow-left"></i></a>
                    <h2 class="page-title">Q&A 상세 보기</h2>
                </div>

                <div class="info-box">
                    <div class="q-title">
                        [<%= dto.getTypeLabel() %>] <%= dto.getTitle() %>
                    </div>
                    <div class="q-meta">
                        <span><i class="fa-regular fa-user"></i> <%= dto.getUserId() %></span>
                        <span><i class="fa-regular fa-calendar"></i> <%= dto.getWriteDate() %></span>
                    </div>
                    
                    <div class="q-content"><%= dto.getContent() %></div>

                    <% 
                        String fileName = dto.getFileName();
                        if (fileName != null && !fileName.isEmpty()) { 
                            // 한글 파일명 URL 인코딩 처리
                            String encodedFileName = URLEncoder.encode(fileName, "UTF-8").replaceAll("\\+", "%20");
                    %>
                    <div class="attach-area">
                        <span class="attach-label"><i class="fa-solid fa-paperclip"></i> 첨부파일:</span>
                        <a href="<%= ctx %>/inquiry_uploads/<%= encodedFileName %>" class="btn-download" download="<%= fileName %>">
                            <%= fileName %> <i class="fa-solid fa-download"></i>
                        </a>
                    </div>
                    <% } %>
                </div>

                <% if (dto.getImageTitle() != null) { %>
                <div class="info-box">
                    <div class="prod-label">선택된 상품 정보</div>
                    <div class="prod-card">
                        <img src="<%= ctx %><%= dto.getImageThumbnail() %>" class="prod-thumb" alt="Product Image">
                        <div class="prod-info">
                            <h4><%= dto.getImageTitle() %></h4>
                            <div class="prod-price"><%= df.format(dto.getImagePrice()) %>원</div>
                            <div class="prod-desc">해당 상품에 대한 문의입니다.</div>
                        </div>
                    </div>
                    <a href="<%= ctx %>/userImage/ImageDetail.jsp?id=<%= dto.getImageId() %>" class="btn-prod-link">상품 페이지로 이동</a>
                </div>
                <% } %>

                <div class="info-box">
                    <div class="prod-label">관리자 답변</div>
                    
                    <% if (dto.getAnswerContent() != null) { %>
                        <div class="a-header">
                            <span class="a-meta"><i class="fa-solid fa-headset"></i> 운영자</span>
                            <span class="a-meta" style="margin-left: 10px;">
                                <i class="fa-regular fa-calendar"></i> <%= dto.getAnswerDate() %>
                            </span>
                        </div>
                        <div class="a-content">
                            <%= dto.getAnswerContent() %>
                        </div>
                    <% } else { %>
                        <div class="no-answer">
                            <i class="fa-regular fa-clock" style="font-size: 24px; margin-bottom: 10px; display: block;"></i>
                            아직 답변이 등록되지 않았습니다.<br>
                            빠른 시일 내에 답변 드리겠습니다.
                        </div>
                    <% } %>
                </div> 

                <div class="btn-area" style="text-align: center; margin-top: 40px; margin-bottom: 40px;">
                    <a href="my_inquiry.jsp" class="btn btn-light" style="border: 1px solid #ddd; padding: 10px 30px;">목록</a>
                    
                    <% 
					   boolean isMine = userId.equals(dto.getUserId());
					   boolean isPending = dto.getAnswerContent() == null; 
					   
					   if (isMine && isPending) { 
					%>
					    <a href="inquiry_modify.jsp?seq=<%= inquiryId %>" class="btn btn-primary" style="padding: 10px 30px; margin-left: 10px; background-color: #007bff; color: white; border: none;">수정</a>
					    <button type="button" onclick="deleteInquiry()" class="btn btn-dark" style="padding: 10px 30px; margin-left: 5px;">삭제</button>
					<% } %>
                </div>
                </div> </main>
    </div>

    <jsp:include page="../common/footer.jsp"/>
</div>

<script>
    function deleteInquiry() {
        if(confirm("정말 이 문의글을 삭제하시겠습니까?\n삭제된 글은 복구할 수 없습니다.")) {
            // 삭제 처리 페이지로 이동 (seq 파라미터 전달)
            location.href = "inquiry_delete_process.jsp?seq=<%= inquiryId %>";
        }
    }
</script>
</body>
</html>