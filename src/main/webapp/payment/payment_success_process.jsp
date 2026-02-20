<%@page import="org.json.simple.JSONObject"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.PaymentService" %>
<%@ page import="dto.PaymentDTO" %>
<%
    // 1. 파라미터 수신
    String paymentKey = request.getParameter("paymentKey");
    String orderId = request.getParameter("orderId");
    String amountStr = request.getParameter("amount");
    
 	// 1. 세션 체크 (로그인 시 저장한 키 이름인 "loginId" 사용)
    String userId = (String) session.getAttribute("loginId");
    
    JSONObject json = new JSONObject();

    if (userId == null) {
        json.put("success", false);
        json.put("message", "로그인이 필요한 서비스입니다.");
        out.print(json.toJSONString());
        return;
    }

    if (paymentKey == null || orderId == null || amountStr == null) {
        response.sendRedirect("payment_fail.jsp?message=잘못된 접근입니다.");
        return;
    }

    try {
        long amount = Long.parseLong(amountStr);

        // 2. Service 호출
        PaymentService service = PaymentService.getInstance();
        PaymentDTO resultDto = service.processPaymentConfirm(paymentKey, orderId, amount, userId);
        
        // 3. 결과 페이지로 데이터 전달
        request.setAttribute("orderName", resultDto.getOrderName());
        
        // ★ [핵심 수정] getAmount() -> getTotalAmount()로 변경
        request.setAttribute("amount", resultDto.getTotalAmount()); 
        
        request.setAttribute("chargedCredit", resultDto.getChargedCredit());
        request.setAttribute("method", resultDto.getMethod());
        
        // 4. 결과 페이지로 이동
        RequestDispatcher dispatcher = request.getRequestDispatcher("payment_result.jsp");
        dispatcher.forward(request, response);

    } catch (Exception e) {
        e.printStackTrace();
        String errorMsg = java.net.URLEncoder.encode(e.getMessage(), "UTF-8");
        response.sendRedirect("payment_fail.jsp?message=" + errorMsg);
    }
%>