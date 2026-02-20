<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@ page import="service.DashboardService"%>
<%@ page import="java.util.*"%>
<%@ include file="dashboard_data.jsp"%>

<%
    // 1. 공통 헤더에서 '대시보드' 메뉴가 선택되도록 설정
    request.setAttribute("activeMenu", "dashboard");
%>

<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta http-equiv="X-UA-Compatible" content="IE=edge">
<meta name="viewport" content="initial-scale=1.0">

<link href="https://www.crowdpic.net/boot/bootstrap/css/bootstrap.min.css" rel="stylesheet">
<link href="https://www.crowdpic.net/css/creative.css?1111" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css">
<script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<title>대시보드</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">

<style type="text/css">
/* 기본 셋팅 */
body {
    margin: 0;
    background: #f5f7fb;
    font-family: 'Pretendard', sans-serif;
    /* 헤더가 fixed이므로 상단 여백 추가 */
    padding-top: 70px;
}

/* 사이드 바 */
.side-bar{left:0px; width: 270px; }

.docs-sidebar {
    width: 100%;
    height: 50px;
    line-height: 50px; /* 텍스트 중앙 정렬 */
    text-align: center;
    cursor: pointer;
}

.docs-sidebar:hover {
    background-color: #f0f7ff;
    color: #2a73ff;
}

.side-selected {
    background-color: #C3E1F8;
    font-weight: bold;
}

/* 메인 컨텐츠 영역 */
.main {
    margin-left: 270px; /* 사이드바 너비만큼 왼쪽 여백 */
    padding: 40px;
    box-sizing: border-box;
}

/* 대시보드 전용 카드 스타일 */
.summary-container {
    display: flex;
    gap: 20px;
    margin-bottom: 25px;
}

.summary-card {
    flex: 1;
    background: #fff;
    padding: 20px;
    border-radius: 12px;
    box-shadow: 0 2px 10px rgba(0, 0, 0, 0.05);
}

