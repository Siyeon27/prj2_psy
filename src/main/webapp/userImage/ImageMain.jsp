<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ page import="service.ImageService"%>
<%@ page import="dto.ImageDTO"%>
<%@ page import="java.util.List" %>
<%
String ctx = request.getContextPath();
ImageService iService = ImageService.getInstance();

//인기 테마 리스트 가져오기 [키워드 -> title][썸네일 -> thumbnailUrl]
List<ImageDTO> themeList = iService.getMainPopularThemes();
//트렌드 이미지 가져오기
List<ImageDTO> bestList = iService.selectBestImages(); 

pageContext.setAttribute("themeList", themeList);
pageContext.setAttribute("bestList", bestList);
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>메인 페이지</title>
<link href="https://maxcdn.bootstrapcdn.com/bootstrap/3.3.7/css/bootstrap.min.css" rel="stylesheet"/>
<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css" rel="stylesheet"/>
<link href="https://cdnjs.cloudflare.com/ajax/libs/lightslider/1.1.6/css/lightslider.min.css" rel="stylesheet"/>

<style>
/* 기본 레이아웃 */
body {padding-top: 0 !important; background-color: #f4f4f4;}
section {padding: 50px 0;}
img {max-width: 100%;}
ul {list-style: none; padding: 0; margin: 0;}
a {text-decoration: none; color: inherit;}

/* 메인 배너 스타일 */
#main-banner {position: relative;padding: 0;}
.slider li div {width: 100%;}

#main-banner .slider li { 
    cursor: pointer; 
}
#main-banner .slider li:hover { 
    filter: brightness(1.05); 
    transition: all 0.3s ease; 
}

/* 메인 배너 버튼 */
.banner-btn-container {
	position: absolute;
	top: 50%;
	left: 0;
	width: 100%;
	transform: translateY(-50%);
	display: flex;
	justify-content: space-between;
	pointer-events: none;
	z-index: 10;
	padding: 0 20px;
}

.banner-btn-container button {
	pointer-events: auto;
	background: rgba(255, 255, 255, 0.5);
	border: none;
	color: #333;
	font-size: 24px;
	width: 50px;
	height: 50px;
	border-radius: 50%;
	cursor: pointer;
	transition: 0.3s;
}

.banner-btn-container button:hover {background: rgba(255, 255, 255, 0.9);}

/*테마 슬라이더*/
#theme {padding-top: 30px !important; padding-bottom: 10px !important;}
.content-slider {height: auto !important; overflow: visible !important;}
.content-slider-wrap {width: 100%; position: relative; padding: 0 20px;}

/* 1. 개별 아이템 카드 스타일 */
.content-slider li {
	width: 400px !important;    /* 박스 크기 */
    margin-right: 25px !important; 
    flex-shrink: 0 !important;   /* 창이 작아져도 크기 유지 */
    transition: transform 0.3s ease !important;
}

.content-slider li:hover {
	transform: translateY(-10px); /* 위로 10px 이동 */
	z-index: 10; /* 다른 요소보다 위에 보이게 */
}

/* 슬라이더 높이 */
.content-slider {overflow: hidden;height: auto;}

/* 이미지와 오버레이를 감싸는 박스 */
.img-box {
	idth: 100%;
    height: 200px;      
    position: relative;
    overflow: hidden;
    border-radius: 12px;    
    box-shadow: 0 5px 15px rgba(0, 0, 0, 0.1);
}

/* 이미지 스타일 */
.img-box img {
	width: 100%;
	height: 100%;
	object-fit: cover;
	display: block;
	transition: transform 0.4s ease;
}

/* 마우스 올리면 오버레이 색을 조금 더 진하게 */
.content-slider li:hover .img-box img {transform: scale(1.1);}

