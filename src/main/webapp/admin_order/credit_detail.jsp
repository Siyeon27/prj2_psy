<%@page import="dto.MemberDTO"%>
<%@page import="service.MemberService"%>
<%@page import="dto.PaymentDTO"%>
<%@page import="service.PaymentService"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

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
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<head>
<meta charset="utf-8">
<meta http-equiv="X-UA-Compatible" content="IE=edge">
<meta name="viewport" content="initial-scale=1.0">

<link href="https://www.crowdpic.net/boot/bootstrap/css/bootstrap.min.css" rel="stylesheet">
<link href="https://www.crowdpic.net/css/creative.css?1111" rel="stylesheet">

<title>결제 관리 상세</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">

<style type="text/css">
/* 전체 컨테이너 */
.guide-section {
    background: #fff;
    padding: 24px;
    border-radius: 12px;
}

/* 섹션 카드 */
.section-box {
    border: 1px solid #e5e7eb;
    border-radius: 10px;
    padding: 20px;
    margin-bottom: 24px;
}

/* 섹션 제목 */
.section-box h3 {
    font-size: 16px;
    font-weight: 600;
    margin-bottom: 16px;
}

/* 테이블 기본 */
.section-box table {
    width: 100%;
    border-collapse: collapse;
    font-size: 14px;
}

.section-box td {
    padding: 10px 12px;
    border-bottom: 1px solid #f1f3f5;
    color: #333;
}

/* 좌측 라벨 */
.section-box td:nth-child(odd) {
    color: #666;
    width: 20%;
    background-color: #fafafa; /* 라벨 배경 추가로 가독성 향상 */
}

/* 금액 강조 */
.amount {
    font-weight: 600;
    color: #14b8a6;
}

/* 주문 요약 테이블 헤더 */
.summary-table thead td {
    font-weight: 600;
    background: #fafafa;
    border-bottom: 1px solid #e5e7eb;
    text-align: center;
}
.summary-table tbody td {
    text-align: center;
}

/* 취소 버튼 영역 */
.cancel-wrap {
    display: flex;
    justify-content: flex-end;
    margin-top: 20px;
}

.btn-cancel {
    background: #fff;
    color: #ef4444;
    border: 1px solid #ef4444;
    padding: 8px 16px;
    border-radius: 6px;
    font-size: 14px;
    cursor: pointer;
}

.btn-cancel:hover {
    background: #ef4444;
    color: #fff;
}

.canceled-text {
    color: #999;
    font-size: 14px;
    text-align: right;
}
</style>

<script type="text/javascript">
function cancelOrder(orderId){
    if(confirm("정말 취소하시겠습니까?")){
         $.ajax({
                url: "credit_cancel_process.jsp",
                type: "POST",
                data: { orderId: orderId },
                success: function(result){
                     alert("환불 완료!");
                     if(opener) opener.location.reload(); 
                     location.reload(); 
                },
                error: function(xhr, status, error){
                    alert("환불 실패. 관리자에게 문의해주세요.\n(" + xhr.status + " " + error + ")");
                }
            });
    }
}
</script>
</head>

<body>
<div id="wrap">
<div class="container main">
    
    <div id="static-content" class="col-md-9" style="width:100%; max-width:800px; margin:0 auto;">
    <div class="guide-section">
    <h1 id="par-1" class="page-header" style="margin-top:0;">주문 상세 정보</h1>
    <%
        String order_id = request.getParameter("order_id");
        
        PaymentService ps = PaymentService.getInstance();
        MemberService is = MemberService.getInstance();
        
        PaymentDTO pDTO = ps.creditOrderDetail(order_id);
        
        if(pDTO == null) {
    %>
        <script>alert("존재하지 않는 주문입니다."); self.close();</script>
    <%
            return;
        }
        
        MemberDTO mDTO = is.searchOneMember(pDTO.getUserId());
        
        if(mDTO == null) {
             mDTO = new MemberDTO(); 
             mDTO.setName("(알수없음)");
             mDTO.setUserId("unknown");
             mDTO.setPhone("-");
             mDTO.setEmail("-");
        }
    %>
    
    <div class="section-box">
        <h3>주문자 정보</h3>
        <table>
            <tr>
                <td>주문자명</td>
                <td><%= mDTO.getName() %></td>
                <td>아이디</td>
                <td><%= mDTO.getUserId() %></td>
            </tr>
            <tr>
                <td>휴대폰</td>
                <td><%= mDTO.getPhone() == null ? "-" : mDTO.getPhone() %></td>
                <td>이메일</td>
                <td><%= mDTO.getEmail() == null ? "-" : mDTO.getEmail() %></td>
            </tr>
        </table>
    </div>

    <div class="section-box">
        <h3>주문 요약 및 기본 정보</h3>
        <table class="summary-table">
            <thead>
                <tr>
                    <td>주문번호</td>
                    <td>주문상품명</td>
                    <td>크레딧 수량</td>
                    <td>실 결제금액</td>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td><%= pDTO.getOrderId() %></td>
                    <td><%= pDTO.getOrderName() %></td>
                    <td><%= pDTO.getChargedCredit() %> C</td>
                    <td class="amount"><%= pDTO.getTotalAmount() %>원</td>
                </tr>
            </tbody>
        </table>
    </div>
    
    <div class="section-box">
        <h3>결제 정보</h3>
        <table>
            <tr>
                <td>결제 방법</td>
                <td><%= pDTO.getMethod() == null ? "-" : pDTO.getMethod() %></td>
                <td>결제자</td>
                <td><%= mDTO.getName() %></td>
            </tr>
            <tr>
                <td>결제 확인일</td>
                <td><%= pDTO.getApprovedAt() == null ? "-" : pDTO.getApprovedAt() %></td>
                <td>결제 금액</td>
                <td class="amount"><%= pDTO.getTotalAmount() %>원</td>
            </tr>
        </table>
    </div>
    
    <div class="cancel-wrap">
        <%
        boolean flag = pDTO.getCanceledAt() == null && pDTO.getApprovedAt() != null;
        if(flag){
        %>
        <button class="btn-cancel" onclick="cancelOrder('<%= pDTO.getOrderId() %>')">
            결제 취소
        </button>
        <% } else { %>
        <span class="canceled-text">
            <% if(pDTO.getCanceledAt() != null) { %>
                이미 취소된 주문입니다 (<%= pDTO.getCanceledAt() %>)
            <% } else { %>
                취소할 수 없는 상태입니다
            <% } %>
        </span>
        <% } %>
    </div>
    
    </div> </div> </div> </div> </body>
</html>