.summary-card .label { font-size: 14px; color: #888; }
.summary-card .value { font-size: 24px; font-weight: bold; display: block; margin-top: 5px; }

.card {
    background: #fff;
    border-radius: 12px;
    padding: 25px;
    margin-bottom: 20px;
    box-shadow: 0 2px 10px rgba(0, 0, 0, 0.05);
}

.card-title {
    font-size: 17px;
    font-weight: 700;
    margin-bottom: 20px;
    border-left: 4px solid #7CD3CA;
    padding-left: 10px;
}

/* [수정] comment.jsp와 동일한 프로필 영역 스타일 */
.user-profile { 
    margin: 20px; 
    padding: 25px 20px; 
    background-color: #fff; 
    border: 1px solid #eee; 
    border-radius: 10px; 
    text-align: center; 
    display: flex; 
    flex-direction: column; 
    align-items: center; 
    gap: 15px; 
}

.user-id-text { 
    font-weight: 700; 
    font-size: 16px; 
    color: #333; 
}

/* [수정] comment.jsp와 동일한 로그아웃 버튼 스타일 */
.btn-logout { 
    background: #fff; 
    border: 1px solid #e0e0e0; 
    padding: 8px 20px; 
    font-size: 12px; 
    font-weight: 600; 
    color: #666; 
    cursor: pointer; 
    border-radius: 50px; 
}

.btn-logout:hover {
    background-color: #f5f5f5;
}

</style>
</head>

<body>
    <%@ include file="../common/admin_header.jsp" %>

    <div id="wrap">
     <aside class="side-bar">
        <div class="user-profile">
            <span class="user-id-text">
                <%= session.getAttribute("adminId") != null ? session.getAttribute("adminId") : "" %>님
            </span>
            <button type="button" class="btn-logout" onclick="location.href='../login/logout.jsp'">
                <i class="fas fa-power-off"></i> LOGOUT
            </button>
        </div>
    
        <div class="docs-sidebar side-selected" onclick="location.href='dashboard.jsp'">대시보드</div>
    </aside>
    
        <main class="main">
      	  <h2>대시보드현황</h2>
        
            <div class="summary-container">
                <div class="summary-card">
                    <span class="label">총 회원수</span>
                    <span class="value"><fmt:formatNumber value="${summary.totalUsers}" /> 명</span>
                </div>
                <div class="summary-card">
                    <span class="label">오늘 매출</span>
                    <span class="value" style="color: #2a73ff;"><fmt:formatNumber value="${summary.todaySales}" /> 원</span>
                </div>
                <div class="summary-card">
                    <span class="label">판매 중인 상품</span>
                    <span class="value"><fmt:formatNumber value="${summary.activeProducts}" /> 개</span>
                </div>
            </div>

            <div style="display: flex; gap: 20px;">
                <div class="card" style="flex: 2;">
                    <div class="card-title">최근 7일 이미지 다운로드 추이</div>
                    <canvas id="downloadChart" style="max-height: 250px;"></canvas>
                </div>
                <div class="card" style="flex: 1;">
                    <div class="card-title">카테고리별 다운로드 비중</div>
                    <canvas id="categoryChart" style="max-height: 250px;"></canvas>
                </div>
            </div>
            
            <div class="card">
                <div class="card-title">월간 현황 (가입자 추이 및 매출 상세)</div>
                <div style="display: flex; gap: 30px; align-items: flex-start;">
                    <div style="flex: 1.5;">
                        <div style="font-size: 13px; color: #666; margin-bottom: 10px; text-align: center;">[ 월간 신규 가입자 추이 ]</div>
                        <canvas id="userChart" style="max-height: 250px;"></canvas>
                    </div>
                    <div style="flex: 1;">
                        <div style="font-size: 13px; color: #666; margin-bottom: 10px;">[ 월간 매출 상세 ]</div>
                        <table class="table table-hover">
                            <thead class="table-light">
                                <tr>
                                    <th>해당 월</th>
                                    <th class="text-right">매출액</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="m" items="${monthlySales}">
                                    <tr>
                                        <td>${m.month}</td>
                                        <td class="text-right"><strong><fmt:formatNumber value="${m.total}" /></strong>원</td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </main>
    </div>

 <script>
    // 1. 다운로드 추이 차트
    new Chart(document.getElementById('downloadChart'), {
        type: 'line',
        data: {
            labels: <%= finalTrendJson %>.map(d => d.date),
            datasets: [{
                data: <%= finalTrendJson %>.map(d => d.count),
                borderColor: '#7CD3CA',
                backgroundColor: 'rgba(124, 211, 202, 0.1)',
                fill: true, tension: 0.4 
            }]
        },
        options: { plugins: { legend: { display: false } } }
    });

    // 2. 카테고리 비중 차트
    new Chart(document.getElementById('categoryChart'), {
        type: 'doughnut',
        data: {
            labels: <%= finalCatJson %>.map(d => d.category),
            datasets: [{
                data: <%= finalCatJson %>.map(d => d.count),
                backgroundColor: ['#FF6384', '#36A2EB', '#FFCE56', '#4BC0C0', '#9966FF']
            }]
        },
        options: { plugins: { legend: { position: 'bottom' } } }
    });

    // 3. 월간 가입자 차트
    new Chart(document.getElementById('userChart'), {
        type: 'bar',
        data: {
            labels: <%= finalUserMonthJson %>.map(d => d.month).reverse(),
            datasets: [{
                label: '가입자 수',
                data: <%= finalUserMonthJson %>.map(d => d.count).reverse(),
                backgroundColor: '#FFCE56',
                borderRadius: 5
            }]
        },
        options: {
            plugins: { legend: { display: false } },
            scales: { y: { beginAtZero: true, ticks: { stepSize: 1 } } }
        }
    });
    </script>
</body>
</html>