/* 어두운 반투명 오버레이 & 텍스트 중앙 정렬 */
.img-box .overlay {
	position: absolute;
	top: 0;
	left: 0;
	width: 100%;
	height: 100%;
	background-color: rgba(0, 0, 0, 0.5);
	display: flex;
	justify-content: center;
	align-items: center;
	padding: 20px;
	text-align: center;
	transition: 0.3s;
}

/* 텍스트 스타일 */
.img-box .overlay p {
	color: white;
	font-size: 18px;
	font-weight: 600;
	margin: 0;
	word-break: keep-all;
	line-height: 1.3;
}

.content-slider li {
	float: left !important;
	display: block !important;
	width: 300px !important; /* 테마 이미지 너비*/
	margin-right: 15px;
}

/* 4. 네비게이션 화살표 버튼 커스터마이징 (LightSlider 기본 버튼 덮어쓰기) */
#theme .lSAction>a {
	width: 50px;
	height: 50px;
	background-color: rgba(0, 0, 0, 0.5);
	border-radius: 50%;
	top: 95px !important;;
	margin-top: -25px !important;
	opacity: 1;
	background-image: none;
	display: flex;
	justify-content: center;
	align-items: center;
	color: rgba(255, 255, 255, 0.8);
	font-size: 20px;
	transition: 0.3s;
}

#theme .lSAction>a:hover {background-color: rgba(0, 0, 0, 0.8);color: white;}

#theme .lSAction>.lSPrev {left: 0;}/* 왼쪽 버튼 위치 및 아이콘 */
#theme .lSAction>.lSPrev::before {
	content: '\f053';
	font-family: 'Font Awesome 5 Free';
	font-weight: 900;
}

#theme .lSAction>.lSNext {right: 0;}/* 오른쪽 버튼 위치 및 아이콘 */
#theme .lSAction>.lSNext::before {
	content: '\f054';
	font-family: 'Font Awesome 5 Free';
	font-weight: 900;
}

#main_gallery { padding-top: 5px !important; } /*

/* 트렌드 이미지 격자 스타일 */
.trend-grid {display: flex;flex-wrap: wrap;margin: 0 -10px; /* 좌우 여백 조정 */}
.trend-item {padding: 10px;width: 25%; /* 한 줄에 4개 (100/4) */}

@media ( max-width : 992px) {.trend-item {width: 33.33%;}} /* 3개 */
@media ( max-width : 768px) {.trend-item {width: 50%;}} /* 2개 */
.thumbnail-box {
	position: relative; /* 오버레이 위치 기준점 */
	background: #fff;
	border-radius: 8px;
	overflow: hidden;
	box-shadow: 0 2px 5px rgba(0, 0, 0, 0.1);
	transition: transform 0.2s;
}

.thumbnail-box:hover {transform: translateY(-5px); /* 둥실 떠오르는 효과 */}

.thumbnail-box .overlay {
	position: absolute;
	top: 0;
	left: 0;
	width: 100%;
	height: 100%;
	background-color: rgba(0, 0, 0, 0.6); /* 검은색 반투명 */
	display: flex;
	justify-content: center;
	align-items: center;
	opacity: 0; /* 평소엔 숨김 */
	transition: opacity 0.3s ease;
	z-index: 10;
}

/* 마우스 올리면 보이기 */
.thumbnail-box:hover .overlay {opacity: 1;}

/* 텍스트 스타일 */
.thumbnail-box .overlay p {
	color: white;
	font-size: 16px;
	font-weight: bold;
	text-align: center;
	margin: 0;
	padding: 0 10px;
	word-break: keep-all;
}

/* 이미지 크기 고정 (1:1 비율 예시) */
.img-wrapper {
	position: relative;
	width: 100%;
	padding-top: 100%;
	overflow: hidden;
}

.img-wrapper img {
	position: absolute;
	top: 0;
	left: 0;
	width: 100%;
	height: 100%;
	object-fit: cover; /* 이미지가 잘리더라도 영역을 꽉 채움 */
}
</style>



