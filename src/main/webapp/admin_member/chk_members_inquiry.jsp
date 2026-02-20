<%@page import="dto.InquiryDTO"%>
<%@page import="service.AnswerService"%>
<%@page import="service.InquiryService"%>
<%@page import="java.util.Date"%>
<%@page import="java.util.Calendar"%>
<%@page import="java.text.SimpleDateFormat"%>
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

<title>문의 관리</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">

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
    table-layout: fixed;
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

.like-summary-box {
    width: 100%;
    border: 1px solid #666; 
    margin-bottom: 20px;
    font-size: 12px;
    background: #fff;
}

.like-summary-row {
    display: block; 
    width: 100%;
    box-sizing: border-box;
}

.like-summary-row:first-child {
    background-color: #666;
    color: #fff;
    text-align: center;
    padding: 8px 0;
    border-bottom: 1px solid #666;
}

.like-summary-row:last-child {
    background-color: #fff;
    color: #666;
    padding: 15px 20px;
    text-align: left;
}

.like-summary-row .label {
    width: auto;
    background: transparent;
    padding: 0;
    color: inherit;
    font-weight: normal;
    height: auto;
    display: inline;
}

.like-summary-row .value {
    padding-left: 5px;
    color: inherit;
    display: inline;
}

.like-summary-row.strong .value {
    font-weight: bold;
    color: inherit;
}

/* 검색 영역 스타일 */
.search-area {
    background-color: #f9f9f9;
    border: 1px solid #ddd;
    padding: 15px;
    margin-bottom: 20px;
}

.search-row {
    display: flex;
    align-items: center;
    margin-bottom: 10px;
}

.search-row label {
    min-width: 80px;
    font-size: 13px;
    font-weight: bold;
}

.search-row select,
.search-row input[type="text"] {
    padding: 5px 10px;
    border: 1px solid #ccc;
    font-size: 13px;
}

.search-row select {
    width: 200px;
}

.search-btn-area {
    text-align: center;
    padding-top: 10px;
}

.search-btn {
    background-color: #5a5a5a;
    color: white;
    border: none;
    padding: 8px 30px;
    font-size: 13px;
    cursor: pointer;
    border-radius: 3px;
}

.search-btn:hover {
    background-color: #404040;
}

/* 테이블 스타일 개선 */
.collection-content thead td {
    background-color: #e0e0e0;
    text-align: center;
}

.collection-content tbody td:first-child {
    text-align: center;
    width: 150px;
}

.collection-content tbody td:nth-child(2) {
    text-align: center;
    width: 120px;
}

.collection-content tbody td:nth-child(3) {
    padding-left: 15px;
}

.collection-content tbody td:last-child {
    text-align: center;
    width: 60px;
}

/* 답변 행 스타일 */
.answer-row td {
    background-color: #f5f5f5 !important;
}

.answer-row td:nth-child(2) {
    color: #ff7171;
    font-weight: bold;
}

.answer-icon {
    color: #ff7171;
    margin-right: 5px;
}
</style>

</head>

<body>
<div id="wrap">
<div id="top">

<div class="container main">
	
	<div id="static-content" class="col-md-9">
	<c:catch var="error">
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

		InquiryService is = InquiryService.getInstance(); 
		AnswerService as = AnswerService.getInstance();
		request.setAttribute("user_id", request.getParameter("user_id"));
		
		String searchCategory = request.getParameter("category");
		
		List<InquiryDTO> inquiry = is.showMemberInquiries((String)request.getAttribute("user_id"));
		
		// 검색 필터링 (카테고리가 선택된 경우)
		if(searchCategory != null && !searchCategory.equals("")) {
			inquiry = inquiry.stream()
				.filter(i -> i.getType().equals(searchCategory))
				.collect(java.util.stream.Collectors.toList());
		}
	%>
		
		<div class="like-summary-box">
		    <div class="like-summary-row">
		        <span class="label">게시글 작성 현황</span>
		    </div>
		    <div class="like-summary-row strong">
		        <span class="label">작성 게시글</span>
		        : <span class="value" style="color:#ff7171;"><%= inquiry.size() %></span>개
		    </div>
		</div>
		
		<table class="collection-content ">
			<thead>
				<tr>
					<td>등록일시</td>
					<td>카테고리</td>
					<td>제목</td>
				</tr>
			</thead>
			<tbody>
			<% 
			if(inquiry.isEmpty()) {
			%>
				<tr>
					<td colspan="4" style="text-align:center; padding:30px;">등록된 게시글이 없습니다.</td>
				</tr>
			<%
			} else {
				for(InquiryDTO iDTO : inquiry) { 
			%>
				<tr>
					<td><%= iDTO.getWriteDate() %></td>
					<td><%= iDTO.getType() %></td>
					<td><%= iDTO.getTitle() %></td>
					
				</tr>
				<% if(as.hasAnswer(iDTO.getInquiryId())){ %>
				<tr class="answer-row">
					<td></td>
					<td><span class="answer-icon">↳ Re:</span><%= iDTO.getType() %></td>
					<td><%= as.getAnswer(iDTO.getInquiryId()).getContent() %></td>
					
				</tr>
				<%} %>
			<%
				}
			}
			%>
			</tbody>
		</table>
	</c:catch>
	<c:if test="${ not empty error }">
	<img src="../common/images/err_500.png">
	<c:out value="${ error }" />
	</c:if>
	
	<br/>
	<br/>
	<input type="button" onclick="location.href='chk_members_detail.jsp?user_id=${user_id}'" value="뒤로" />
	</div>
</div>
</div>
</div>

</body>
</html>