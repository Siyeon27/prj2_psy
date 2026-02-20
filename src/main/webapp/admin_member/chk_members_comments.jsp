<%@page import="dto.CommentDTO"%>
<%@page import="service.CommentService"%>
<%@page import="java.util.Date"%>
<%@page import="java.util.Calendar"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.util.List"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>



<!DOCTYPE html>
<html lang="en" class="support_mobile">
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

<title>회원 관리</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<style type="text/css">
.container.main {
    width: 100%;
    max-width: none;
    margin: 0;
}

#static-content {
    width: 100%;
}
#wrap {
    background-color: #6f6f6f;
    width: 840px;
    padding: 10px;
}

#top {
    background-color: #ffffff;
    padding: 20px;
    border-radius: 4px;
}
.collection-content {
    width: 100%;
    border-collapse: collapse;
    margin-bottom: 20px;
    font-size: 13px;
    table-layout: fixed;   /* ★ 핵심 */
}

.collection-content thead td {
    background-color: #f6f6f6;
    font-weight: bold;
    border-bottom: 1px solid #ddd;
    padding: 10px;
}

.collection-content tbody td {
    border-bottom: 1px solid #eee;
    padding: 10px;
    vertical-align: middle;
}
.collection-content tbody tr td:nth-child(odd) {
    background-color: #fafafa;
    width: 15%;
    font-weight: bold;
    color: #555;
}
.collection-content:first-of-type td:nth-child(1),
.collection-content:first-of-type td:nth-child(3),
.collection-content:first-of-type td:nth-child(5) {
    width: 12%;
}

.collection-content:first-of-type td:nth-child(2),
.collection-content:first-of-type td:nth-child(4) {
    width: 21%;
}

.collection-content:first-of-type td:nth-child(6) {
    width: 22%;
    text-align: right;
}

.collection-content tbody tr td:nth-child(even) {
    width: 35%;
}
.like-table {
    width: 100%;
    table-layout: fixed;
}

.like-table td:nth-child(1) {
    width: 80px;
    text-align: center;
}

.like-table td:nth-child(2) {
    width: auto;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
}

.like-table td:nth-child(3) {
    width: 120px;
    text-align: right;
    font-weight: bold;
}
.collection-title,
h4 {
    font-size: 15px;
    font-weight: bold;
    margin: 25px 0 10px;
    padding-left: 10px;
    border-left: 4px solid #f5a623;
}
table > tr > td {
    font-size: 12px;
    color: #666;
}

table input[type="button"] {
    border: 1px solid #ccc;
    background-color: #fff;
    font-size: 12px;
    padding: 4px 8px;
    cursor: pointer;
}

table input[type="button"]:hover {
    background-color: #f0f0f0;
}
.collection-content td img {
    width: 40px;
    height: 40px;
    object-fit: cover;
    border-radius: 4px;
}

.collection-content td {
    text-align: left;
}
.collection-content td[colspan] {
    text-align: center;
    color: #888;
    padding: 20px;
}
.comment-table td:nth-child(1) {
    width: 80px;
}

.comment-table td:nth-child(2) {
    width: calc(100% - 80px);
}
.collection-content td img {
    width: 48px;
    height: 48px;
    object-fit: cover;
    border-radius: 4px;
}
.inquiry-table {
    width: 100%;
    table-layout: fixed;
}

.inquiry-table td:nth-child(1) {
    width: 20%;
    color: #777;
    
}

.inquiry-table td:nth-child(2) {
    width: 18%;
    font-weight: bold;
    color: #555;
}

.inquiry-table td:nth-child(3) {
    width: 62%;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
}

.inquiry-table td {
    vertical-align: middle;
}
/* 총 좋아요 상품 수 요약 박스 */
.like-summary-box {
    width: 100%;
    /* 테두리를 헤더 색상과 맞추거나 옅은 회색으로 설정 */
    border: 1px solid #666; 
    margin-bottom: 20px;
    font-size: 12px;
    background: #fff;
}

.like-summary-row {
    /* 기존 flex 제거하고 블록 요소로 변경하여 상하 배치 */
    display: block; 
    width: 100%;
    box-sizing: border-box;
}

/* 첫 번째 줄 (헤더: 날짜 부분) 스타일 */
.like-summary-row:first-child {
    background-color: #666; /* 사진과 같은 진한 회색 배경 */
    color: #fff;            /* 흰색 글씨 */
    text-align: center;     /* 중앙 정렬 */
    padding: 8px 0;
    border-bottom: 1px solid #666;
}

