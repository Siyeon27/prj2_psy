<%@page import="dto.ImageDTO"%>
<%@page import="service.ImageService"%>
<%@page import="org.json.simple.JSONObject"%>
<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true"%>
	
<%
    String title = request.getParameter("title");
    ImageService is = ImageService.getInstance();
    ImageDTO iDTO = is.getProductDetail(title);

    JSONObject json = new JSONObject();
    
    // 1. iDTO 자체가 null인지 체크 (상품 자체가 조회되지 않음)
    if (iDTO != null) {
        json.put("result", "success");
        json.put("image_ID", iDTO.getImageId());
        json.put("title", iDTO.getTitle());
        json.put("price", iDTO.getPrice());
        json.put("extension", iDTO.getExtension());
        json.put("category_ID", iDTO.getCategoryId());
        json.put("displayStatus", iDTO.getOnSale());
        
        // 2. 경로 데이터가 null일 경우를 대비해 빈 문자열 처리
        json.put("thumb_path", iDTO.getThumbnailUrl() != null ? iDTO.getThumbnailUrl() : "");
        json.put("main_path", iDTO.getFileUrl() != null ? iDTO.getFileUrl() : "");
        
        json.put("keyword", iDTO.getKeywords() != null ? iDTO.getKeywords() : "");
        json.put("summary", iDTO.getSummary() != null ? iDTO.getSummary() : "");
        
        // 디버깅용 로그 (iDTO가 null이 아닐 때만 실행)
        System.out.println("조회 성공 - 메인 이미지 DB값: " + iDTO.getFileUrl());
        
    } else {
        // 상품을 찾지 못한 경우
        json.put("result", "fail");
        System.out.println("조회 실패 - '" + title + "' 에 해당하는 상품이 없습니다.");
    }

    out.print(json.toJSONString());
    out.flush();
%>