<%@page import="dto.DownloadDTO"%>
<%@page import="service.DownloadService"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<%
	/* ==================================================================
	[보안: 관리자 세션 체크]
	- 세션이 없으면 login 폴더의 admin_login.jsp로 이동
	================================================================== */
	if (session.getAttribute("adminId") == null) {
	%>
	 <script>
	     alert("관리자 로그인이 필요한 페이지입니다.");
	     // 현재 폴더(admin_member)에서 상위(..)로 나간 후 login 폴더로 진입
	     location.href = "../login/admin_login.jsp"; 
	 </script>
	<%
	 return; // 이후 로직 실행 중단
	}
	%>
<!DOCTYPE html>
<html lang="en" class="support_mobile">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<head>
<meta charset="utf-8">
<meta http-equiv="X-UA-Compatible" content="IE=edge">
<meta name="robots" content="index, follow"/>
<meta name="viewport" content="initial-scale=1.0">

<meta name="google-site-verification" content="QonBJopaong9OC1j3bE1rdQCMYEoiCB5OoElHZbrf2A" />
<meta name="google" value="notranslate">
<meta name="google" content="notranslate">

<link href="https://www.crowdpic.net/boot/bootstrap/css/bootstrap.min.css" rel="stylesheet">
<link href="https://www.crowdpic.net/css/creative.css?1111" rel="stylesheet">

<title>다운로드 관리</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">

<style type="text/css">
/* 공통 카드 스타일 */
.detail-card {
    border: 1px solid #e5e7eb;
    border-radius: 12px;
    padding: 20px;
    background: #fff;
    margin-bottom: 20px;
}

/* 상단 영역 */
.detail-header {
    display: flex;
    gap: 20px;
    align-items: center;
}

.detail-header img {
    width: 260px;
    height: 170px;
    object-fit: cover;
    border-radius: 10px;
    border: 1px solid #ddd;
}

.detail-header-info h3 {
    margin: 0 0 8px;
    font-size: 20px;
    font-weight: 600;
}

.detail-header-info p {
    margin: 2px 0;
    color: #555;
    font-size: 14px;
}

/* 정보 카드 3열 */
.info-grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 16px;
    margin-top: 20px;
}

.info-box {
    border: 1px solid #e5e7eb;
    border-radius: 10px;
    padding: 16px;
}

.info-box h4 {
    font-size: 15px;
    font-weight: 600;
    margin-bottom: 12px;
}

.info-box table {
    width: 100%;
    border-collapse: collapse;
}

.info-box td {
    padding: 6px 0;
    font-size: 14px;
    color: #444;
}

/* 취소 버튼 */
.btn-cancel {
    background-color: #ef4444;
    color: #fff;
    border: none;
    padding: 10px 16px;
    border-radius: 6px;
    cursor: pointer;
    font-size: 14px;
}

.btn-cancel:hover {
    background-color: #dc2626;
}

/* 취소 완료 문구 */
.canceled-text {
    color: #999;
    font-size: 14px;
}
</style>

<script type="text/javascript">
function cancelOrder(purchase_id){
	if(confirm("정말 취소하시겠습니까?")){
		 $.ajax({
	            url: "download_cancel_process.jsp",
	            type: "POST",
	            data: { purchase_id: purchase_id },
	            success: function(result){
	                if(result.trim() == "success"){
	                    alert("취소가 완료되었습니다");
	                    location.reload();
	                } else {
	                    alert("취소 실패");
	                }
	            },
	            error: function(){
	                alert("서버 오류");
	            }
	        });
	}
}
</script>
</head>

<body>
<div id="wrap">
<div class="container main">
	
	<div id="static-content" class="col-md-9">
	<div class="guide-section">
	<h1 id="par-1" class="page-header">다운로드 관리</h1>
	<%
		int purchase_id = Integer.parseInt(request.getParameter("purchase_id"));
		DownloadService ds = new DownloadService();
		
		DownloadDTO dDTO = ds.downloadOrderDetail(purchase_id);
		
		request.setAttribute("id", dDTO.getDownloadId());
	%>
	<div class="detail-card">
	    <div class="detail-header">
	        <img src="<%= request.getContextPath() %><%= dDTO.getThumbnailUrl() %>">
	        <div class="detail-header-info">
	            <h3><%= dDTO.getTitle() %></h3>
	            <p>주문자: <%= dDTO.getUserName() %> (<%= dDTO.getUserId() %>)</p>
	            <p>다운로드 일: <%= dDTO.getPurchaseDate() %></p>
	        </div>
	    </div>
	</div>
	
	<div class="info-grid">
	
	    <div class="info-box">
	        <h4>기본 정보</h4>
	        <table>
	            <tr><td>다운로드 일</td></tr>
	            <tr><td><%= dDTO.getPurchaseDate() %></td></tr>
	            <tr><td>다운로드 번호</td></tr>
	            <tr><td><%= dDTO.getDownloadId() %></td></tr>
	        </table>
	    </div>
	
	    <div class="info-box">
	        <h4>주문 및 결제 정보</h4>
	        <table>
	            <tr><td>주문자</td></tr>
	            <tr><td><%= dDTO.getUserName() %> (<%= dDTO.getUserId() %>)</td></tr>
	            <tr><td>결제 크레딧</td></tr>
	            <tr><td><%= dDTO.getPrice() %> C</td></tr>
	        </table>
	    </div>
	
	    <div class="info-box">
	        <h4>구매 취소 관리</h4>
	        <%
	            boolean flag = dDTO.getIsCanceled().toCharArray()[0] == 'N';
	            if(flag){
	        %>
	            <button class="btn-cancel"
	                onclick="cancelOrder('<%= dDTO.getDownloadId() %>')">
	                구매 취소
	            </button>
	        <% } else { %>
	            <span class="canceled-text">이미 취소된 주문입니다</span>
	        <% } %>
	    </div>
	
	</div>
</body>
</html>
