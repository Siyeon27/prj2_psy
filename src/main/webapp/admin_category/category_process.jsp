<%@page import="dto.CategoryDTO"%>
<%@page import="service.CategoryService"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");
    CategoryService cService = CategoryService.getInstance();
    
    String mode = request.getParameter("mode");
    String idStr = request.getParameter("categoryId");
    String name = request.getParameter("categoryName");
    
    boolean success = false;
    
    if("delete".equals(mode)) {
        success = cService.removeCategory(Integer.parseInt(idStr));
    } else {
        CategoryDTO cDTO = new CategoryDTO();
        // id가 "0"이면 신규, 아니면 수정
        cDTO.setCategoryId(Integer.parseInt(idStr == null || "0".equals(idStr) ? "0" : idStr));
        cDTO.setCategoryName(name);
        success = cService.saveCategory(cDTO);
    }
    
    if(success) {
%>
    <script>
        alert('성공적으로 반영되었습니다.');
        location.href='../admin_Image/product_category.jsp'; 
    </script>
<% } else { %>
    <script>
        alert('카테고리에 상품이 있습니다.');
        history.back();
    </script>
<% } %>