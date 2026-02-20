<%@page import="dto.MemberDTO"%>
<%@page import="service.MemberService"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.util.List"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="en" class="support_mobile">
<head>
<meta charset="utf-8">
<meta name="viewport" content="initial-scale=1.0">
<title>회원 조회</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">

<%-- [헤더 설정] 상단 메뉴 중 '회원 관리' 활성화 --%>
<% request.setAttribute("activeMenu", "member"); %>

<style type="text/css">
    /* [공통 레이아웃 & 사이드바] - 다른 파일과 통일 */
    * { box-sizing: border-box; }
    body { font-family: 'Noto Sans KR', sans-serif; margin: 0; padding: 0; background-color: #F5F6F8; color: #333; font-size: 13px; }
    
    #wrap { display: flex; min-height: 100vh; padding-top: 50px; }
    
    /* 사이드바 스타일 (Left Fixed) */
    aside { 
        width: 240px; 
        background: #fff; 
        border-right: 1px solid #eee; 
        display: flex; 
        flex-direction: column; 
        position: fixed; 
        top: 50px; 
        bottom: 0;
        left: 0;
        z-index: 100;
        overflow-y: auto;
    }

    /* 메인 컨텐츠 래퍼 (Right Content) */
    .main-content-wrap { 
        flex: 1; 
        margin-left: 240px; 
        display: flex; 
        flex-direction: column; 
        min-width: 0;
    }
    
    main { flex: 1; padding: 30px; background-color: #fff; }

    /* [사이드바 내부 컴포넌트] */
    .user-profile { 
        margin: 20px; 
        padding: 25px 20px; 
        background-color: #fff; 
        border: 1px solid #eee; 
        border-radius: 10px; 
        box-shadow: 0 2px 10px rgba(0,0,0,0.03); 
        color: #555; 
        text-align: center; 
        display: flex;
        flex-direction: column;
        align-items: center;
        gap: 15px;
    }
    .user-id-text { font-weight: 700; font-size: 16px; color: #333; display: block; }
    
    .btn-logout { 
        background: #fff; border: 1px solid #e0e0e0; padding: 8px 20px; 
        font-size: 12px; font-weight: 600; color: #666; cursor: pointer; 
        border-radius: 50px; transition: all 0.3s cubic-bezier(0.25, 0.8, 0.25, 1);
        display: inline-flex; align-items: center; gap: 8px; 
        box-shadow: 0 2px 4px rgba(0,0,0,0.05);
    }
    .btn-logout:hover {
        background: linear-gradient(135deg, #ff6b6b 0%, #ff4757 100%); 
        color: #fff; border-color: transparent; transform: translateY(-2px); 
        box-shadow: 0 4px 12px rgba(255, 71, 87, 0.3);
    }
    .btn-logout i { font-size: 11px; transition: transform 0.3s; }
    .btn-logout:hover i { transform: rotate(90deg); }

    /* 사이드 메뉴 (점 제거) */
    .side-menu { list-style: none; padding: 0; margin: 0; }
    .side-menu li { padding: 15px 20px; cursor: pointer; color: #444; font-size: 14px; border-left: 4px solid transparent; }
    .side-menu li:hover { background-color: #f0f8ff; }
    .side-menu li.active { background-color: #E3F2FD; color: #1E88E5; font-weight: bold; border-left: 4px solid #1E88E5; }

    /* [페이지 전용 스타일] */
    .page-header { margin-bottom: 20px; padding-bottom: 10px; border-bottom: 1px solid #eee; font-size: 24px; font-weight: bold; color: #333; }
    
    /* 검색 및 리스트 테이블 */
    .registerUsers { width: 100%; border-collapse: collapse; margin-bottom: 30px; border: 1px solid #D5D5D6; }
    .searchHead { background-color: #FCFCFD; width: 150px; font-weight: bold; border-right: 1px solid #D5D5D6; border-bottom: 1px solid #D5D5D6; padding: 10px; text-align: center; }
    .registerUsers td { padding: 10px; border-bottom: 1px solid #D5D5D6; }

    .userList { width: 100%; border-collapse: collapse; border: 1px solid #D5D5D6; margin-top: 10px; }
    .userList thead td { background-color: #F8F9F9; font-weight: bold; padding: 12px; border: 1px solid #D5D5D6; text-align: center; }
    .userList tbody td { padding: 10px; border: 1px solid #D5D5D6; text-align: center; }
    .userList tbody tr:hover { background-color: #f0f8ff; }
    .userList td a { color: #338fed; text-decoration: none; }
    .userList td a:hover { text-decoration: underline; }

    .right-cell { width: 100%; display: flex; justify-content: flex-end; align-items: center; margin-bottom: 10px; }
    .button { text-align: center; }
    .button > input { background-color: #444B5A; color: #FFFFFF; border-radius: 5px; width: 60px; height: 36px; border: none; cursor: pointer; }
    .ff7171 { color: #ff7171; font-weight: bold; }
    
    /* 페이징 */
    .pagination { margin: 20px 0; text-align: center; display: flex; justify-content: center; gap: 6px; }
    .pagination a { padding: 6px 12px; border: 1px solid #D5D5D6; text-decoration: none; color: #555; border-radius: 4px; font-size: 14px; cursor: pointer; }
    .pagination a:hover { background-color: #f0f0f0; }
    .pagination .active { background-color: #6F97CF; color: #fff !important; border: 1px solid #6F97CF; pointer-events: none; }
    
    input[type="text"], input[type="date"], select { padding: 5px; border: 1px solid #ccc; border-radius: 3px; }
</style>

<script type="text/javascript" src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script type="text/javascript">
var g_currentPage = 1;

$(function(){
	searchMembers();
	$("#checkAll").click(function(){ chkAll($(this)); });
	$("#search").keydown(function(evt){ if(evt.which == 13){ evt.preventDefault(); g_currentPage = 1; searchMembers(); } });
	$("#today").click(function(){ setToday(); });
	$("#searchMembers").click(function(){ g_currentPage = 1; searchMembers(); });
	$("input[name='searchType']").click(function(){ disableText(); });
	$("#align, #viewCount").change(function(){ g_currentPage = 1; searchMembers(); });
	
	function chkAll(obj){ $(".chkUser").prop("checked", obj.prop("checked")); }
	function disableText(){
		var selectedVal = $("input[name='searchType']:checked").val();
		if(selectedVal === "total"){ $("#search").prop("disabled", true).val(""); } else { $("#search").prop("disabled", false); }
	}
	function setToday(){ const today = new Date().toISOString().slice(0, 10); $("#startdate").val(today); $("#enddate").val(today); };
});

function openDetail(user_id){
	window.open("chk_members_detail.jsp?user_id="+user_id,"idWin", "width=880,height=730,top="+(window.screenY+120)+",left="+(window.screenX+250));
}
function movePage(page) { g_currentPage = page; searchMembers(); }

function searchMembers(){
	var data = {
		searchType : $("input[name='searchType']:checked").val(),
		search : $("#search").val(),
		startdate : $("#startdate").val(),
		enddate : $("#enddate").val(),
		align : $("#align").val(),
		viewCount : $("#viewCount").val(),
		page : g_currentPage
	};
	
	$.ajax({
		url: "chk_members_process.jsp", type: "GET", data: data, dataType: "json",
		error: function(xhr){ alert("서버 통신 실패"); },
		success: function(jsonObj){
			var jsonArr = jsonObj.memList;
			var totalCount = jsonObj.totalCount; 
			var totalPages = jsonObj.totalPages;
			var currentPage = jsonObj.currentPage;
			var viewCount = jsonObj.viewCount;

			$(".ff7171").text(totalCount);
			$("#user > tbody").empty();
			
			if (!jsonArr || jsonArr.length === 0) {
			    $("#user > tbody").append("<tr><td colspan='8'>검색 결과가 없습니다.</td></tr>");
			    $("#pagination").empty();
			    return;
			}
			var createTr="";
			$.each(jsonArr, function(ind, jsonTemp){
				var rowNum = (currentPage - 1) * viewCount + ind + 1;
				var phone = jsonTemp.phone ? jsonTemp.phone : '-';
				createTr = "<tr>" +
					"<td><input type='checkbox' name='withdrawal' value='"+jsonTemp.user_id+"' class='chkUser'></td>" +
					"<td>" + rowNum + "</td>" + 
					"<td>" + jsonTemp.user_id + "</td>" +
					"<td>" + jsonTemp.name + "</td>" +
					"<td>" + jsonTemp.join_date + "</td>" +
					"<td>" + jsonTemp.email + "</td>" +
					"<td>" + phone + "</td>" +
					"<td><a href='#' onclick=\"openDetail('" + jsonTemp.user_id + "'); return false;\">상세 관리</a></td>" +
					"</tr>";
				$("#user > tbody:last").append(createTr);
			});
			renderPagination(totalPages, currentPage);
		}
	});
}

function renderPagination(totalPages, currentPage) {
	var $pagination = $("#pagination"); $pagination.empty();
	if (totalPages <= 0) return;
	var pageBlock = 10;
	var startPage = Math.floor((currentPage - 1) / pageBlock) * pageBlock + 1;
	var endPage = startPage + pageBlock - 1;
	if (endPage > totalPages) endPage = totalPages;

	if (startPage > 1) { $pagination.append('<a href="javascript:movePage(' + (startPage - 1) + ')">&lt;</a>'); }
	for (var i = startPage; i <= endPage; i++) {
		if (i == currentPage) { $pagination.append('<a href="javascript:void(0)" class="active">' + i + '</a>'); } 
		else { $pagination.append('<a href="javascript:movePage(' + i + ')">' + i + '</a>'); }
	}
	if (endPage < totalPages) { $pagination.append('<a href="javascript:movePage(' + (endPage + 1) + ')">&gt;</a>'); }
}
</script>
</head>

<body>
<jsp:include page="../common/admin_header.jsp" />

<div id="wrap">
    <aside>
        <div class="user-profile">
            <span class="user-id-text">
                <%= session.getAttribute("adminId") != null ? session.getAttribute("adminId") : "" %>님
            </span>
            <button type="button" class="btn-logout" onclick="location.href='../login/logout.jsp'">
                <i class="fas fa-power-off"></i> LOGOUT
            </button>
        </div>
        
        <ul class="side-menu">
            <li onclick="location.href='../admin_member/member_dashboard.jsp'">회원 현황</li>
            <li class="active" onclick="location.href='../admin_member/chk_members.jsp'">회원 조회</li>
            <li onclick="location.href='../admin_member/withdrawal_members.jsp'">탈퇴 관리</li>
        </ul>
    </aside>

    <div class="main-content-wrap">
        <main>
            <% if (session.getAttribute("adminId") == null) { %>
             <script>alert("관리자 로그인이 필요한 페이지입니다."); location.href = "../login/admin_login.jsp";</script>
            <% return; } %>
            
            <jsp:useBean id="rDTO" class="dto.MemberDTO" scope="page" />
            <jsp:setProperty property="*" name="rDTO"/>
            
            <h1 class="page-header">회원 조회</h1>
            <h3 style="font-size: 16px; margin-bottom: 10px; color: #444;"><strong>회원 검색</strong></h3>
            
            <form>
                <table class="registerUsers">
                    <tr>
                        <td class="searchHead">개인정보</td>
                        <td>
                            <input type="radio" name="searchType" value="user_id" id="id">아이디
                            <input type="radio" name="searchType" value="name" id="name">회원명
                            <input type="radio" name="searchType" value="email" id="email">이메일
                            <input type="radio" name="searchType" value="phone" id="phone">휴대폰번호
                            <input type="radio" name="searchType" value="total" id="total" checked>전체 회원
                            <input type="text" name="search" id="search" disabled>
                        </td>
                    </tr>
                    <tr>
                        <td class="searchHead">가입일</td>
                        <td>
                            <input type="date" id="startdate" value="2000-01-01"/>
                            <input type="date" id="enddate" value="2099-12-31"/> &nbsp;
                            <input type="radio" name="today" id="today">오늘 회원가입
                        </td>
                    </tr>
                    <tr>
                        <td colspan="2" class="button">
                            <input type="button" value="검색" id="searchMembers" />
                        </td>
                    </tr>
                </table>
            </form>
            
            <h3 style="font-size: 16px; margin-bottom: 10px; color: #444; margin-top: 40px;"><strong>회원 목록</strong></h3>
            
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 5px;">
                <div>검색회원: <label class="ff7171">0</label>명</div>
                <div class="right-cell" style="width:auto; margin:0;">
                    <img src="../common/images/align.png" style="margin-right:5px;"/>
                    <select name="align" id="align">
                        <option value="join_date">가입일순</option>
                        <option value="join_date_backwards">가입일 역순</option>
                        <option value="credit">보유 크레딧순</option>
                        <option value="user_id">아이디순</option>
                    </select>
                    &nbsp;
                    <select name="viewCount" id="viewCount">
                        <option value="10">10개씩 보기</option>
                        <option value="15">15개씩 보기</option>
                        <option value="20">20개씩 보기</option>
                    </select>
                </div>
            </div>

            <table class="userList" id="user">
                <thead>
                    <tr>
                        <td style="width: 5%;"><input type="checkbox" id="checkAll"></td>
                        <td style="width: 5%;">번호</td>
                        <td style="width: 15%;">아이디</td>
                        <td style="width: 15%;">이름</td>
                        <td style="width: 15%;">가입일</td>
                        <td style="width: 20%;">메일</td>
                        <td style="width: 15%;">전화</td>
                        <td style="width: 10%;">관리</td>
                    </tr>
                </thead>
                <tbody>
                    <%-- AJAX로 데이터 로드 --%>
                </tbody>
            </table>
            
            <div id="pagination" class="pagination"></div>
        </main>
    </div>
</div>
</body>
</html>