/* 두 번째 줄 (내용: 개수 부분) 스타일 */
.like-summary-row:last-child {
    background-color: #fff; /* 흰색 배경 */
    color: #666;
    padding: 15px 20px;     /* 내부 여백 */
    text-align: left;       /* 좌측 정렬 */
}

/* 기존 .label 스타일 초기화 및 재정의 */
.like-summary-row .label {
    width: auto;            /* 고정 너비 제거 */
    background: transparent;/* 배경색 제거 */
    padding: 0;
    color: inherit;         /* 부모 색상 상속 (헤더는 흰색, 바디는 회색) */
    font-weight: normal;
    height: auto;
    display: inline;        /* 인라인 요소로 변경 */
}

/* 기존 .value 스타일 초기화 및 재정의 */
.like-summary-row .value {
    padding-left: 5px;
    color: inherit;         /* 부모 색상 상속 */
    display: inline;
}

/* 하단 텍스트 강조 */
.like-summary-row.strong .value {
    font-weight: bold;
    color: inherit;
}

/* 테이블 컬럼 너비 조정 */
.col-img { width: 100px; }
.col-del { width: 80px; text-align: center; }
.col-content { width: auto; }

/* 이미지 스타일 */
.collection-content img {
    width: 60px;
    height: 60px;
    object-fit: cover;
    border-radius: 4px;
}

/* 삭제 버튼 스타일 */
.btn-delete {
    border: 1px solid #ccc;
    background-color: #fff;
    font-size: 12px;
    padding: 4px 8px;
    cursor: pointer;
    border-radius: 2px;
}
.btn-delete:hover {
    background-color: #f0f0f0;
}

/* 댓글 내용 스타일 */
.comment-title {
    font-weight: bold;
    color: #333;
    margin-bottom: 5px;
    display: block;
}
.comment-text {
    color: #888;
    font-size: 12px;
}
</style>

<script type="text/javascript">
$(function(){
	$(".deleteCom").click(function(){ // 클래스 선택자(.)로 변경
	    var id =  $(this).data("id");
	
	    if(confirm("정말 삭제하시겠습니까?")){
	    	$("#comFrm").attr("action", "removeCommentProcess.jsp?commentId=" + id);
	        $("#comFrm").submit();
	    }
	});
	
});//ready

</script>
</head>

<body>

<div id="wrap">
<div id="top">
<div class="container main">
	<% 
	/* ==================================================================
	[보안: 관리자 세션 체크]
	- 세션이 없으면 login 폴더의 admin_login.jsp로 이동
	================================================================== */
	if (session.getAttribute("adminId") == null) {
	%>
	 <script>
	     alert("관리자 로그인이 필요한 페이지입니다.");
	     // 현재 폴더(admin)에서 상위(..)로 나간 후 login 폴더로 진입
	     location.href = "../login/admin_login.jsp"; 
	 </script>
	<%
	 return; // 이후 로직 실행 중단
	}
		request.setAttribute("user_id", request.getParameter("user_id"));
		CommentService cs = new CommentService(); 
		
		List<CommentDTO> commList = cs.findCommentsMember((String)request.getAttribute("user_id"));
		pageContext.setAttribute("commList", commList);
		
	%>
	<div id="static-content list" class="col-md-9">
	<div class="like-summary-box">
	    <div class="like-summary-row">
	        <span class="label">총 댓글단 상품 수</span>
	        <% SimpleDateFormat sdf = new SimpleDateFormat("yyyy년 MM월 dd일 HH시 mm분");
			Date today = Calendar.getInstance().getTime();
			%>
	        <span class="value">[<%= sdf.format(today) %>]</span>
	    </div>
	    <div class="like-summary-row strong">
	        <span class="label">총 댓글단 상품 수</span>
	        : <span class="value" style="color:#ff7171;"><%= commList.size() %></span>개
	    </div>
	</div>
	<form method="post" id="comFrm">
	<table class="collection-content comment-table">
		<thead>
			<tr>
				<td class="searchHead">이미지</td>
				<td class="searchHead">댓글</td>
				<td class="searchHead">삭제</td>
			</tr>
		</thead>
		<c:forEach var="comm" items="${commList }" varStatus="w" >
			<tr>
				<td><img src="${pageContext.request.contextPath}${comm.thumbnailUrl}" /></td>
				<td><c:out value="${comm.title }" /><br>
				&nbsp; ㄴ<c:out value="${comm.content }" /></td>
				<td><input type="button" class="deleteCom" value="x" data-id="${comm.commentId}" /></td>
			</tr>
		</c:forEach>
	</table>
	</form>
	</div>
	
	</div>
	<input type="button" onclick="location.href='chk_members_detail.jsp?user_id=${user_id}'" value="뒤로" />
	
</div>
</div>
</body>
</html>
