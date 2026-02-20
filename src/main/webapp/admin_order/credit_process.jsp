<%@page import="service.PaymentService"%>
<%@page import="java.util.HashMap"%>
<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%>



<%
    // 1. 요청 인코딩 설정
    request.setCharacterEncoding("UTF-8");

    // 2. 검색 조건 파싱
    HashMap<String, Object> input = new HashMap<String, Object>();
    
    // 아이디 검색
    String word = request.getParameter("id");
    if(word != null && !word.trim().isEmpty()){
        input.put("user_id", word);
    }

    // 기간 검색
    String startdateStr = request.getParameter("startdate");
    String enddateStr = request.getParameter("enddate");
    
    if(startdateStr != null && enddateStr != null){
        input.put("startdate", startdateStr);
        input.put("enddate", enddateStr);
    }
    
    // 3. Service 호출 (싱글톤 패턴 적용)
    PaymentService ps = PaymentService.getInstance();
    
    // 4. 결과 반환 (JSON String)
    // Service 내부에서 PaymentDAO를 통해 조회 후, JSON 형태로 변환하여 반환합니다.
    // (PaymentService.java의 creditOrderSearched 메서드 로직에 따름)
    out.print(ps.creditOrderSearched(input));
%>