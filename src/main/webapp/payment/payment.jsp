<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="service.PaymentService" %> <%@ page import="dto.CreditProductDTO" %>
<% request.setCharacterEncoding("UTF-8"); %>
<%
	//[로그인 체크]
	// 1. 세션에서 아이디 가져오기
	String userId = (String) session.getAttribute("loginId");
	
	// 2. 로그인되어 있지 않다면 로그인 페이지로 이동
	if (userId == null) {
	    // alert을 띄우고 이동하려면 아래 방식 사용, 바로 이동하려면 response.sendRedirect 사용
	    out.println("<script>");
	    out.println("alert('로그인이 필요한 서비스입니다.');");
	    out.println("location.href='" + request.getContextPath() + "/login/login.jsp';"); // 로그인 페이지 경로 확인 필요
	    out.println("</script>");
	    return; // 중요: 아래 코드가 실행되지 않도록 여기서 멈춤
	}

    // [Service 연동] PaymentService를 통해 상품 목록 가져오기
    PaymentService payService = PaymentService.getInstance();
    List<CreditProductDTO> productList = payService.getCreditProductList();

    // 숫자 포맷터
    DecimalFormat df = new DecimalFormat("#,###");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>크레딧 충전 - Crepic</title>
    <link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://js.tosspayments.com/v2/standard"></script>

    <style type="text/css">
        /* 스타일은 기존과 동일하므로 생략하거나 그대로 유지 */
        body { margin: 0; padding: 0; background-color: #f5f6f7; }
        #wrap { display: flex; flex-direction: column; min-height: 100vh; }
        .main-wrapper { display: flex; width: 100%; min-height: calc(100vh - 200px); border-top: 1px solid #eee; }
        .content-body { flex-grow: 1; background: #f5f6f7; padding: 40px; display: flex; justify-content: center; align-items: flex-start; }
        .payment-container { width: 100%; max-width: 700px; }
        .page-title { text-align: center; font-size: 28px; color: #444; margin-bottom: 40px; font-weight: 300; }
        .section-title { font-size: 18px; color: #666; margin-bottom: 15px; font-weight: 500; }
        
        .product-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 15px; margin-bottom: 30px; }
        .product-item { position: relative; background: #fff; border: 1px solid #e0e0e0; padding: 30px 20px; text-align: center; cursor: pointer; transition: all 0.2s; border-radius: 4px; }
        .product-item:hover { border-color: #3b82f6; transform: translateY(-2px); }
        .product-item.selected { border: 2px solid #3b82f6; background-color: #fff; box-shadow: 0 4px 12px rgba(59, 130, 246, 0.1); }
        .radio-custom { position: absolute; top: 15px; left: 15px; width: 18px; height: 18px; border: 2px solid #ddd; border-radius: 50%; }
        .product-item.selected .radio-custom { border-color: #3b82f6; }
        .product-item.selected .radio-custom::after { content: ''; position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); width: 8px; height: 8px; background-color: #3b82f6; border-radius: 50%; }
        
        .price-text { font-size: 16px; font-weight: bold; color: #555; margin-bottom: 5px; }
        .credit-text { font-size: 16px; font-weight: bold; color: #3b82f6; margin: 0; }
        .bonus-text { font-size: 12px; color: #888; margin-top: 5px; }

        .payment-summary { background-color: #fff; padding: 25px 30px; margin-top: 30px; border-radius: 8px; border: 1px solid #e0e0e0; }
        .summary-row { display: flex; justify-content: space-between; align-items: center; margin-bottom: 15px; font-size: 16px; color: #666; }
        .summary-row.total { margin-top: 15px; margin-bottom: 0; padding-top: 15px; border-top: 1px solid #ddd; font-size: 18px; color: #333; font-weight: bold; }
        .summary-value.highlight { color: #3b82f6; font-size: 20px; font-weight: bold; }

        .btn-payment-action { display: block; width: 100%; max-width: 300px; margin: 40px auto 0; background-color: #3b82f6; color: #fff; border: none; padding: 15px; font-size: 18px; font-weight: bold; border-radius: 4px; transition: all 0.3s; }
        .btn-payment-action:hover { background-color: #2563eb; }
        .btn-payment-action:disabled { background-color: #ccc; cursor: not-allowed; }
        .product-item input[type="radio"] { display: none; }
    </style>
    
    <script>
        const clientKey = "test_ck_DnyRpQWGrNWPOA5jPEjB8Kwv1M9E";
        const customerKey = "<%= userId %>";
        
        $(document).ready(function() {
            // SDK 초기화
            let tossPayments, payment;
            try {
                tossPayments = TossPayments(clientKey);
                payment = tossPayments.payment({ customerKey });
            } catch (error) {
                console.error("SDK 초기화 실패:", error);
                alert("결제 시스템 초기화에 실패했습니다.");
                return;
            }

            function updateDisplayAmounts(element) {
                const price = $(element).attr('data-price');
                const credit = $(element).attr('data-credit');
                if (!price || !credit) return;
                
                $('#display-credit-amount').text(parseInt(credit).toLocaleString('ko-KR') + ' C');
                $('#display-payment-amount').text(parseInt(price).toLocaleString('ko-KR') + '원');
            }

            // 첫 번째 아이템 자동 선택
            const firstItem = $('.product-item').first();
            if (firstItem.length > 0) {
                firstItem.addClass('selected').find('input').prop('checked', true);
                updateDisplayAmounts(firstItem);
            }
            
            // 상품 클릭 이벤트
            $('.product-item').on('click', function() {
                $('.product-item').removeClass('selected');
                $(this).addClass('selected').find('input').prop('checked', true);
                updateDisplayAmounts(this);
            });

            // 결제하기 버튼 클릭
            $('#payment-button').on('click', async function() {
                const $btn = $(this);
                const selected = $('.product-item.selected');
                
                if (selected.length === 0) {
                    alert("상품을 선택해주세요.");
                    return;
                }
                
                $btn.prop('disabled', true).text('처리 중...');
                
                const amount = parseInt(selected.attr('data-price'));
                const productId = parseInt(selected.find('input').val());
                const orderName = selected.attr('data-name');
                
                try {
                    // 1. 주문 생성
                    const response = await $.ajax({
                        url: '<%= request.getContextPath() %>/payment/create_pending_order.jsp',
                        method: 'POST',
                        dataType: 'json',
                        data: {
                            productId: productId,
                            orderName: orderName,
                            amount: amount
                        },
                        timeout: 10000
                    });
                    
                    if (!response || !response.success || !response.orderId) {
                        throw new Error(response.message || "주문 생성에 실패했습니다.");
                    }
                    
                    const orderId = response.orderId;
                    
                    // 2. 결제 요청
                    await payment.requestPayment({
                        method: "CARD",
                        amount: {
                            currency: "KRW",
                            value: amount
                        },
                        orderId: orderId,
                        orderName: orderName,
                        successUrl: window.location.origin + "<%= request.getContextPath() %>/payment/payment_success_process.jsp",
                        failUrl: window.location.origin + "<%= request.getContextPath() %>/payment/payment_fail.jsp",
                        customerEmail: "<%= session.getAttribute("userEmail") %>",
                        customerName: "<%= session.getAttribute("userName") %>"
                    });
                } catch (error) {
                    console.error("결제 에러:", error);
                    let errorMessage = "결제 처리 중 오류가 발생했습니다.";
                    if (error.message) errorMessage += "\n" + error.message;
                    
                    alert(errorMessage);
                    $btn.prop('disabled', false).text('결제하기');
                }
            });
        });
    </script>
</head>
<body>

<div id="wrap">
    <jsp:include page="../common/header.jsp"/>
    
    <div class="main-wrapper">
        <jsp:include page="../common/sidebar.jsp">
            <jsp:param name="activeMenu" value="payment"/>
        </jsp:include>

        <main class="content-body">
            <div class="payment-container">
                <h2 class="page-title">결제하실 서비스 상품을 선택해주세요</h2>
            
                <h3 class="section-title">상품 선택</h3>
                
                <div class="product-grid">
                <% 
                    if (productList.isEmpty()) { 
                %>
                    <div style="grid-column: span 3; text-align: center; padding: 40px; color: #999;">
                        판매 중인 상품이 없습니다.
                    </div>
                <% 
                    } else {
                        for (CreditProductDTO dto : productList) {
                            int bonus = dto.getAmount() - dto.getPrice();
                %>
                    <div class="product-item" 
                         data-price="<%= dto.getPrice() %>" 
                         data-credit="<%= dto.getAmount() %>" 
                         data-name="<%= dto.getName() %>">
                        
                        <div class="radio-custom"></div>
                        <input type="radio" name="product-select" value="<%= dto.getProductId() %>">
                        
                        <div class="price-text">￦<%= df.format(dto.getPrice()) %> 결제</div>
                        <div class="credit-text"><%= df.format(dto.getAmount()) %> C 충전</div>
                        
                        <% if (bonus > 0) { %>
                            <div class="bonus-text">(+<%= df.format(bonus) %> C 보너스)</div>
                        <% } %>
                    </div>
                <% 
                        }
                    } 
                %>
                </div>

                <div class="payment-summary">
                    <div class="summary-row">
                        <span>충전되는 금액</span>
                        <span id="display-credit-amount" class="summary-value">0 C</span>
                    </div>
                    <div class="summary-row total">
                        <span>최종 결제 금액</span>
                        <span id="display-payment-amount" class="summary-value highlight">0원</span>
                    </div>
                </div>

                <button id="payment-button" class="btn-payment-action">결제하기</button>
            </div>
            <jsp:include page="/common/chat.jsp" />
        </main>
    </div>

    <jsp:include page="../common/footer.jsp"/>
</div>

</body>
</html>