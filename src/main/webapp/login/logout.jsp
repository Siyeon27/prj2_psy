<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // [핵심] 세션을 완전히 삭제합니다. (로그인 정보인 'loginMember'도 같이 사라짐)
    session.invalidate();
%>
<script>
    alert("로그아웃 되었습니다.");
    
    // 메인 페이지로 이동 (경로가 project/index.jsp 라고 가정)
    location.href = "<%=request.getContextPath()%>/userImage/ImageMain.jsp";
</script>