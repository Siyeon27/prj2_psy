<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.ImageService" %>
<%@ page import="dto.ImageDTO" %>
<%@ page import="java.text.DecimalFormat" %>
<%
    String ctx = request.getContextPath();
    
    // 1. [보안] 로그인 체크
    String userId = (String) session.getAttribute("loginId");
    
    if (userId == null) {
        String currentUrl = request.getRequestURI();
        if (request.getQueryString() != null) {
            currentUrl += "?" + request.getQueryString();
        }
        String encodedUrl = java.net.URLEncoder.encode(currentUrl, "UTF-8");
        
        out.println("<script>");
        out.println("alert('로그인이 필요한 서비스입니다.');");
        out.println("location.href='" + ctx + "/login/login.jsp?prevPage=" + encodedUrl + "';");
        out.println("</script>");
        return;
    }
    
    // 2. [필수] 이미지 ID 파라미터 체크
    String imgIdParam = request.getParameter("imgId");
    int imageId = 0;
    ImageDTO imgDTO = null;
    
    // 파라미터 누락 시 차단
    if(imgIdParam == null || imgIdParam.trim().isEmpty()){
        out.println("<script>");
        out.println("alert('잘못된 접근입니다. (문의할 상품 정보가 없습니다)');");
        out.println("history.back();");
        out.println("</script>");
        return;
    }

    try {
        imageId = Integer.parseInt(imgIdParam);
        
        // 이미지 정보 조회
        ImageService imgService = ImageService.getInstance();
        imgDTO = imgService.getSimpleImageDetail(imageId); 
        
        // DB에 이미지가 없는 경우 차단
        if(imgDTO == null) {
            out.println("<script>");
            out.println("alert('존재하지 않는 상품입니다.');");
            out.println("history.back();");
            out.println("</script>");
            return;
        }
        
    } catch(Exception e) {
        // 숫자가 아닌 값이 들어왔을 때
        out.println("<script>");
        out.println("alert('잘못된 접근입니다.');");
        out.println("history.back();");
        out.println("</script>");
        return;
    }
    
    DecimalFormat df = new DecimalFormat("#,###");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>문의하기 - Crepic</title>
    <link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script>
    
    <style>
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
        
        .privacy-box { 
            background-color: #f8f9fa; border: 1px solid #eee; padding: 20px; 
            margin-top: 20px; font-size: 13px; color: #666; 
        }
        .privacy-check { margin-top: 10px; text-align: right; font-size: 14px; font-weight: bold; }

        .btn-area { display: flex; justify-content: center; gap: 10px; margin-top: 30px; }
        .btn-cancel { background: #fff; border: 1px solid #ddd; padding: 10px 40px; color: #333; text-decoration: none; }
        .btn-submit { background: #000; border: 1px solid #000; padding: 10px 40px; color: #fff; border: none; cursor: pointer; }
    </style>

    <script>
        // 이메일 도메인 자동완성 및 잠금 기능
        function changeEmailDomain() {
            var select = document.getElementById("emailSelect");
            var input = document.getElementById("emailDomain");
            var selectedValue = select.value;

            if (selectedValue === "direct") {
                input.value = "";
                input.readOnly = false;
                input.focus();
            } else {
                input.value = selectedValue;
                input.readOnly = true; // 수정 불가
            }
        }

        function validateForm() {
            var title = document.getElementById("title").value;
            var type = document.getElementById("type").value;
            var content = document.getElementById("content").value;
            var privacy = document.getElementById("privacyCheck");

            if (title.trim() == "") { alert("제목을 입력해주세요."); return false; }
            if (type == "") { alert("카테고리를 선택해주세요."); return false; }
            if (content.trim() == "") { alert("본문을 입력해주세요."); return false; }
            if (!privacy.checked) { alert("개인정보 수집 및 이용에 동의해주세요."); return false; }
            
            return true;
        }
    </script>
</head>
<body>

<div id="wrap">
    <jsp:include page="../common/header.jsp"/>
    
    <div class="main-wrapper">
        <jsp:include page="../common/sidebar.jsp">
            <jsp:param name="activeMenu" value="write"/>
        </jsp:include>

        <main class="content-body">
            <div class="form-container">
                <div class="page-header">Q & A 작성</div>
                
                <form action="inquiry_write_process.jsp" method="post" enctype="multipart/form-data" onsubmit="return validateForm()">
                    <input type="hidden" name="imageId" value="<%= imageId %>">

                    <table class="write-table">
                        <tr>
                            <th>문의 상품</th>
                            <td colspan="3">
                                <div style="display: flex; align-items: center; gap: 15px;">
                                    <img src="<%= ctx %><%= imgDTO.getThumbnailUrl() %>" 
                                         alt="상품 이미지" 
                                         style="width: 80px; height: 80px; object-fit: cover; border: 1px solid #eee; border-radius: 4px;">
                                    <div>
                                        <div style="font-weight: bold; font-size: 15px; margin-bottom: 3px;">
                                            <%= imgDTO.getTitle() %>
                                        </div>
                                        <div style="color: #666; font-size: 13px;">
                                            상품 ID: <%= imageId %>
                                        </div>
                                        <div style="color: #3b82f6; font-weight: bold;">
                                            <%= df.format(imgDTO.getPrice()) %>원
                                        </div>
                                    </div>
                                </div>
                            </td>
                        </tr>

                        <tr>
                            <th>제목</th>
                            <td colspan="3">
                                <div style="display: flex; gap: 10px;">
                                    <input type="text" name="title" id="title" class="form-control-custom" placeholder="제목을 입력하세요">
                                    <select name="type" id="type" class="form-select-custom">
                                        <option value="">----선택해주세요----</option>
                                        <option value="LIC">라이선스문의</option>
                                        <option value="ORD">주문/결제문의</option>
                                    </select>
                                </div>
                            </td>
                        </tr>
                        <tr>
                            <th>작성자</th>
                            <td><input type="text" value="<%= userId %>" class="form-control-custom" readonly style="background:#f5f5f5; width: 200px; border:none;"></td>
                        </tr>
                        <tr>
                            <th>이메일</th>
                            <td>
                                <div style="display: flex; align-items: center; gap: 5px;">
                                    <input type="text" name="email1" class="form-control-custom" style="width: 150px;" placeholder="이메일"> @ 
                                    <input type="text" name="email2" id="emailDomain" class="form-control-custom" style="width: 150px;">
                                    
                                    <select id="emailSelect" class="form-select-custom" style="width: 150px;" onchange="changeEmailDomain()">
                                        <option value="direct">직접입력</option>
                                        <option value="naver.com">naver.com</option>
                                        <option value="gmail.com">gmail.com</option>
                                        <option value="daum.net">daum.net</option>
                                        <option value="nate.com">nate.com</option>
                                    </select>
                                </div>
                            </td>
                        </tr>
                        <tr>
                            <th>본문</th>
                            <td colspan="3">
                                <textarea name="content" id="content" class="form-control-custom" style="height: 200px; resize: none;"></textarea>
                            </td>
                        </tr>
                        <tr>
                            <th>첨부파일</th>
                            <td colspan="3">
                                <input type="file" name="file1" class="form-control-custom" style="width: 50%;">
                                <div style="font-size: 12px; color: #888; margin-top: 5px;">* 10MB 이하의 파일만 업로드 가능합니다.</div>
                            </td>
                        </tr>
                    </table>

                    <div class="privacy-box">
                        <strong>■ 개인정보의 수집 이용 목적</strong><br><br>
                        서비스 제공 및 계약의 이행, 구매 및 대금결제, 물품배송 또는 청구지 발송, 회원관리 등을 위한 목적
                    </div>
                    <div class="privacy-check">
                        개인정보 수집 및 이용에 동의하십니까? 
                        <input type="checkbox" id="privacyCheck"> 개인정보처리방침 동의
                    </div>

                    <div class="btn-area">
                        <a href="my_inquiry.jsp" class="btn-cancel">목록</a>
                        <button type="submit" class="btn-submit">등록</button>
                    </div>
                </form>
            </div>
        </main>
    </div>

    <jsp:include page="../common/footer.jsp"/>
</div>

</body>
</html>