<%@page import="org.json.simple.JSONObject"%>
<%@page import="service.JoinService"%>
<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // 1. 검사할 타입(id, email, phone)과 값(value)을 받습니다.
    String type = request.getParameter("type");
    String value = request.getParameter("value");
    
    JoinService service = new JoinService();
    boolean isDuplicate = false;
    
    // 2. 타입에 따라 다른 메서드를 호출합니다.
    if("id".equals(type)) {
        isDuplicate = service.checkIdDuplicate(value);
    } else if("email".equals(type)) {
        isDuplicate = service.checkEmailDuplicate(value);
    } else if("phone".equals(type)) {
        isDuplicate = service.checkPhoneDuplicate(value);
    }
    
    // 3. 결과 JSON 생성
    JSONObject json = new JSONObject();
    
    if(value == null || value.trim().equals("")) {
         json.put("result", "empty");
    } else if(isDuplicate) {
        json.put("result", "fail"); // 중복됨
    } else {
        json.put("result", "ok");   // 사용가능
    }
    
    out.print(json.toString());
%>