<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="dto.MemberDTO" %>
<%@ page import="dao.LoginDAO" %>
<%
    String ctx = request.getContextPath();
    String activeMenu = request.getParameter("activeMenu");
    if (activeMenu == null) activeMenu = "";

    // 1. 세션에서 아이디 가져오기
    String loginId = (String) session.getAttribute("loginId");
    
    // 2. 기본값 설정
    String name = "게스트";
    int credit = 0;
    String userTypeStr = "비회원";

    // 3. DB 조회
    if (loginId != null) {
        LoginDAO dao = LoginDAO.getInstance();
        MemberDTO member = dao.getMemberById(loginId);
        
        if (member != null) {
            name = member.getName();
            credit = member.getCurrentCredit();
            if ("A".equals(member.getUserType())) userTypeStr = "관리자";
            else userTypeStr = "일반회원";
        }
    }
%>
<style>
    /* --- Sidebar CSS --- */
    .sidebar {
        width: 260px;
        flex-shrink: 0;
        background: #fff;
        border-right: 1px solid #eee;
        padding-top: 30px;
    }

    .user-profile {
        padding: 0 25px 25px 25px;
        margin-bottom: 10px;
    }

    .user-name {
        font-size: 16px;
        font-weight: 700;
        color: #111;
        margin-bottom: 15px;
        display: block;
    }

    .user-balance {
        display: flex;
        justify-content: space-between;
        font-size: 14px;
        color: #666;
        margin-bottom: 20px;
    }

    .balance-num {
        color: #3b82f6; /* 파란색 */
        font-weight: 500;
    }

    /* '내 정보 관리' 버튼 */
    .btn-my-info {
        display: block;
        width: 100%;
        padding: 10px 0;
        text-align: center;
        border: 1px solid #3b82f6;
        background-color: #fff;
        color: #3b82f6;
        font-size: 14px;
        font-weight: 500;
        border-radius: 4px;
        transition: all 0.2s;
        text-decoration: none;
    }
    .btn-my-info:hover { background-color: #f0f7ff; }

    /* 사이드 메뉴 리스트 */
    .side-nav {
        list-style: none;
        padding: 0;
        margin: 0;
    }
    .side-nav li a {
        display: block;
        padding: 12px 25px;
        font-size: 14px;
        color: #666;
        text-decoration: none;
        transition: color 0.2s, background 0.2s;
    }
    .side-nav li a:hover {
        background-color: #f9f9f9;
        color: #000;
    }
    
    /* 활성화 상태 (active) */
    .side-nav li.active a {
        background-color: #f5f5f5;
        font-weight: 700;
        color: #000;
        border-left: 3px solid #3b82f6;
        padding-left: 22px;
    }

    /* 정적 메뉴 (등급 표시) */
    .side-nav li a.static-item {
        background-color: #eee;
        color: #888;
        cursor: default;
        pointer-events: none;
        font-weight: 600;
    }
</style>

<aside class="sidebar">
    <div class="user-profile">
        <span class="user-name"><%= name %>님</span>
        
        <div class="user-balance">
            <span>보유 크레딧</span>
            <span class="balance-num"><%= String.format("%,d", credit) %> C</span>
        </div>
        
        <a href="<%=ctx%>/mypage/my_info.jsp" class="btn-my-info">내 정보 관리</a>
    </div>

    <ul class="side-nav">
        <li><a href="#" class="static-item"><%= userTypeStr %></a></li>
        
        <li class="<%= "likes".equals(activeMenu) ? "active" : "" %>">
            <a href="<%=ctx%>/library/wishlist.jsp">좋아요</a>
        </li>
        <li class="<%= "comments".equals(activeMenu) ? "active" : "" %>">
            <a href="<%=ctx%>/library/my_comments.jsp">내 댓글 보기</a>
        </li>
        <li class="<%= "purchased".equals(activeMenu) ? "active" : "" %>">
            <a href="<%=ctx%>/library/purchased_img.jsp">구매한 이미지</a>
        </li>
        <li class="<%= "history".equals(activeMenu) ? "active" : "" %>">
            <a href="<%=ctx%>/payment/payment_history.jsp">결제 내역</a>
        </li>
        <li class="<%= "usage".equals(activeMenu) ? "active" : "" %>">
            <a href="<%=ctx%>/library/usage_history.jsp">크레딧 사용 내역</a>
        </li>
        <li class="<%= "payment".equals(activeMenu) ? "active" : "" %>">
            <a href="<%=ctx%>/payment/payment.jsp">결제 하기</a>
        </li>
        <li class="<%= "inquiry".equals(activeMenu) ? "active" : "" %>">
            <a href="<%=ctx%>/inquiry/my_inquiry.jsp">문의하기</a>
        </li>
    </ul>
</aside>