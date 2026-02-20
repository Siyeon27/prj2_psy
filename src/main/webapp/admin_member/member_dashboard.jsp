<%@page import="dto.WithdrawalDTO"%>
<%@page import="dto.MemberDTO"%>
<%@page import="service.WithdrawalService"%>
<%@page import="service.MemberService"%>
<%@page import="java.util.List"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%
    /* ==================================================================
    [보안: 관리자 세션 체크]
    ================================================================== */
    if (session.getAttribute("adminId") == null) {
    %>
     <script>
         alert("관리자 로그인이 필요한 페이지입니다.");
         location.href = "../login/admin_login.jsp"; 
     </script>
    <%
     return; 
    }
%>

<!DOCTYPE html>
<html lang="en" class="support_mobile">
<head>
<meta charset="utf-8">
<meta name="viewport" content="initial-scale=1.0">
<title>대시보드</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<%-- [헤더 설정] 상단 메뉴 중 '회원 관리' 활성화 --%>
<% request.setAttribute("activeMenu", "member"); %>

<style type="text/css">
    /* ==================================================================
       [공통 레이아웃 & 사이드바 스타일]
       ================================================================== */
    * { box-sizing: border-box; }
    body { font-family: 'Noto Sans KR', sans-serif; margin: 0; padding: 0; background-color: #F5F6F8; color: #333; font-size: 13px; }
    
    #wrap { display: flex; min-height: 100vh; padding-top: 50px; }
    
    /* 사이드바 스타일 */
    aside { 
        width: 240px; 
        background: #fff; 
        border-right: 1px solid #eee; 
        display: flex; 
        flex-direction: column; 
        position: fixed; 
        top: 50px; 
        bottom: 0;
        left: 0;
        z-index: 100;
        overflow-y: auto;
    }

    /* 메인 컨텐츠 래퍼 */
    .main-content-wrap { 
        flex: 1; 
        margin-left: 240px; 
        display: flex; 
        flex-direction: column; 
        min-width: 0;
    }
    
    main { flex: 1; padding: 30px; background-color: #fff; }

    /* [사이드바 내부 컴포넌트] */
    .user-profile { 
        margin: 20px; 
        padding: 25px 20px; 
        background-color: #fff; 
        border: 1px solid #eee; 
        border-radius: 10px; 
        box-shadow: 0 2px 10px rgba(0,0,0,0.03); 
        color: #555; 
        text-align: center; 
        display: flex;
        flex-direction: column;
        align-items: center;
        gap: 15px;
    }
    .user-id-text { font-weight: 700; font-size: 16px; color: #333; display: block; }
    
    .btn-logout { 
        background: #fff; border: 1px solid #e0e0e0; padding: 8px 20px; 
        font-size: 12px; font-weight: 600; color: #666; cursor: pointer; 
        border-radius: 50px; transition: all 0.3s cubic-bezier(0.25, 0.8, 0.25, 1);
        display: inline-flex; align-items: center; gap: 8px; 
        box-shadow: 0 2px 4px rgba(0,0,0,0.05);
    }
    .btn-logout:hover {
        background: linear-gradient(135deg, #ff6b6b 0%, #ff4757 100%); 
        color: #fff; border-color: transparent; transform: translateY(-2px); 
        box-shadow: 0 4px 12px rgba(255, 71, 87, 0.3);
    }
    .btn-logout i { font-size: 11px; transition: transform 0.3s; }
    .btn-logout:hover i { transform: rotate(90deg); }

    /* 사이드 메뉴 */
    .side-menu { list-style: none; padding: 0; margin: 0; }
    .side-menu li { padding: 15px 20px; cursor: pointer; color: #444; font-size: 14px; border-left: 4px solid transparent; }
    .side-menu li:hover { background-color: #f0f8ff; }
    .side-menu li.active { background-color: #E3F2FD; color: #1E88E5; font-weight: bold; border-left: 4px solid #1E88E5; }

    /* ==================================================================
       [페이지 전용 스타일]
       ================================================================== */
    .page-header { margin-bottom: 20px; padding-bottom: 10px; border-bottom: 1px solid #eee; font-size: 24px; font-weight: bold; color: #333; }

    /* 통계 테이블 스타일 */
    .collection-content { width: 100%; border-collapse: collapse; margin-bottom: 40px; border: 1px solid #D5D5D6; }
    .collection-content th { padding: 15px; background-color: #89AFDD; color: #fff; text-align: left; font-size: 15px; }
    .collection-content td { border: 1px solid #D5D5D6; padding: 15px; text-align: center; }
    
    .manageInfo { background-color: #E5E9F3; color: #475E90; font-weight: bold; font-size: 14px; }
    .manageInfoDetail { background-color: #fff; padding: 20px !important; font-size: 14px; }
    
    /* 활성화된 탭 강조 스타일 */
    .manageInfoDetail.active { background-color: #f0f8ff !important; border: 2px solid #89AFDD; }

    /* 링크 스타일 */
    .manageInfoDetail > a { text-decoration: none; cursor: pointer; display: block; width: 100%; height: 100%; }
    .manageInfoDetail > a > label { color: #475E90; font-size: 24px; font-weight: bold; text-decoration: underline; cursor: pointer; margin-right: 5px; }
    .manageInfoDetail > a > label:hover { color: #2a3d66; }

    /* 하단 테이블 스타일 */
    .bold { font-weight: bold; margin-bottom: 15px; font-size: 16px; color: #444; display: block; }
    
    .registerUsers { width: 100%; border-collapse: collapse; border-top: 2px solid #333; margin-top: 10px; }
    .registerUsers th { background-color: #f9f9f9; padding: 12px; border-bottom: 1px solid #ddd; font-weight: 600; text-align: center; color: #555; }
    .registerUsers td { padding: 12px; border-bottom: 1px solid #eee; text-align: center; color: #666; }
    .registerUsers tbody tr:nth-child(even) { background-color: #fafafa; }
    .registerUsers tbody tr:hover { background-color: #f0f8ff; }
</style>
</head>

<body>
<jsp:include page="../common/admin_header.jsp" />

<div id="wrap">
    <aside>
        <div class="user-profile">
            <span class="user-id-text">
                <%= session.getAttribute("adminId") != null ? session.getAttribute("adminId") : "" %>님
            </span>
            <button type="button" class="btn-logout" onclick="location.href='../login/logout.jsp'">
                <i class="fas fa-power-off"></i> LOGOUT
            </button>
        </div>
        
        <ul class="side-menu">
            <li class="active" onclick="location.href='../admin_member/member_dashboard.jsp'">회원 현황</li>
            <li onclick="location.href='../admin_member/chk_members.jsp'">회원 조회</li>
            <li onclick="location.href='../admin_member/withdrawal_members.jsp'">탈퇴 관리</li>
        </ul>
    </aside>

    <div class="main-content-wrap">
        <main>
            <h1 class="page-header">회원 관리</h1>
            
            <c:catch var="error">
            <%
                MemberService is = MemberService.getInstance(); 
                WithdrawalService ws = new WithdrawalService();
            
                // 1. 통계 데이터 (숫자 표시용)
                // 아래 두 메서드는 숫자만 필요하므로 리스트 사이즈나 카운트 메서드 활용
                // *주의: searchRecentMembers는 오늘 가입한 '목록'을 가져옴
                List<MemberDTO> newMembers = is.searchRecentMembers();
                int newCount = newMembers.size();
                int withdrawCount = ws.countWithdrawalMembers();
                int totalCount = is.countAllMember();
                
                // 2. 파라미터에 따라 하단 목록 데이터 결정
                String type = request.getParameter("type");
                if(type == null) type = "new"; // 기본값: 신규 회원

                List<?> selectedList = null; // 어떤 DTO가 올지 모르므로 와일드카드 사용
                String listTitle = "";
                
                if("new".equals(type)) {
                    listTitle = "최근 가입 회원 (오늘)";
                    selectedList = newMembers; // 위에서 조회한 리스트 재사용
                } else if("withdrawn".equals(type)) {
                    listTitle = "탈퇴 회원 목록";
                    selectedList = ws.findWithdrawalMembers();
                } else { // total
                    listTitle = "전체 회원 목록 (탈퇴 제외)";
                    selectedList = is.searchAllMembers();
                }

                pageContext.setAttribute("newCount", newCount);
                pageContext.setAttribute("withdrawCount", withdrawCount);
                pageContext.setAttribute("totalCount", totalCount);
                
                pageContext.setAttribute("currentType", type);
                pageContext.setAttribute("listTitle", listTitle);
                pageContext.setAttribute("selectedList", selectedList);
            %>
            
            <%-- [회원 현황 통계 테이블] --%>
            <table class="collection-content">
                <thead>
                    <tr>
                        <th colspan="3">
                            <i class="fas fa-chart-pie" style="margin-right:8px;"></i><strong>회원 현황</strong>
                        </th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td class="manageInfo">신규 회원</td>
                        <td class="manageInfo">탈퇴 회원</td>
                        <td class="manageInfo">TOTAL</td>
                    </tr>
                    <tr>
                        <%-- 클릭 시 자기 자신(dashboard)에게 type 파라미터를 보냄 --%>
                        <td class="manageInfoDetail ${currentType == 'new' ? 'active' : ''}">
                            <a href="member_dashboard.jsp?type=new">
                                <label>${newCount}</label>
                            </a>명
                        </td>
                        <td class="manageInfoDetail ${currentType == 'withdrawn' ? 'active' : ''}">
                            <a href="member_dashboard.jsp?type=withdrawn">
                                <label>${withdrawCount}</label>
                            </a>명
                        </td>
                        <td class="manageInfoDetail ${currentType == 'total' ? 'active' : ''}">
                            <a href="member_dashboard.jsp?type=total">
                                <label>${totalCount}</label>
                            </a>명
                        </td>
                    </tr>
                </tbody>
            </table>
            </c:catch>
            
            <c:if test="${ not empty error }">
                <div style="text-align:center; padding:50px;">
                    <img src="../common/images/err_500.png" alt="Error" style="max-width:100px;">
                    <p style="color:#e74c3c; margin-top:10px;">데이터를 불러오는 중 오류가 발생했습니다.<br>(${ cnfe })</p>
                </div>
            </c:if>
            
            <br/>
            
            <%-- [하단 목록 테이블] --%>
            <h4 class="bold">
                <i class="fas fa-list-ul" style="margin-right:5px; color:#475E90;"></i>${listTitle}
            </h4>
            
            <table class="registerUsers">
                <%-- 
                   [중요] 탈퇴 회원은 DTO 구조가 다르므로(WithdrawalDTO vs MemberDTO)
                   헤더와 바디를 c:choose로 구분하여 출력해야 합니다.
                --%>
                <c:choose>
                    <%-- 1. 탈퇴 회원 목록일 때 --%>
                    <c:when test="${currentType == 'withdrawn'}">
                        <colgroup>
                            <col width="10%"> <col width="15%"> <col width="20%"> <col width="15%"> <col width="25%"> <col width="15%">
                        </colgroup>
                        <thead>
                            <tr>
                                <th>No.</th>
                                <th>탈퇴 아이디</th>
                                <th>이메일</th>
                                <th>연락처</th>
                                <th>탈퇴 사유</th>
                                <th>탈퇴일</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty selectedList}">
                                    <tr><td colspan="6" style="padding:30px;">데이터가 없습니다.</td></tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="dto" items="${selectedList}" varStatus="st">
                                        <tr>
                                            <td>${st.count}</td>
                                            <td style="font-weight:bold; color:#d9534f;">${dto.userId}</td>
                                            <td>${dto.email}</td>
                                            <td>${dto.phone}</td>
                                            <td style="text-align:left; padding-left:15px;">${dto.reason}</td>
                                            <td><fmt:formatDate value="${dto.withdrawDate}" pattern="yyyy-MM-dd"/></td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </c:when>
                    
                    <%-- 2. 신규/전체 회원 목록일 때 (MemberDTO) --%>
                    <c:otherwise>
                        <colgroup>
                            <col width="10%"> <col width="15%"> <col width="15%"> <col width="20%"> <col width="20%"> <col width="20%">
                        </colgroup>
                        <thead>
                            <tr>
                                <th>No.</th>
                                <th>가입 일시</th>
                                <th>아이디</th>
                                <th>이름</th>
                                <th>이메일</th>
                                <th>연락처</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty selectedList}">
                                    <tr><td colspan="6" style="padding:30px;">데이터가 없습니다.</td></tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="dto" items="${selectedList}" varStatus="st">
                                        <tr>
                                            <td>${st.count}</td>
                                            <td><fmt:formatDate value="${dto.joinDate}" pattern="yyyy-MM-dd"/></td>
                                            <td style="font-weight:bold; color:#337ab7;">${dto.userId}</td>
                                            <td>${dto.name}</td>
                                            <td>${dto.email}</td>
                                            <td>${dto.phone}</td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </c:otherwise>
                </c:choose>
            </table>
        </main>
    </div>
</div>
</body>
</html>