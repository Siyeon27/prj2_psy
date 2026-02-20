<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="dto.MemberDTO" %>
<%@ page import="dao.LoginDAO" %>
<%
    String ctx = request.getContextPath();
    
    // 1. 세션에서 아이디 확인
    // (일반 로그인 loginId, 관리자 로그인 adminId 둘 다 체크)
    String loginId = (String) session.getAttribute("loginId");
    String adminId = (String) session.getAttribute("adminId");
    
    // 로그인 여부 판단 (둘 중 하나라도 있으면 로그인 상태)
    boolean isLogin = (loginId != null || adminId != null);
    
    // 2. 화면에 보여줄 정보 변수 준비
    String showName = "";
    String showProfile = "";
    
    int userPoint = 0;
    
    // 3. 로그인 상태라면 DB에서 정보 조회
    if (isLogin) {
        LoginDAO dao = LoginDAO.getInstance();
        MemberDTO member = null;
        
        // 관리자라면
        if (adminId != null) {
             member = dao.getMemberById(adminId);
             showName = "관리자"; // 혹은 member.getName()
        } 
        // 일반 사용자라면
        else if (loginId != null) {
             member = dao.getMemberById(loginId);
        }
        
        if (member != null) {
            if(loginId != null) showName = member.getName(); // 일반 회원은 이름 표시
            showProfile = member.getProfileImage();
            userPoint = member.getCurrentCredit();
        } 
    }
    
 // 이미지 상세 페이지 여부 체크
    String uri = request.getRequestURI();
    boolean isDetailPage = uri.contains("ImageDetail.jsp");
    
%>

<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+KR:wght@300;400;500;700&display=swap" rel="stylesheet">

