<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<link rel="stylesheet"
	href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

<style>
footer {
	background-color: #f8f9fa; /* 이미지와 유사한 밝은 회색 배경 */
	padding: 40px 0;
	color: #333;
	font-family: 'Noto Sans KR', sans-serif; /* 폰트 통일 (필요시 변경) */
	font-size: 14px;
	text-align: center;
	border-top: 1px solid #e5e5e5; /* 상단 경계선 추가 */
}

/* 내용을 중앙에 모아주는 내부 컨테이너 */
.footer-inner {
	max-width: 1200px;
	margin: 0 auto;
	padding: 0 20px;
}

/* 상단 타이틀 "crepic" */
.footer-title {
	font-weight: bold;
	font-size: 16px;
	margin-bottom: 20px;
	color: #555;
}

/* 링크 리스트 공통 스타일 */
.footer-links {
	list-style: none;
	padding: 0;
	margin: 0 0 10px 0;
	display: flex;
	justify-content: center;
	flex-wrap: wrap;
	gap: 15px;
}

.footer-links li a {
	text-decoration: none;
	color: #666;
	transition: color 0.3s;
}

.footer-links li a:hover {
	color: #333;
}

/* 각 링크 사이의 구분선 (|) */
.footer-links li:not(:last-child)::after {
	content: '|';
	margin-left: 15px;
	color: #ccc;
}

/* 소셜 미디어 아이콘 리스트 */
.footer-social {
	list-style: none;
	padding: 0;
	margin: 30px 0;
	display: flex;
	justify-content: center;
	gap: 20px;
}

.footer-social li a {
	text-decoration: none;
	color: #999;
	font-size: 24px;
	transition: color 0.3s;
}

.footer-social li a:hover {
	color: #555;
}

/* 하단 회사 정보 텍스트 */
.footer-info {
	font-size: 13px;
	color: #888;
	line-height: 1.6;
	margin-bottom: 20px;
}

/* 가장 하단 저작권 및 문의 정보 */
.footer-copyright {
	font-size: 12px;
	color: #aaa;
	line-height: 1.5;
}
</style>

<footer>
	<div class="footer-inner">
		<div class="footer-title">crepic</div>

		<ul class="footer-links">
			<li><a href="#">crepic 소개</a></li>
			<li><a href="#">QNA</a></li>
		</ul>

		<ul class="footer-links">
			<li><a href="#">구매자 가이드</a></li>
		</ul>

		<div class="footer-info">
			상호명 : (주)crepic | 사업자등록번호 : 123-45-67890 | 대표자명 : 홍길동 | 통신판매업신고 : 제
			2023-서울강남-00000 호<br> 사업자정보확인 | 주소 : 서울특별시 강남구 테헤란로 123, 4층
			(역삼동)<br> E-mail : contact@crepic.net
		</div>

		<div class="footer-copyright">
			| 서비스 이용 문의 |<br> (문의 가능 시간 : 평일 9시 ~ 22시)<br>
			<br> Copyrightⓒ crepic. All rights reserved.
		</div>
	</div>
</footer>