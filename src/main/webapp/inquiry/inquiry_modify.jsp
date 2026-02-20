<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.InquiryService" %>
<%@ page import="dto.InquiryDTO" %>
<%@ page import="java.text.DecimalFormat" %>
<%
    String ctx = request.getContextPath();
    String userId = (String) session.getAttribute("loginId");
    
    if (userId == null) {
        out.println("<script>alert('로그인이 필요합니다.'); location.href='../login/login.jsp';</script>");
        return;
    }
    
    String seqParam = request.getParameter("seq");
    if (seqParam == null || seqParam.isEmpty()) {
        out.println("<script>history.back();</script>");
        return;
    }
    
    int inquiryId = Integer.parseInt(seqParam);
    InquiryService service = InquiryService.getInstance();
    InquiryDTO dto = service.getInquiryDetail(inquiryId);
    
    if (dto == null || !userId.equals(dto.getUserId())) {
        out.println("<script>alert('수정 권한이 없습니다.'); history.back();</script>");
        return;
    }
    
    DecimalFormat df = new DecimalFormat("#,###");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>문의 수정 - Crepic</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        /* 기존 스타일 재사용 */
        body { background-color: #f5f6f7; margin: 0; padding: 0; }
        #wrap { display: flex; flex-direction: column; min-height: 100vh; }
        .main-wrapper { display: flex; width: 100%; min-height: calc(100vh - 200px); border-top: 1px solid #eee; }
        .content-body { flex-grow: 1; padding: 40px; display: flex; flex-direction: column; align-items: center; }
        .form-container { width: 100%; max-width: 900px; background: #fff; padding: 40px; border-radius: 4px; border: 1px solid #ddd; }
        .page-header { text-align: center; margin-bottom: 40px; font-size: 24px; font-weight: bold; }
        .write-table { width: 100%; border-collapse: collapse; border-top: 2px solid #333; }
        .write-table th, .write-table td { padding: 15px; border-bottom: 1px solid #eee; vertical-align: middle; }
        .write-table th { background-color: #f9f9f9; width: 150px; font-weight: bold; color: #333; text-align: left; }
        .form-control-custom { width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 4px; }
        .form-select-custom { width: 200px; padding: 10px; border: 1px solid #ddd; border-radius: 4px; }
        .btn-area { display: flex; justify-content: center; gap: 10px; margin-top: 30px; }
        .btn-cancel { background: #fff; border: 1px solid #ddd; padding: 10px 40px; color: #333; text-decoration: none; }
        .btn-submit { background: #000; border: 1px solid #000; padding: 10px 40px; color: #fff; border: none; cursor: pointer; }
    </style>
</head>
<body>
<div id="wrap">
    <jsp:include page="../common/header.jsp"/>
    <div class="main-wrapper">
        <jsp:include page="../common/sidebar.jsp"><jsp:param name="activeMenu" value="inquiry"/></jsp:include>
        <main class="content-body">
            <div class="form-container">
                <div class="page-header">Q & A 수정</div>
                
                <form action="inquiry_modify_process.jsp" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="inquiryId" value="<%= inquiryId %>">
                    
                    <input type="hidden" name="originalFileName" value="<%= dto.getFileName() != null ? dto.getFileName() : "" %>">

                    <table class="write-table">
                        <% if(dto.getImageTitle() != null) { %>
                        <tr>
                            <th>문의 상품</th>
                            <td colspan="3">
                                <div style="display: flex; align-items: center; gap: 15px;">
                                    <img src="<%= ctx %><%= dto.getImageThumbnail() %>" style="width: 80px; height: 80px; object-fit: cover; border: 1px solid #eee; border-radius: 4px;">
                                    <div>
                                        <div style="font-weight: bold;"><%= dto.getImageTitle() %></div>
                                        <div style="color: #3b82f6; font-weight: bold;"><%= df.format(dto.getImagePrice()) %>원</div>
                                    </div>
                                </div>
                            </td>
                        </tr>
                        <% } %>

                        <tr>
                            <th>제목</th>
                            <td colspan="3">
                                <div style="display: flex; gap: 10px;">
                                    <input type="text" name="title" value="<%= dto.getTitle() %>" class="form-control-custom">
                                    <select name="type" class="form-select-custom">
                                        <option value="LIC" <%= "LIC".equals(dto.getType()) ? "selected" : "" %>>라이선스문의</option>
                                        <option value="ORD" <%= "ORD".equals(dto.getType()) ? "selected" : "" %>>주문/결제문의</option>
                                    </select>
                                </div>
                            </td>
                        </tr>
                        <tr>
                            <th>작성자</th>
                            <td><%= userId %></td>
                        </tr>
                        <tr>
                            <th>본문</th>
                            <td colspan="3">
                                <textarea name="content" class="form-control-custom" style="height: 200px; resize: none;"><%= dto.getContent() %></textarea>
                            </td>
                        </tr>
                        <tr>
                            <th>첨부파일</th>
                            <td colspan="3">
                                <% if(dto.getFileName() != null) { %>
                                    <div style="margin-bottom: 10px;">
                                        현재 파일: <strong><%= dto.getFileName() %></strong>
                                    </div>
                                <% } %>
                                <input type="file" name="file1" class="form-control-custom" style="width: 50%;">
                                <div style="font-size: 12px; color: #888; margin-top: 5px;">* 파일 업로드 시 기존 파일은 삭제됩니다.</div>
                            </td>
                        </tr>
                    </table>

                    <div class="btn-area">
                        <a href="inquiry_detail.jsp?seq=<%= inquiryId %>" class="btn-cancel">취소</a>
                        <button type="submit" class="btn-submit">수정 완료</button>
                    </div>
                </form>
            </div>
        </main>
    </div>
    <jsp:include page="../common/footer.jsp"/>
</div>
</body>
</html>