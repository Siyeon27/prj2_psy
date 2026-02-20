<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="service.ImageService"%>
<%@ page import="dto.ImageDTO"%>
<%@ page import=" java.util.List"%>
<%
String ctx = request.getContextPath();

String keyword = request.getParameter("keyword");
String categoryParam = request.getParameter("category");
int categoryId = 0;

// 카테고리 ID가 숫자로 넘어오면 파싱
if (categoryParam != null && !categoryParam.isEmpty()) {
    try {
        categoryId = Integer.parseInt(categoryParam);
    } catch (NumberFormatException e) {
        // 예외 처리 (categoryId는 0으로 유지)
    }
}

//서비스 호출 및 리스트 가져오기
ImageService iService = ImageService.getInstance();
List<ImageDTO> imageList = iService.searchImage(keyword, categoryId);

//JSP에 전달 (ImageList로)
pageContext.setAttribute("imageList", imageList);

// 현재 검색 상태 표시용 변수 (화면 제목에 사용)
String currentSearch = "";
if (keyword != null && !keyword.trim().isEmpty()) {
    currentSearch = "'" + keyword + "' 검색 결과";
} else if (categoryId > 0) {
    // 실제 카테고리 이름으로 표시하려면 CategoryDAO에서 이름을 가져와야 하지만, 일단 ID로 표시
    currentSearch = "카테고리 " + categoryId + " 번";
} else {
    currentSearch = "전체 이미지";
}
pageContext.setAttribute("currentSearch", currentSearch);
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>상품 검색 - 디자인 템플릿</title>
<script src="https://code.jquery.com/jquery-3.6.4.min.js"></script>
<link href="https://maxcdn.bootstrapcdn.com/bootstrap/3.3.7/css/bootstrap.min.css" rel="stylesheet">

<style>
    /* 레이아웃 */
    .search-container {
        display: flex; 
        max-width: 1400px; 
        margin: 0 auto;
        padding-top: 30px;
    }

    /* 1. 왼쪽 사이드바 (카테고리) */
    .sidebar { width: 200px;  min-width: 200px; padding-right: 20px; border-right: 1px solid #eee; }
    .sidebar h4 { font-weight: bold; margin-bottom: 20px; color: #333; }
    .category-list {list-style: none;  padding: 0;}
    .category-list li {margin-bottom: 15px; }
    .category-list a {color: #555; text-decoration: none; font-size: 15px; transition: 0.3s; }
    .category-list a:hover {color: #338fed; font-weight: bold;}

    /* 2. 오른쪽 메인 콘텐츠 (이미지 그리드) */
    .content-area {flex: 1;  padding-left: 30px; }
    
    /* 이미지 카드 스타일 */
    .img-grid {display: flex; flex-wrap: wrap; gap: 5px;  }
    
    .img-item {
        width: calc(25% - 12px); /* 한 줄에 4개 */
        margin-bottom: 2px;
        position: relative;
        overflow: hidden;
        border-radius: 5px;
    }
    .img-item img {
        width: 100%;
        height: 200px; /* 높이 고정 */
        object-fit: cover; /* 비율 유지하며 채우기 */
        transition: transform 0.3s;
    }
    .img-item:hover img {transform: scale(1.05); /* 마우스 올리면 확대 */ }
    
    .img-item .overlay {
    position: absolute;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    background-color: rgba(0, 0, 0, 0.6); /* 검은색 반투명 배경 */
    display: flex;
    justify-content: center; /* 가로 중앙 정렬 */
    align-items: center;     /* 세로 중앙 정렬 */
    opacity: 0;              /* 평소에는 안 보임 */
    transition: opacity 0.3s ease; /* 부드럽게 나타나기 */
    z-index: 10;
	}

	/* 텍스트 스타일 */
	.img-item .overlay p {
    color: white;
    font-size: 16px;
    font-weight: bold;
    text-align: center;
    margin: 0;
    padding: 0 10px;
    word-break: keep-all; /* 단어 단위 줄바꿈 */
	}

	.img-item:hover .overlay { opacity: 1;}/* 마우스 올렸을 때 오버레이 보이기 */
	.img-item img {\ transform-origin: center;}/* 기존 확대 효과랑 겹치지 않게 이미지 뒤로 살짝 밀어줌 */
    
    /* 화면이 작아지면 3개, 2개로 줄이기 (반응형) */
    @media (max-width: 992px) { .img-item { width: calc(33.33% - 10px); } }
    @media (max-width: 768px) { .img-item { width: calc(50% - 8px); } }
</style>

<script>
    // 현재 화면 이미지 48개
    var currentCount = 48; 
    var keyword = "${param.keyword}"; 
    var categoryId = "${param.category}";
  
    $(document).ready(function(){
        $("#btn-more").click(function(){ // 더보기 버튼 클릭
            // 다음 48개를 가져오기 위한 계산
            var start = currentCount + 1;  // 49부터
            var end = currentCount + 48;   // 96까지
            
            // AJAX 요청
            $.ajax({
                type: "GET",
                url: "ajax_more_images.jsp", 
                data: { 
                    "start": start, 
                    "end": end,
                    "keyword": keyword,
                    "category": categoryId
                },
                success: function(data) {
                    // 성공하면 가져온 HTML을 그리드 뒤에 붙임
                    // data.trim()이 비어있으면 더 이상 이미지가 없다는 뜻
                    if(data.trim() == "") {
                        alert("더 이상 불러올 이미지가 없습니다.");
                        $("#btn-more").hide(); // 버튼 숨기기
                    } else {
                        $(".img-grid").append(data); // 이미지 붙이기
                        currentCount += 48; // 카운트 갱신
                    }
                },
                error: function() {
                    alert("이미지를 불러오는 데 실패했습니다.");
                }
            });
        });
    });
</script>
</head>

<body>
    <jsp:include page="/common/header.jsp" />

    <div class="search-container">
        
        <aside class="sidebar">
            <h4>카테고리</h4>
            <ul class="category-list">
                <li><a href="<%=ctx%>/userImage/ImageSearch.jsp?category=1">사진</a></li>
                <li><a href="<%=ctx%>/userImage/ImageSearch.jsp?category=2">일러스트</a></li>
                <li><a href="<%=ctx%>/userImage/ImageSearch.jsp?category=3">그레픽,템플릿</a></li>
                <li><a href="<%=ctx%>/userImage/ImageSearch.jsp?category=4">3D</a></li>
                <li><a href="<%=ctx%>/userImage/ImageSearch.jsp?category=5">아이콘</a></li>
            </ul>
        </aside>

        <main class="content-area">
			<div class="img-grid">
				<c:forEach var="image" items="${imageList}">
					<div class="img-item">
						<a href="ImageDetail.jsp?id=${image.imageId}"> <img
							src="<%=ctx%>${image.thumbnailUrl}">

							<div class="overlay">
								<p>${image.title}</p>
							</div>
						</a>
					</div>
				</c:forEach>
			</div>
			<div style="text-align: center; margin: 30px 0;">
				<button id="btn-more" class="btn btn-default"
					style="width: 200px; padding: 10px;">
					더보기 <i class="fas fa-chevron-down"></i>
				</button>
			</div>

			<c:if test="${empty imageList}">
                    <div style="width: 100%; text-align: center; padding: 50px; color: #888;">
                        <p>앗, 검색 결과가 없습니다. 다른 키워드나 카테고리를 선택해 보세요. 😥</p>
                    </div>
                </c:if>
            </main>
      </div>
</body>
</html>
      