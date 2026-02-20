<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="service.ImageService, dto.ImageDTO, java.util.List" %>

<%
    String ctx = request.getContextPath();
    // 1. 프론트엔드(JS)에서 보낸 시작번호와 끝번호를 받기
    int start = Integer.parseInt(request.getParameter("start"));
    int end = Integer.parseInt(request.getParameter("end"));
    String keyword = request.getParameter("keyword");
    String categoryParam = request.getParameter("category");
    int categoryId = (categoryParam != null && !categoryParam.isEmpty()) ? Integer.parseInt(categoryParam) : 0;
    
    // 2. 서비스에 데이터 요청
    ImageService service = ImageService.getInstance();
    List<ImageDTO> moreList = service.getMoreImages(keyword, categoryId, start, end);
    
    // 3. 리스트를 pageContext에 담아서 아래 JSTL이 쓰게 해줍니다.
    pageContext.setAttribute("moreList", moreList);
%>

<%-- 4. 가져온 데이터 뿌리기. --%>
<c:forEach var="image" items="${moreList}">
    <div class="img-item">
        <a href="<%=ctx%>/userImage/ImageDetail.jsp?id=${image.imageId}">
            <img src="<%=ctx%>${image.thumbnailUrl}" alt="${image.title}">
            
            <div class="overlay">
                <p>${image.title}</p>
            </div>
        </a>
    </div>
</c:forEach>