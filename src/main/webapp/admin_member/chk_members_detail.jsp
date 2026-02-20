<%@page import="dto.InquiryDTO"%>
<%@page import="service.InquiryService"%>
<%@page import="dto.WishDTO"%>
<%@page import="service.WishService"%>
<%@page import="dto.CommentDTO"%>
<%@page import="service.CommentService"%>
<%@page import="dto.MemberDTO"%>
<%@page import="service.MemberService"%>
<%@page import="java.util.List"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="en" class="support_mobile">
<head>
<meta charset="utf-8">
<meta http-equiv="X-UA-Compatible" content="IE=edge">
<meta name="viewport" content="initial-scale=1.0">
<title>회원 상세 정보</title>

<link href="https://www.crowdpic.net/boot/bootstrap/css/bootstrap.min.css" rel="stylesheet">
<link href="https://www.crowdpic.net/css/creative.css?1111" rel="stylesheet">
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">

<style type="text/css">
/* [기존 스타일 유지] */
.container.main { width: 100%; max-width: none; margin: 0; }
#static-content { width: 100%; }
#wrap { background-color: #6f6f6f; width: 840px; padding: 10px; }
#top { background-color: #ffffff; padding: 20px; border-radius: 4px; }

.collection-content { width: 100%; border-collapse: collapse; margin-bottom: 20px; font-size: 13px; table-layout: fixed; }
.collection-content thead td { background-color: #f6f6f6; font-weight: bold; border-bottom: 1px solid #ddd; padding: 10px; }
.collection-content tbody td { border-bottom: 1px solid #eee; padding: 10px; vertical-align: middle; }
.collection-content tbody tr td:nth-child(odd) { background-color: #fafafa; width: 15%; font-weight: bold; color: #555; }

/* 첫 번째 테이블(회원정보) 컬럼 너비 조정 */
.collection-content:first-of-type td:nth-child(1),
.collection-content:first-of-type td:nth-child(3),
.collection-content:first-of-type td:nth-child(5) { width: 12%; }
.collection-content:first-of-type td:nth-child(2),
.collection-content:first-of-type td:nth-child(4) { width: 21%; }
.collection-content:first-of-type td:nth-child(6) { width: 22%; text-align: right; }

.collection-content tbody tr td:nth-child(even) { width: 35%; }

.like-table td:nth-child(1), .comment-table td:nth-child(1) { width: 80px; }
.like-table td:nth-child(2) { width: calc(100% - 200px); }
.like-table td:nth-child(3) { width: 120px; text-align: right; }

.collection-title, h4 { font-size: 15px; font-weight: bold; margin: 25px 0 10px; padding-left: 10px; border-left: 4px solid #f5a623; }
table > tr > td { font-size: 12px; color: #666; }

table input[type="button"] { border: 1px solid #ccc; background-color: #fff; font-size: 12px; padding: 4px 8px; cursor: pointer; }
table input[type="button"]:hover { background-color: #f0f0f0; }

.collection-content td img { width: 40px; height: 40px; object-fit: cover; border-radius: 4px; }
.collection-content td { text-align: left; }
.collection-content td[colspan] { text-align: center; color: #888; padding: 20px; }

.comment-table td:nth-child(1) { width: 80px; }
.comment-table td:nth-child(2) { width: calc(100% - 80px); }

.inquiry-table { width: 100%; table-layout: fixed; }
.inquiry-table td:nth-child(1) { width: 20%; color: #777; }
.inquiry-table td:nth-child(2) { width: 18%; font-weight: bold; color: #555; }
.inquiry-table td:nth-child(3) { width: 62%; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.inquiry-table td { vertical-align: middle; }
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

                // 1. 파라미터 수신 및 Null 체크
                String user_id = request.getParameter("user_id");
                if(user_id == null) user_id = "";
                
                // 페이지 스코프에 저장 (JSP 내부 및 URL 링크용)
                pageContext.setAttribute("user_id", user_id);
                
                // 2. 회원 상세 정보 조회
                MemberService is = MemberService.getInstance();
                MemberDTO member = is.searchOneMember(user_id);
                pageContext.setAttribute("member", member);
            %>
            
            <table class="collection-content">
                <thead>
                    <tr>
                        <td colspan="6"><strong>회원 상세 정보</strong></td>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td>이름</td><td>${member.name}</td>
                        <td>아이디</td><td>${member.userId}</td>
                        <td>현재 크레딧</td><td>${member.currentCredit}</td>
                    </tr>
                    <tr>
                        <td>휴대폰</td><td>${member.phone == null ? '-' : member.phone}</td>
                        <td>이메일</td><td>${member.email}</td>
                        <td>총 크레딧</td><td>${member.totalCredit}</td>
                    </tr>
                </tbody>
            </table>
            
            <h4 class="collection-title">좋아요 내역</h4>
            <% 
                WishService ws = new WishService(); 
                List<WishDTO> wishList = ws.findWishlistMember(user_id);
            %>
            <table>
                <tr>
                <% 
                    if(wishList != null && !wishList.isEmpty()){ 
                %>
                    <td>최근 3건의 좋아요 내역</td>
                    <td><input type="button" onclick="location.href='chk_members_wishes.jsp?user_id=${user_id}'" value="전체 좋아요 조회" /></td>
                <% } %>
                </tr>
            </table>
            
            <table class="collection-content like-table">
                <% 
                if(wishList == null || wishList.isEmpty()){ 
                %>
                    <tr><td colspan="3">누른 좋아요가 없습니다</td></tr>
                <% 
                } else { 
                %>
                    <thead>
                        <tr>
                            <td>이미지</td>
                            <td>상품명</td>
                            <td>크레딧</td>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                    int loopCount = Math.min(wishList.size(), 3);
                    for(int i = 0; i < loopCount; i++){ 
                        WishDTO wDto = wishList.get(i);
                    %>
                        <tr>
                            <td><img src="<%= request.getContextPath() %><%= wDto.getThumbnailUrl() %>"></td>
                            <td><%= wDto.getTitle() %></td>
                            <td><%= wDto.getPrice() %></td>
                        </tr>
                    <% } %>
                    </tbody>
                <% } %>
            </table>
            
            <h4 class="collection-title">댓글 내역</h4>
            <% 
                CommentService cs = new CommentService(); 
                List<CommentDTO> comList = cs.findCommentsMember(user_id);
            %>
            <table>
                <% if(comList != null && !comList.isEmpty()){ %>
                <tr>
                    <td>최근 3건의 댓글 내역</td>
                    <td><input type="button" onclick="location.href='chk_members_comments.jsp?user_id=${user_id}'" value="전체 댓글 조회" /></td>
                </tr>
                <% } %>
            </table>
            
            <table class="collection-content comment-table">
                <% if(comList == null || comList.isEmpty()){ %>
                    <tr><td colspan="2">작성한 댓글이 없습니다</td></tr>
                <% } else { %>
                    <thead>
                        <tr>
                            <td>이미지</td>
                            <td>댓글</td>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        int loopCount = Math.min(comList.size(), 3);
                        for(int i = 0; i < loopCount; i++){ 
                            CommentDTO cDto = comList.get(i);
                    %>
                        <tr>
                            <td rowspan="2"><img src="<%= request.getContextPath() %><%= cDto.getThumbnailUrl() %>"></td>
                            <td><%= cDto.getTitle() %></td>
                        </tr>
                        <tr>
                            <td><%= cDto.getContent() %></td>
                        </tr>
                    <% } %>
                    </tbody>
                <% } %>
            </table>
                
            <h4 class="collection-title">문의 내역</h4>
            <% 
                InquiryService ins = InquiryService.getInstance(); 
                List<InquiryDTO> inqList = ins.showMemberInquiries(user_id);
            %>
            <table>
                <% if(inqList != null && !inqList.isEmpty()){ %>
                <tr>
                    <td>최근 3건의 문의 내역</td>
                    <td><input type="button" onclick="location.href='chk_members_inquiry.jsp?user_id=${user_id}'" value="전체 문의 조회" /></td>
                </tr>
                <% } %>
            </table>
            
            <table class="collection-content inquiry-table">
                <% if(inqList == null || inqList.isEmpty()){ %>
                    <tr><td colspan="3">작성한 문의가 없습니다</td></tr>
                <% } else { %>
                    <thead>
                        <tr>
                            <td>등록일시</td>
                            <td>카테고리</td>
                            <td>제목</td>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        int loopCount = Math.min(inqList.size(), 3);
                        for(int i = 0; i < loopCount; i++){
                            InquiryDTO iDto = inqList.get(i);
                    %>
                        <tr>
                            <td><%= iDto.getWriteDate() %></td>
                            <td><%= iDto.getType() %></td>
                            <td><%= iDto.getTitle() %></td>
                        </tr>
                    <% } %>
                    </tbody>
                <% } %>
            </table>
            
            </c:catch>
            <c:if test="${ not empty error }">
                <div style="padding: 20px; text-align: center; color: red; border: 1px solid red; margin-top: 20px;">
                    <strong>데이터를 불러오는 중 오류가 발생했습니다.</strong><br>
                    관리자에게 문의해주세요.<br>
                    <small>Error Info: <c:out value="${error}" /></small>
                </div>
            </c:if>
            
            <br/><br/>
            
            </div> </div> </div> </div> </body>
</html>