<%@page import="service.ImageService"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page trimDirectiveWhitespaces="true" %> <%-- 응답에서 공백/줄바꿈 제거 --%>

<%
    String productName = request.getParameter("productName");
    String result = "not_exists";

    if (productName != null && !productName.trim().isEmpty()) {
        ImageService is = ImageService.getInstance();
        boolean exists = is.checkDuplicateName(productName.trim());
        
        if (exists) {
            result = "exists";
        }
    }
    out.print(result); // 오직 "exists" 또는 "not_exists"만 출력되도록 함
%>