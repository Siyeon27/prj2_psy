<%@page import="service.ImageService"%>
<%@ page language="java" contentType="text/plain; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String[] ids = request.getParameterValues("ids");
    
    ImageService is = ImageService.getInstance();
    boolean success = is.removeMultipleProducts(ids);
    
    if(success) {
        out.print("success");
    } else {
        out.print("fail");
    }
%>