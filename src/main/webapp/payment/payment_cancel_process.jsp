<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="org.json.simple.JSONObject"%>
<%@ page import="service.PaymentService"%>
<%
    // JSON 응답 준비
    JSONObject jsonResponse = new JSONObject();
    
    // 1. 로그인 체크
    String userId = (String) session.getAttribute("loginId");
    if (userId == null) {
        jsonResponse.put("success", false);
        jsonResponse.put("message", "로그인이 필요합니다.");
        out.print(jsonResponse.toString());
        return;
    }

    // 2. 파라미터 수신
    String paymentKey = request.getParameter("paymentKey");
    String orderId = request.getParameter("orderId");
    String amountStr = request.getParameter("amount"); // "10,000원" 등의 문자열일 수 있음

    try {
        if (paymentKey == null || orderId == null || amountStr == null) {
            throw new Exception("필수 파라미터가 누락되었습니다.");
        }

        // 금액 문자열에서 숫자만 추출 ("10,000원" -> 10000)
        int amount = Integer.parseInt(amountStr.replaceAll("[^0-9]", ""));
        String cancelReason = "고객 요청에 의한 환불";

        // 3. 서비스 호출 (환불 진행)
        PaymentService service = PaymentService.getInstance();
        service.cancelPayment(userId, paymentKey, cancelReason, amount, orderId);

        // 4. 성공 응답
        jsonResponse.put("success", true);
        jsonResponse.put("message", "정상적으로 환불되었습니다.");

    } catch (Exception e) {
        e.printStackTrace();
        jsonResponse.put("success", false);
        jsonResponse.put("message", "환불 실패: " + e.getMessage());
    }

    out.print(jsonResponse.toString());
%>