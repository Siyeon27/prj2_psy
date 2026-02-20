<%@page import="service.CommentService"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.util.List"%>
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

<%
request.setCharacterEncoding("UTF-8");
%>

<jsp:useBean id="cDTO" class="dto.CommentDTO" scope="page"  />
<jsp:setProperty name="cDTO" property="*" />

<%
//web parameter로 title, content가 입력되고 
//그 외 IP: request 내장 갱체이고, ID는 session에서 얻어야 한다
cDTO.setCommentId(Integer.parseInt(request.getParameter("commentId")));

CommentService cs = new CommentService();
pageContext.setAttribute("user_id", cs.findUser(cDTO.getCommentId()));

boolean flag = cs.removeComment(cDTO.getCommentId());
pageContext.setAttribute("flag", flag);
%>

<script type="text/javascript">
<c:choose>
	<c:when test="${flag}">
	msg = "댓글이 삭제되었습니다..";
	alert(msg);
	location.href="chk_members_comments.jsp?user_id=${user_id}";
	</c:when>
	
	<c:otherwise>
	var msg = "오류!";
	alert(msg);
	history.back();
	</c:otherwise>
</c:choose>
</script>