<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script src="https://maxcdn.bootstrapcdn.com/bootstrap/3.3.7/js/bootstrap.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/lightslider/1.1.6/js/lightslider.min.js"></script>

<script>
	window.onload = function() {
		console.log("메인 페이지 로드 완료");
		// [메인 배너]
		var mainSlider = $('.slider').lightSlider({
			item : 1,
			loop : true,
			auto : true,
			pause : 5000,
			speed : 1000,
			controls : false,
			pager : true
		});

		$('#main-prev').click(function() {
			mainSlider.goToPrevSlide();
		});

		$('#main-next').click(function() {
			mainSlider.goToNextSlide();
		});

		// [테마 슬라이더] 설정
		$("#content-slider1").lightSlider({
		    autoWidth: true,    /* ★ 중요: CSS에서 설정한 li 너비를 그대로 사용하겠다는 뜻 */
		    loop: true,
		    controls: true,
		    pager: false,
		    speed: 600,
		    slideMargin: 25,    /* 박스 사이 간격 */
		    onSliderLoad: function() {
		        $('#theme .content-slider-wrap').removeClass('cS-hidden');
		    }
		});
    };
</script>

</head>

<body>

	<jsp:include page="/common/header.jsp" />
	<section id="main-banner">

		<ul class="slider">
			<li><a href="<%=ctx%>/userImage/ImageSearch.jsp?keyword=크리스마스">
			<div style="background-image: url('https://cdn.crowdpic.net/images/intro/main_pc_42.jpg'); height: 450px; background-size: cover; background-position: center;"></div>
			</a></li>

			<li><a href="<%=ctx%>/userImage/ImageSearch.jsp?keyword=윈터">
			<div style="background-image: url('https://cdn.crowdpic.net/images/intro/main_pc_41.jpg'); height: 450px; background-size: cover; background-position: center;"></div>
			</a></li>
		</ul>

		<div class="banner-btn-container">
			<button type="button" id="main-prev">&lt;</button>
			<button type="button" id="main-next">&gt;</button>
		</div>

	</section>
	
<section id="theme">
    <div class="container">
        <h3>인기 테마</h3>
        <div class="content-slider-wrap">
            <ul id="content-slider1" class="content-slider">
                <c:forEach var="item" items="${themeList}">
                 <li>
                 	<a href="<%=ctx%>/userImage/ImageSearch.jsp?keyword=${item.title}">
                     	<div class="img-box">
                    	 <img src="<%=ctx%>${item.thumbnailUrl}" alt="${item.title}">
                    	 <div class="overlay">
                     	 <p> #${item.title}<br><span style="font-size: 0.8em;"></span></p>
                      	</div>
                        </div>
                    </a>
                 </li>
                </c:forEach>
            </ul>
        </div>
    </div>
</section>

<section id="main_gallery">
    <div class="container">
        <div class="title-line">
            <h3>요즘 트렌드 이미지는 뭘까?</h3>
        </div>

		<div class="trend-grid">
			<%-- varStatus를 이용해 최대 28개까지만 반복 --%>
			<c:forEach var="best" items="${bestList}" varStatus="status" begin="0" end="27">
				<div class="trend-item">
					<div class="thumbnail-box">
						<a href="<%=ctx%>/userImage/ImageDetail.jsp?id=${best.imageId}">
							<div class="img-wrapper"><img src="<%=ctx%>${best.thumbnailUrl}" alt="${best.title}">
								<div class="overlay"><p>${best.title}</p></div>
							</div>
						</a>
					</div>
				</div>
			</c:forEach>
		</div>
			<div style="text-align: center; margin-top: 40px; margin-bottom: 40px;">
            <a href="<%=ctx%>/userImage/ImageSearch.jsp" class="btn btn-primary btn-lg">이미지 더보기</a>
       		</div>
    </div>
</section>


	<jsp:include page="/common/footer.jsp" />
</body>
</html>