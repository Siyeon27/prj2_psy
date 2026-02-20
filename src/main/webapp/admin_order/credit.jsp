<%@page import="dto.PaymentDTO"%>
<%@page import="service.PaymentService"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.util.List"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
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
<title>결제 관리</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<%-- [헤더 설정] 상단 메뉴 중 '주문 관리' 활성화 --%>
<% request.setAttribute("activeMenu", "order"); %>

<style type="text/css">
    /* ==================================================================
       [공통 레이아웃 & 사이드바 스타일] 
       ================================================================== */
    * { box-sizing: border-box; }
    body { font-family: 'Noto Sans KR', sans-serif; margin: 0; padding: 0; background-color: #F5F6F8; color: #333; font-size: 13px; }
    
    #wrap { display: flex; min-height: 100vh; padding-top: 50px; }
    
    /* 사이드바 스타일 (Left Fixed) */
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

    /* 메인 컨텐츠 래퍼 (Right Content) */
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

    /* 사이드 메뉴 (점 제거) */
    .side-menu { list-style: none; padding: 0; margin: 0; }
    .side-menu li { padding: 15px 20px; cursor: pointer; color: #444; font-size: 14px; border-left: 4px solid transparent; }
    .side-menu li:hover { background-color: #f0f8ff; }
    .side-menu li.active { background-color: #E3F2FD; color: #1E88E5; font-weight: bold; border-left: 4px solid #1E88E5; }

    /* ==================================================================
       [페이지 전용 스타일] - 크레딧/결제 관리
       ================================================================== */
    .page-header { margin-bottom: 20px; padding-bottom: 10px; border-bottom: 1px solid #eee; font-size: 24px; font-weight: bold; color: #333; }

    /* 검색 테이블 */
    .registerUsers { text-align: left; border: 1px solid #D5D5D6; width: 100%; border-collapse: collapse; margin-bottom: 30px; }
    .searchHead { 
        border-right: 1px solid #eee; 
        width: 150px; 
        background-color: #FAFAFB; 
        font-weight: 600;
        color: #555;
        text-align: center;
        padding: 10px;
        border-bottom: 1px solid #D5D5D6;
    }
    .registerUsers td { padding: 10px; border-bottom: 1px solid #D5D5D6; }

    .button{ text-align: center; border-top: 1px solid #eee; padding: 15px; }
    .button > input{ 
        background-color: #444B5A; 
        color: #FFFFFF; 
        border-radius: 4px; 
        width: 80px; 
        height: 36px; 
        border: none !important; 
        font-weight: bold;
        cursor: pointer;
        transition: background-color 0.2s;
    }
    .button > input:hover { background-color: #2c313c; }

    /* 리스트 테이블 (CreditList) */
    .creditList { 
        width: 100%; 
        border-collapse: collapse; 
        background-color: #fff;
        box-shadow: 0 0 15px rgba(0, 0, 0, 0.05);
        border-radius: 8px; 
        overflow: hidden; 
        margin-bottom: 30px;
        font-size: 13px;
    }
    .creditList thead td { 
        background-color: #F1F3F5; 
        color: #495057;
        text-align: center; 
        font-weight: 700; 
        padding: 15px 10px; 
        border-bottom: 2px solid #dee2e6;
        white-space: nowrap;
    }
    .creditList tbody tr { border-bottom: 1px solid #eee; transition: all 0.2s ease; }
    .creditList tbody tr:hover { background-color: #f8f9fa; transform: scale(1.002); }
    .creditList tbody td { text-align: center; padding: 12px 10px; color: #555; vertical-align: middle; }
    
    .creditList td a:link, .creditList td a:visited, .creditList td a:active {
        color: #444; text-decoration: none; font-weight: 500; padding: 4px 8px; border-radius: 4px; transition: background-color 0.2s;
    }
    .creditList td a:hover { color: #338fed; background-color: #e7f5ff; }

    .ff7171 { color: #ff7171; font-weight: bold; }
    input[type="text"], input[type="date"] { padding: 5px; border: 1px solid #ccc; border-radius: 3px; }
</style>

<script type="text/javascript">
$(function(){
	$("#searchWithdrawals").click(function(){
		searchWithdrawals();
	})
});

function openDetail(order_id){
	window.open("credit_detail.jsp?order_id="+order_id, "idWin",
			"width=1400,height=800,top="+(window.screenY+120)+",left="+(window.screenX+250));
}

function searchWithdrawals(){
	var data = {
		id : $("#search").val(),
		startdate : $("#startdate").val(),
		enddate : $("#enddate").val()
	};
	
	$.ajax({
		url: "credit_process.jsp",
		type: "GET",
		data: data,
		dataType: "json",
		error: function(xhr){
			alert("통신 실패");
			console.log(xhr.status);
		},
		success: function(jsonObj){
			var jsonArr = jsonObj.pdList;
			var size = jsonArr.length;
			
			$(".ff7171").text(size)
			$("#user > tbody").empty(); 
			
			if (size === 0) {
			    $("#user > tbody").append(
			        "<tr><td colspan='11' style='padding: 20px; color: #888;'>검색 결과가 없습니다.</td></tr>"
			    );
			    return;
			}
			
			var createTr="";
			$.each(jsonArr,function(ind, jsonTemp){
				createTr="<tr><td>" + (jsonTemp.approved_at || "-") + "</td><td>" 
				+ jsonTemp.order_id + "</td><td>" + jsonTemp.user_id + "</td><td>" +
				jsonTemp.user_credit + "</td><td>" + jsonTemp.name + "</td><td>" + jsonTemp.price +
				"</td><td>" + jsonTemp.payment_method + "</td><td>" + jsonTemp.total_amount + 
				"</td><td>" + jsonTemp.payment_status + "</td><td>"  + (jsonTemp.canceled_at || "-") + 
				"</td><td><a href='#' onclick=\"openDetail('" + jsonTemp.order_id + "'); return false;\">상세 관리</a></td></tr>";
				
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
                <%= session.getAttribute("adminId") != null ? session.getAttribute("adminId") : "" %>님
            </span>
            <button type="button" class="btn-logout" onclick="location.href='../login/logout.jsp'">
                <i class="fas fa-power-off"></i> LOGOUT
            </button>
        </div>
        
        <ul class="side-menu">
            <li class="active" onclick="location.href='../admin_order/credit.jsp'">크레딧 주문 조회</li>
            <li onclick="location.href='../admin_order/download.jsp'">다운로드 조회</li>
        </ul>
    </aside>

    <div class="main-content-wrap">
        <main>
            <%
                PaymentService ps = PaymentService.getInstance();
                List<PaymentDTO> pList = ps.creditOrder();
                pageContext.setAttribute("pList", pList);
            %>

            <h1 class="page-header">크레딧 주문 조회</h1>
            
            <form>
            <table class="registerUsers">
                <tr>
                    <td class="searchHead">기간</td>
                    <td>
                        <input type="date" id="startdate" value="2000-01-01"/>
                         - <input type="date" id="enddate" value="2099-12-31"/> &nbsp;
                    </td>
                </tr>
                <tr>
                    <td class="searchHead">아이디</td>
                    <td>
                        <input type="text" name="search" id="search">
                    </td>
                </tr>
                <tr>
                    <td colspan="2" class="button">
                    <input type="button" value="검색" id="searchWithdrawals" />
                    </td>
                </tr>
            </table>
            </form>
            
            <h3 style="font-size: 16px; margin-bottom: 10px; color: #444; margin-top: 40px;"><strong>검색 목록</strong></h3>
            <div style="margin-bottom: 5px;">검색건수: <label class="ff7171"><%= pList != null ? pList.size() : 0 %></label></div>
            
            <table class="creditList" id="user">
                <thead>
                    <tr>
                        <td style="width: 80px;">주문일</td>
                        <td style="width: 150px;">주문 번호</td>
                        <td style="width: 100px;">주문자</td>
                        <td style="width: 100px;">보유 크레딧</td>
                        <td style="width: 150px;">구매 상품</td>
                        <td style="width: 100px;">결제 금액</td>
                        <td style="width: 80px;">결제 수단</td>
                        <td style="width: 80px;">충전량</td>
                        <td style="width: 80px;">상태</td>
                        <td style="width: 80px;">환불일</td>
                        <td style="width: 120px;">관리</td>
                    </tr>
                </thead>
                <tbody>
                    <c:choose>
                        <c:when test="${empty pList}">
                            <tr>
                                <td colspan="11" style="text-align: center; padding: 20px; color: #888;">주문 내역이 없습니다.</td>
                            </tr>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="dto" items="${ pList }" varStatus="i">
                                <tr>
                                    <td><fmt:formatDate pattern="yyyy/MM/dd" value="${ dto.approvedAt }"/></td>
                                    <td><c:out value="${ dto.orderId }" /></td>
                                    <td><c:out value="${ dto.userId }" /></td>
                                    <td><c:out value="${ dto.user_credit }" /></td>
                                    <td><c:out value="${ dto.orderName }" /></td>
                                    <td><c:out value="${ dto.price }" /></td> 
                                    <td><c:out value="${ dto.method }" /></td>
                                    <td><c:out value="${ dto.chargedCredit }" /></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${dto.status eq 'DONE'}"><span style="color: #009879; font-weight:bold;">완료</span></c:when>
                                            <c:when test="${dto.status eq 'CANCELED'}"><span style="color: #dc3545; font-weight:bold;">취소</span></c:when>
                                            <c:otherwise>${dto.status}</c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td><fmt:formatDate pattern="yyyy/MM/dd" value="${ dto.canceledAt }"/></td>
                                    <td><a href='#' onclick="openDetail('${ dto.orderId }'); return false;">상세 관리</a></td>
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