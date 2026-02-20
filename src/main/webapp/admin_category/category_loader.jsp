<%@page import="dto.CategoryDTO"%>
<%@page import="dao.CategoryDAO"%>
<%@page import="java.util.List"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (request.getAttribute("categoryList") == null) {
        CategoryDAO loaderDAO = CategoryDAO.getInstance();
        List<CategoryDTO> categoryList = loaderDAO.selectCategoryList();
        request.setAttribute("categoryList", categoryList);
    }
%>