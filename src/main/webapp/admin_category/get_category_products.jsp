<%@page import="service.CategoryService"%>
<%@ page language="java" contentType="text/plain; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String catIdStr = request.getParameter("categoryId");
    if(catIdStr != null && !catIdStr.isEmpty()) {
        int categoryId = Integer.parseInt(catIdStr);
        
        CategoryService cs = CategoryService.getInstance();
        String result = cs.getProductListString(categoryId);
        
        out.print(result);
    }
%>
