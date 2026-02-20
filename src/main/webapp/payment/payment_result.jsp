<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.text.DecimalFormat" %>
<%
    // process 페이지에서 넘겨준 데이터 받기
    String orderName = (String) request.getAttribute("orderName");
    Integer amount = (Integer) request.getAttribute("amount");
    String method = (String) request.getAttribute("method");
    Integer chargedCredit = (Integer) request.getAttribute("chargedCredit"); // 충전된 크레딧

    // 직접 접근 등 데이터가 없으면 메인으로 튕겨내기
    if (orderName == null || amount == null) {
        response.sendRedirect("payment.jsp");
        return;
    }

    DecimalFormat df = new DecimalFormat("#,###");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>결제 완료 - Crepic</title>
    <link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style type="text/css">
        body { margin: 0; padding: 0; background-color: #f5f6f7; }
        #wrap { display: flex; flex-direction: column; min-height: 100vh; }
        .main-wrapper { display: flex; width: 100%; min-height: calc(100vh - 200px); border-top: 1px solid #eee; }
        .content-body { flex-grow: 1; padding: 40px; display: flex; flex-direction: column; align-items: center; justify-content: center; }
        
        /* 완료 박스 스타일 */
        .result-container { 
            width: 100%; max-width: 600px; 
            background: #fff; border-radius: 12px; 
            box-shadow: 0 4px 12px rgba(0,0,0,0.05); 
            padding: 50px 40px; text-align: center; border: 1px solid #eee;
        }

        .success-icon { font-size: 60px; color: #3b82f6; margin-bottom: 20px; }
        .result-title { font-size: 24px; font-weight: bold; color: #333; margin-bottom: 10px; }
        .result-desc { font-size: 15px; color: #666; margin-bottom: 40px; }

        /* 결제 정보 테이블 */
        .info-table { width: 100%; margin-bottom: 40px; border-top: 2px solid #333; border-bottom: 1px solid #eee; }
        .info-table th, .info-table td { padding: 15px; font-size: 15px; border-bottom: 1px solid #f0f0f0; }
        .info-table th { text-align: left; color: #555; font-weight: normal; width: 120px; background-color: #f9f9f9; }
        .info-table td { text-align: right; color: #333; font-weight: 500; }
        .highlight-text { color: #3b82f6; font-weight: bold; }

        /* 버튼 영역 */
        .btn-area { display: flex; gap: 10px; justify-content: center; }
        .btn-home { background: #fff; border: 1px solid #ddd; color: #333; padding: 12px 30px; border-radius: 4px; text-decoration: none; font-weight: 500; transition: all 0.2s; }
        .btn-history { background: #3b82f6; border: 1px solid #3b82f6; color: #fff; padding: 12px 30px; border-radius: 4px; text-decoration: none; font-weight: 500; transition: all 0.2s; }
        
        .btn-home:hover { background: #f5f5f5; color: #333; }
        .btn-history:hover { background: #2563eb; color: #fff; }
    </style>
</head>
<body>

<div id="wrap">
    <jsp:include page="../common/header.jsp"/>
    
    <div class="main-wrapper">
        <jsp:include page="../common/sidebar.jsp">
            <jsp:param name="activeMenu" value="payment"/>
        </jsp:include>

        <main class="content-body">
            <div class="result-container">
                <i class="fa-regular fa-circle-check success-icon"></i>
                <h2 class="result-title">결제가 정상적으로 완료되었습니다</h2>
                <p class="result-desc">크레딧 충전이 완료되었습니다.<br>지금 바로 서비스를 이용해보세요.</p>

                <table class="info-table">
                    <tr>
                        <th>주문 상품</th>
                        <td><%= orderName %></td>
                    </tr>
                    <tr>
                        <th>결제 금액</th>
                        <td><%= df.format(amount) %>원</td>
                    </tr>
                    <tr>
                        <th>결제 수단</th>
                        <td><%= method != null ? method : "카드" %></td>
                    </tr>
                    <tr>
                        <th>충전된 크레딧</th>
                        <td class="highlight-text">+<%= df.format(chargedCredit) %> C</td>
                    </tr>
                </table>

                <div class="btn-area">
                    <a href="payment.jsp" class="btn-home">추가 충전</a>
                    <a href="payment_history.jsp" class="btn-history">결제 내역 보기</a>
                </div>
            </div>
            <jsp:include page="/common/chat.jsp" />
        </main>
    </div>

    <jsp:include page="../common/footer.jsp"/>
</div>

</body>
</html>