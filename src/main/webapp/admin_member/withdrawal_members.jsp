<%@page import="dto.WithdrawalDTO"%>
<%@page import="service.WithdrawalService"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.List"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="ko" class="support_mobile">
<head>
<meta charset="utf-8">
<meta name="viewport" content="initial-scale=1.0">
<title>탈퇴 관리</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">

<%-- [헤더 설정] 상단 메뉴 중 '회원 관리' 활성화 --%>
<% request.setAttribute("activeMenu", "member"); %>

<style type="text/css">
    /* 스타일은 기존과 동일하므로 생략하지 않고 그대로 유지 */
    * { box-sizing: border-box; }
    body { font-family: 'Noto Sans KR', sans-serif; margin: 0; padding: 0; background-color: #F5F6F8; color: #333; font-size: 13px; }
    #wrap { display: flex; min-height: 100vh; padding-top: 50px; }
    aside { width: 240px; background: #fff; border-right: 1px solid #eee; display: flex; flex-direction: column; position: fixed; top: 50px; bottom: 0; left: 0; z-index: 100; overflow-y: auto; }
    .main-content-wrap { flex: 1; margin-left: 240px; display: flex; flex-direction: column; min-width: 0; }
    main { flex: 1; padding: 30px; background-color: #fff; }
    .user-profile { margin: 20px; padding: 25px 20px; background-color: #fff; border: 1px solid #eee; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.03); color: #555; text-align: center; display: flex; flex-direction: column; align-items: center; gap: 15px; }
    .user-id-text { font-weight: 700; font-size: 16px; color: #333; display: block; }
    .btn-logout { background: #fff; border: 1px solid #e0e0e0; padding: 8px 20px; font-size: 12px; font-weight: 600; color: #666; cursor: pointer; border-radius: 50px; transition: all 0.3s cubic-bezier(0.25, 0.8, 0.25, 1); display: inline-flex; align-items: center; gap: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.05); }
    .btn-logout:hover { background: linear-gradient(135deg, #ff6b6b 0%, #ff4757 100%); color: #fff; border-color: transparent; transform: translateY(-2px); box-shadow: 0 4px 12px rgba(255, 71, 87, 0.3); }
    .btn-logout i { font-size: 11px; transition: transform 0.3s; }
    .btn-logout:hover i { transform: rotate(90deg); }
    .side-menu { list-style: none; padding: 0; margin: 0; }
    .side-menu li { padding: 15px 20px; cursor: pointer; color: #444; font-size: 14px; border-left: 4px solid transparent; }
    .side-menu li:hover { background-color: #f0f8ff; }
    .side-menu li.active { background-color: #E3F2FD; color: #1E88E5; font-weight: bold; border-left: 4px solid #1E88E5; }
    .page-header { margin-bottom: 20px; padding-bottom: 10px; border-bottom: 1px solid #eee; font-size: 24px; font-weight: bold; color: #333; }
    .search-table { width: 100%; border-collapse: collapse; margin-bottom: 30px; border: 1px solid #D5D5D6; }
    .searchHead { background-color: #FCFCFD; width: 150px; font-weight: bold; border-right: 1px solid #D5D5D6; border-bottom: 1px solid #D5D5D6; padding: 10px; text-align: center; }
    .search-table td { padding: 10px; border-bottom: 1px solid #D5D5D6; }
    .withdrawalList { width: 100%; border-collapse: collapse; border: 1px solid #D5D5D6; margin-top: 10px; }
    .withdrawalList thead td { background-color: #F8F9F9; font-weight: bold; padding: 12px; border: 1px solid #D5D5D6; text-align: center; }
    .withdrawalList tbody td { padding: 10px; border: 1px solid #D5D5D6; text-align: center; }
    .withdrawalList tbody tr:hover { background-color: #f0f8ff; }
    .button { text-align: center; background-color: #fff; }
    .button > input { background-color: #444B5A; color: #FFFFFF; border-radius: 5px; width: 80px; height: 36px; border: none; cursor: pointer; transition: background 0.3s; }
    .button > input:hover { background-color: #333; }
    .ff7171 { color: #ff7171; font-weight: bold; }
    input[type="text"], input[type="date"] { padding: 5px; border: 1px solid #ccc; border-radius: 3px; }
</style>

<script type="text/javascript" src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script type="text/javascript">
$(function(){
    $("#searchWithdrawals").click(function(){ searchWithdrawals(); })
});

function searchWithdrawals(){
    // [수정] 변수명 매핑 문제 해결
    var data = {
        user_id : $("#search").val(),  // 기존 'id' -> 'user_id' 로 변경 (Service와 일치)
        startdate : $("#startdate").val(),
        enddate : $("#enddate").val()
    };
    
    $.ajax({
        url: "withdrawal_members_process.jsp", 
        type: "GET", 
        data: data, 
        dataType: "json",
        error: function(xhr){ 
            alert("통신 실패"); 
            console.log(xhr.status); 
        },
        success: function(jsonObj){
            var jsonArr = jsonObj.wdList;
            var size = jsonArr.length;
            $(".ff7171").text(size); 
            $("#user > tbody").empty();
            
            if (size === 0) {
                $("#user > tbody").append("<tr><td colspan='7'>검색 결과가 없습니다.</td></tr>");
                return;
            }
            
            var createTr="";
            $.each(jsonArr, function(ind, jsonTemp){
                var wDate = jsonTemp.withdrawal_date;
                var uId = jsonTemp.user_id;
                var uName = jsonTemp.name || "";
                var uPhone = jsonTemp.phone || "";
                var uEmail = jsonTemp.email || "";
                var uReason = jsonTemp.reason || "";
                
                createTr = "<tr>" +
                    "<td>" + (ind + 1) + "</td>" +
                    "<td>" + wDate + "</td>" +
                    "<td>" + uId + "</td>" +
                    "<td>" + uName + "</td>" +
                    "<td>" + uPhone + "</td>" +
                    "<td>" + uEmail + "</td>" +
                    "<td>" + uReason + "</td>" +
                    "</tr>";
                    
                $("#user > tbody:last").append(createTr);
            });
        }
    });
}
</script>
</head>

<body>
<jsp:include page="../common/admin_header.jsp" />

<div id="wrap">
    <aside>
        <div class="user-profile">
            <span class="user-id-text">
                <%= session.getAttribute("adminId") != null ? session.getAttribute("adminId") : "Guest" %>님
            </span>
            <button type="button" class="btn-logout" onclick="location.href='../login/logout.jsp'">
                <i class="fas fa-power-off"></i> LOGOUT
            </button>
        </div>
        
        <ul class="side-menu">
            <li onclick="location.href='../admin_member/member_dashboard.jsp'">회원 현황</li>
            <li onclick="location.href='../admin_member/chk_members.jsp'">회원 조회</li>
            <li class="active" onclick="location.href='../admin_member/withdrawal_members.jsp'">탈퇴 관리</li>
        </ul>
    </aside>

    <div class="main-content-wrap">
        <main>
            <% 
            WithdrawalService ws = new WithdrawalService();
            List<WithdrawalDTO> wList = ws.findWithdrawalMembers();
            pageContext.setAttribute("wList", wList);
            %>
            
            <h1 class="page-header">탈퇴 관리</h1>
            <h3 style="font-size: 16px; margin-bottom: 10px; color: #444;"><strong>회원탈퇴 검색</strong></h3>
            
            <form>
            <table class="search-table">
                <tr>
                    <td class="searchHead">아이디</td>
                    <td><input type="text" name="search" id="search" style="width: 200px;"></td>
                </tr>
                <tr>
                    <td class="searchHead">기간</td>
                    <td><input type="date" id="startdate" value="2000-01-01"/> ~ <input type="date" id="enddate" value="2099-12-31"/></td>
                </tr>
                <tr>
                    <td colspan="2" class="button"><input type="button" value="검색" id="searchWithdrawals" /></td>
                </tr>
            </table>
            </form>
            
            <h3 style="font-size: 16px; margin-bottom: 10px; color: #444; margin-top: 40px;"><strong>검색 목록</strong></h3>
            <div style="margin-bottom: 5px;">검색회원: <label class="ff7171"><%= wList.size() %></label>명</div>
            
            <table class="withdrawalList" id="user">
                <thead>
                    <tr>
                        <td style="width: 60px;">No.</td>
                        <td style="width: 150px;">탈퇴일자</td>
                        <td style="width: 150px;">아이디</td>
                        <td style="width: 120px;">이름</td> 
                        <td style="width: 180px;">전화</td>
                        <td style="width: 200px;">메일</td>
                        <td style="width: auto;">사유</td>
                    </tr>
                </thead>
                <tbody>
                <c:choose>
                    <c:when test="${empty wList}">
                        <tr><td colspan="7">검색 결과가 없습니다.</td></tr>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="item" items="${ wList }" varStatus="i">
                            <tr>
                                <td><c:out value="${ i.index + 1 }" /></td>
                                <td><fmt:formatDate pattern="yyyy/MM/dd" value="${ item.withdrawDate }"/></td>
                                <td><c:out value="${ item.userId }" /></td>
                                <td><c:out value="${ item.name }" /></td> 
                                <td><c:out value="${ item.phone }" /></td>
                                <td><c:out value="${ item.email }" /></td>
                                <td><c:out value="${ item.reason }" /></td>
                            </tr>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
                </tbody>
            </table>
        </main>
    </div>
</div>
</body>
</html>