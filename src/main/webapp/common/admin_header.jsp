<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%-- 1. 관리자 세션 체크 (공통) --%>
 <%
	if (session.getAttribute("adminId") == null) {
%>
	<script>
		alert("관리자 로그인이 필요한 페이지입니다.");
		location.href = "<%= request.getContextPath() %>/login/admin_login.jsp"; 
	</script>
<%
		return;
	}

	// 2. 현재 활성화된 메뉴 확인
	String activeMenu = (String)request.getAttribute("activeMenu");
	if(activeMenu == null) activeMenu = "";
%>

<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
<link href="https://www.crowdpic.net/boot/bootstrap/css/bootstrap.min.css" rel="stylesheet">
<link href="https://www.crowdpic.net/css/creative.css?1111" rel="stylesheet">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<style type="text/css">
	/* 헤더 레이아웃 */
	.header-placeholder { display: flex; margin-right:-15px; margin-left:-15px; padding-bottom: 20px; height: 50px; padding-left: 30px; background-color: #FFFFFF; }
	.navbar-brand { color:#777; }
	.navbar-fixed-top { position:fixed; right:0; left:0; z-index:1030; }
	
	/* 로고 위치 */
	.header-placeholder > a > img { width: 270px; max-height: 50px; object-fit: contain; margin-left: 100px; }
	
	/* 상단 메뉴바 */
	.top-bar { background-color: #FFFFFF; width: 1635px; height:100%; position:absolute; top: 0px; right: 0px; display: flex; flex-direction: row; align-items: center; }
	
	/* [수정됨] 메뉴 스타일: 고정폭(100px)을 제거하고, 최소 너비와 패딩으로 조절 */
	.menu { 
		/* width: 100px;  <-- 기존 고정 너비 제거 또는 주석 처리 */
		min-width: 100px; /* 너무 좁아지지 않도록 최소 너비 설정 */
		padding: 0 20px;  /* 글자 좌우에 여백을 주어 자연스럽게 늘어남 */
		height: 100%; 
		display: flex; 
		align-items: center; 
		justify-content: center; 
		cursor: pointer; 
		white-space: nowrap; /* 글자가 줄바꿈되지 않도록 강제 */
		font-weight: 500;    /* 가독성을 위해 폰트 굵기 약간 조정 (선택사항) */
	}
	
	.menu:hover { border-bottom: 1px solid #7CD3CA; color:#7CD3CA; }
	
	/* 선택된 메뉴 스타일 */
	.menu-selected { border-bottom: 1px solid #7CD3CA; color:#7CD3CA; }
</style>

<div id="header-placeholder" class="header-placeholder navbar-fixed-top">
	<div>
		<a href="#void"><img src="<%=request.getContextPath()%>/common/images/crepic.png" alt="Crepic"
		onclick="location.href='<%= request.getContextPath() %>/userImage/ImageMain.jsp'"></a>
	</div>
	<div class="top-bar">
		<div class="menu <%= "dashboard".equals(activeMenu) ? "menu-selected" : "" %>" 
			 onclick="location.href='<%= request.getContextPath() %>/admin_dashboard/dashboard.jsp'">대시보드</div>
			 
		<div class="menu <%= "member".equals(activeMenu) ? "menu-selected" : "" %>" 
			 onclick="location.href='<%= request.getContextPath() %>/admin_member/member_dashboard.jsp'">회원 관리</div>
			 
		<div class="menu <%= "product".equals(activeMenu) ? "menu-selected" : "" %>" 
			 onclick="location.href='<%= request.getContextPath() %>/admin_Image/product_main.jsp'">상품 관리</div>
			 
		<div class="menu <%= "order".equals(activeMenu) ? "menu-selected" : "" %>" 
			 onclick="location.href='<%= request.getContextPath() %>/admin_order/credit.jsp'">주문 관리</div>
		
		<%-- [수정됨] <br> 제거하고 텍스트를 한 줄로 작성 --%>
		<div class="menu <%= "inquiry".equals(activeMenu) ? "menu-selected" : "" %>" 
			 onclick="location.href='<%= request.getContextPath() %>/admin_inquiry/inquiry.jsp'">문의/댓글 관리</div>
	</div>
</div>