<style>
    /* 초기화 */
    * { box-sizing: border-box; }

    /* 헤더 전체 */
    header { 
        width: 100%; 
        border-bottom: 1px solid #e5e5e5; 
        background: #fff; 
        padding: 5px 0;
        min-width: 320px; 
    }
    
    header.detail-mode { min-width: 1200px; }
    header.detail-mode .header-inner { width: 1200px; margin: 0 auto; }

    /* 내부 컨테이너 */
    .header-inner { 
        display: flex; 
        align-items: center; 
        justify-content: space-between; 
        width: 100%; 
        height: 60px;
        padding: 0 15px; 
    }

    /* 1. 로고 */
    .header-logo { 
        width: 160px; 
        height: 100%; 
        display: flex; 
        align-items: center; 
        flex-shrink: 0; 
        margin-right: 20px; 
    }
    .header-logo a { display: flex; align-items: center; height: 100%; width: 100%; }
    .header-logo img { max-width: 100%; max-height: 100%; object-fit: contain; object-position: left center; }

    /* 2. 검색창 */
    .header-search-wrapper { 
        flex-grow: 1; 
        flex-shrink: 1; 
        min-width: 0; 
        display: flex; 
        align-items: center;
        background: #f2f2f2; 
        border-radius: 30px; 
        height: 50px; 
        max-width: 800px; 
        margin: 0 20px; 
    }

    .header-search-select { 
        height: 100%; 
        background: transparent; border: none; 
        padding: 0 0 0 20px; 
        font-size: 14px; color: #666; 
        outline: none; cursor: pointer; 
        flex-shrink: 0; 
        -webkit-appearance: none; -moz-appearance: none; appearance: none; 
        background-image: url('data:image/svg+xml;utf8,<svg fill="%23666" height="24" viewBox="0 0 24 24" width="24" xmlns="http://www.w3.org/2000/svg"><path d="M7 10l5 5 5-5z"/><path d="M0 0h24v24H0z" fill="none"/></svg>'); 
        background-repeat: no-repeat; background-position-x: 100%; background-position-y: 50%; padding-right: 25px;
    }

    .header-search-input { 
        flex: 1; 
        height: 100%; 
        border: none; background: transparent; 
        padding: 0 15px; 
        font-size: 15px; 
        outline: none; 
        min-width: 30px; 
    }

    .header-search-camera { 
        height: 100%; display: flex; align-items: center; justify-content: center; 
        padding: 0 15px; color: #999; font-size: 20px; cursor: pointer; flex-shrink: 0; 
    }
    
    .header-search-btn { 
        width: 60px; height: 100%; background: #3b82f6; border: none; color: white; font-size: 20px; cursor: pointer; 
        display: flex; align-items: center; justify-content: center; border-radius: 0 30px 30px 0; flex-shrink: 0; 
    }

    /* 3. 우측 메뉴 */
    .header-top-menu { 
        display: flex; 
        gap: 20px; 
        font-size: 15px; 
        color: #444; 
        font-weight: 600; 
        white-space: nowrap; 
        align-items: center; 
        list-style: none; margin: 0; padding: 0; 
        flex-shrink: 0; 
    }
    .header-top-menu li a { text-decoration: none; color: inherit; }

    .header-profile-icon { 
        width: 38px; height: 38px; 
        background-color: #3b82f6; border-radius: 50%; 
        display: flex; align-items: center; justify-content: center; 
        color: #fff; font-size: 18px; 
        overflow: hidden; 
        flex-shrink: 0; 
    }
    .header-profile-img { width: 100%; height: 100%; object-fit: cover; }

    /* =========================================
       [추가됨] 로그인 드롭다운 메뉴 스타일
       ========================================= */
    .login-dropdown-wrapper {
        position: relative; /* 드롭다운 위치 기준점 */
        cursor: pointer;
        padding: 10px 0; /* 마우스 호버 영역 확보 */
    }

    .login-dropdown-menu {
        display: none; /* 기본적으로 숨김 */
        position: absolute;
        top: 100%; /* 부모 요소 바로 아래 */
        left: 50%;
        transform: translateX(-50%); /* 가운데 정렬 */
        background-color: white;
        min-width: 140px;
        box-shadow: 0 4px 12px rgba(0,0,0,0.15);
        border-radius: 6px;
        border: 1px solid #eee;
        z-index: 1000;
        overflow: hidden;
        margin-top: -5px; /* 살짝 위로 올려서 자연스럽게 연결 */
    }

    /* 마우스를 올렸을 때 보여주기 */
    .login-dropdown-wrapper:hover .login-dropdown-menu {
        display: block;
    }

    /* 메뉴 아이템 스타일 */
    .login-dropdown-menu a {
        display: block;
        padding: 12px 15px;
        color: #333;
        text-decoration: none;
        font-size: 14px;
        text-align: center;
        transition: background-color 0.2s;
        border-bottom: 1px solid #f5f5f5;
    }

    .login-dropdown-menu a:last-child {
        border-bottom: none;
    }

    .login-dropdown-menu a:hover {
        background-color: #f7f9fa;
        color: #3b82f6; /* 파란색 강조 */
    }
	
	.header-point-info { display: flex; align-items: center; font-size: 14px; color: #555; white-space: nowrap; }
    .header-point-text { color: #338fed; font-weight: bold; margin-right: 15px; margin-left: 5px; }
    .btn-charge { border: 1px solid #338fed; color: #338fed; background: #fff; padding: 6px 15px; border-radius: 4px; font-weight: bold; text-decoration: none; font-size: 13px; transition: 0.2s; }
    .btn-charge:hover { background-color: #f0f8ff; }

    /* 반응형 처리 */
    @media (max-width: 1000px) {
        .header-logo { width: 130px; margin-right: 10px; }
        .header-top-menu { font-size: 13px; gap: 10px; }
        .header-search-wrapper { margin: 0 10px; }
        .header-search-select { font-size: 13px; padding-left: 10px; }
    }

    @media (max-width: 600px) {
        .header-logo { width: 100px; }
        .header-top-menu { font-size: 12px; gap: 5px; }
        .header-profile-icon { width: 30px; height: 30px; }
    }
</style>

<header class="<%= isDetailPage ? "detail-mode" : "" %>">
   <div class="header-inner">
      <div class="header-logo">
         <a href="<%=ctx%>/userImage/ImageMain.jsp">
             <img src="<%=ctx%>/common/images/crepic.png" alt="Crepic Logo">
         </a>
      </div>

      <form action="<%=ctx%>/userImage/ImageSearch.jsp" method="get" class="header-search-wrapper">
         <select name="category" class="header-search-select">
            <option>전체</option>
            <option>사진</option>
            <option>일러스트</option>
            <option>그래픽,템플릿</option>
            <option>3d</option>
            <option>아이콘</option>
         </select> 
         <input type="text" name="keyword" class="header-search-input" placeholder="이미지 검색">
         <div class="header-search-camera">
            <i class="fa-solid fa-camera"></i>
         </div>
         <button type="submit" class="header-search-btn">
            <i class="fa-solid fa-magnifying-glass"></i>
         </button>
      </form>

		<%
		if (isDetailPage && isLogin) {
		%>
		<div class="header-point-info">
			충전금 : <span class="header-point-text"><%=String.format("%,d", userPoint)%>원</span>
			<a href="<%=ctx%>/payment/payment.jsp" class="btn-charge">결제하기</a>
		</div>
		<%
		} else {
		%>
		<%-- 상세페이지라도 로그인이 안 되어 있다면 여기(일반 메뉴)가 뜹니다 --%>
		<ul class="header-top-menu">
			<li><a href="<%=ctx%>/payment/payment.jsp">결제하기</a></li>
			<li><a href="#">구매자 가이드</a></li>

			<%
			if (isLogin) {
			%>
			<li><a href="<%=ctx%>/login/logout.jsp">로그아웃</a></li>
			<li><a href="<%=ctx%>/mypage/my_info.jsp"
				class="header-profile-icon" title="<%=showName%>님"> <% if (showProfile != null && !showProfile.trim().isEmpty()) { %>

					<img
					src="<%=ctx%>/mypage/profile_view.jsp?name=<%=showProfile%>&t=<%=System.currentTimeMillis()%>"
					alt="프로필" class="header-profile-img"> <% } else { %> <i
					class="fa-solid fa-user"></i> <% } %>
			</a></li>
			<% } else { %>
			<li class="login-dropdown-wrapper"><a
				href="<%=ctx%>/login/login.jsp">로그인</a>

				<div class="login-dropdown-menu">
					<a href="<%=ctx%>/login/login.jsp">사용자 로그인</a> <a
						href="<%=ctx%>/login/admin_login.jsp">관리자 로그인</a>
				</div></li>

			<li><a href="<%=ctx%>/register/step1_agreement.jsp"
				style="color: #3b82f6;">회원가입</a></li>
			<% } %>
		</ul>
		<% } %>
   </div>
</header>