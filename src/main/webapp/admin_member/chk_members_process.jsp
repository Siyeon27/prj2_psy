<%@page import="service.MemberService"%>
<%@page import="java.util.HashMap"%>
<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page trimDirectiveWhitespaces="true" %>
<%
    // JSON 응답 설정 및 공백 제거
    out.clear(); 
    request.setCharacterEncoding("UTF-8");
    
    // 관리자 세션 체크 (없으면 빈 JSON)
    if (session.getAttribute("adminId") == null) {
        out.print("{\"memList\":[]}");
        return;
    }

    // 파라미터 받기
    String searchType = request.getParameter("searchType");
    String search = request.getParameter("search");
    String startdate = request.getParameter("startdate");
    String enddate = request.getParameter("enddate");
    String align = request.getParameter("align");
    String viewCountStr = request.getParameter("viewCount");
    String pageStr = request.getParameter("page");

    // 기본값 설정
    if(searchType == null || searchType.trim().equals("")) searchType = "total";
    if(align == null || align.trim().equals("")) align = "join_date";
    
    int viewCount = 10;
    try { if(viewCountStr != null) viewCount = Integer.parseInt(viewCountStr); } 
    catch(NumberFormatException e) { viewCount = 10; }

    int currentPage = 1;
    try { if(pageStr != null) currentPage = Integer.parseInt(pageStr); } 
    catch(NumberFormatException e) { currentPage = 1; }

    // HashMap 생성 및 데이터 입력
    HashMap<String, Object> input = new HashMap<String, Object>();
    input.put("searchType", searchType);
    input.put("search", search);
    
    // 키워드 검색 시 키-값 매핑 추가
    if(!"total".equals(searchType) && search != null){
        input.put(searchType, search); 
    }

    input.put("startdate", startdate);
    input.put("enddate", enddate);
    input.put("align", align);
    input.put("viewCount", viewCount);
    input.put("page", currentPage);
    
    // 서비스 호출
    MemberService ms = MemberService.getInstance();
    String jsonResult = "";
    
    try {
        jsonResult = ms.searchMembers(input);
    } catch(Exception e) {
        e.printStackTrace();
        jsonResult = "{\"memList\":[], \"error\":\"Server Error\"}";
    }
    
    out.print(jsonResult);
%>