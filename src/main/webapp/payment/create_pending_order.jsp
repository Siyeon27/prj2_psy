<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.PaymentService" %>
<%@ page import="org.json.simple.JSONObject" %>
<%
    request.setCharacterEncoding("UTF-8");
    response.setContentType("application/json; charset=UTF-8");
    
    String userId = (String) session.getAttribute("loginId");
    if (userId == null) {
        JSONObject error = new JSONObject();
        error.put("success", false);
        error.put("message", "로그인이 필요합니다.");
        out.print(error.toJSONString());
        return;
    }
    
    try {
        int productId = Integer.parseInt(request.getParameter("productId"));
        String orderName = request.getParameter("orderName");
        int amount = Integer.parseInt(request.getParameter("amount"));
        
        PaymentService service = PaymentService.getInstance();
        String orderId = service.createPendingOrder(userId, productId, orderName, amount);
        
        JSONObject result = new JSONObject();
        result.put("success", true);
        result.put("orderId", orderId);
        out.print(result.toJSONString());
        
    } catch (Exception e) {
        JSONObject error = new JSONObject();
        error.put("success", false);
        error.put("message", e.getMessage());
        out.print(error.toJSONString());
    }
%>