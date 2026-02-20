<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ page import="java.util.List"%>
<%@ include file="../admin_category/category_loader.jsp" %>

<%
    // 헤더 메뉴 활성화 설정
    request.setAttribute("activeMenu", "product");
%>

<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta http-equiv="X-UA-Compatible" content="IE=edge">
<meta name="viewport" content="initial-scale=1.0">

<title>상품수정</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">

<link href="https://www.crowdpic.net/boot/bootstrap/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css">
<script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script>

<style type="text/css">
    /* [공통 레이아웃] */
    * { box-sizing: border-box; }
    body { font-family: 'Noto Sans KR', sans-serif; margin: 0; padding: 0; background-color: #F5F6F8; padding-top: 50px; }
    
    #wrap { display: flex; min-height: 100vh; }

    /* [사이드바 스타일] */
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

    /* [메인 콘텐츠 영역] */
    .main-content-wrap { 
        flex: 1; 
        margin-left: 240px; 
        display: flex; 
        flex-direction: column; 
        min-width: 0;
        padding: 30px;
    }
    
    main { 
        background-color: #fff; 
        padding: 30px; 
        border-radius: 8px;
        box-shadow: 0 2px 5px rgba(0,0,0,0.05);
    }

    /* [프로필 영역] */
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
    .user-id-text { font-weight: 700; font-size: 16px; color: #333; }

    /* [로그아웃 버튼] */
    .btn-logout { 
        background: #fff; 
        border: 1px solid #e0e0e0; 
        padding: 8px 20px; 
        font-size: 12px; 
        font-weight: 600; 
        color: #666; 
        cursor: pointer; 
        border-radius: 50px; 
        transition: all 0.3s;
        display: inline-flex;
        align-items: center;
        gap: 8px;
    }
    .btn-logout:hover {
        background: linear-gradient(135deg, #ff6b6b 0%, #ff4757 100%);
        color: #fff;
        border-color: transparent;
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(255, 71, 87, 0.3);
    }
    .btn-logout:hover i { transform: rotate(90deg); }

    /* [사이드 메뉴] */
    .side-menu-item {
        padding: 15px 20px;
        cursor: pointer;
        color: #444;
        font-size: 14px;
        border-left: 4px solid transparent;
        text-align: center;
        border-bottom: 1px solid #f9f9f9;
    }
    .side-menu-item:hover {
        background-color: #f0f7ff;
        color: #2a73ff;
    }
    .side-selected {
        background-color: #E3F2FD;
        color: #1E88E5;
        font-weight: bold;
        border-left: 4px solid #1E88E5;
    }

    /* [폼 테이블 및 리스트 스타일] */
    #table-wrap { width: 100%; margin-bottom: 30px; }
    .mainTable {
        width: 100%;
        border-collapse: collapse;
        margin-bottom: 20px;
    }
    .mainTable th, .mainTable td {
        padding: 12px 15px;
        border: 1px solid #eee;
        vertical-align: middle;
        font-size: 13px;
    }
    .mainTable th {
        background-color: #f8f9fa;
        font-weight: 600;
        width: 150px;
        text-align: left;
    }

    input[type="text"], select {
        width: 100%;
        padding: 8px;
        border: 1px solid #ddd;
        border-radius: 4px;
        font-size: 13px;
    }
    
    input[readonly] { background-color: #f9f9f9; color: #666; }

    /* [버튼 스타일] */
    .btn-wrap {
        margin-top: 30px;
        display: flex;
        justify-content: center;
        gap: 10px;
    }
    .btn {
        padding: 10px 30px;
        font-size: 14px;
        font-weight: 600;
        border-radius: 4px;
        border: none;
        transition: filter 0.2s;
        cursor: pointer;
    }
    .save-btn { background-color: #2196F3; color: #fff; }
    .cancel-btn { background-color: #ff4b4b; color: #fff; }
    .save-btn:hover, .cancel-btn:hover { filter: brightness(0.9); }

    /* 검색 및 파일선택 버튼 */
    .btn-add {
        padding: 6px 15px;
        background-color: #6c757d;
        color: #fff;
        border: none;
        border-radius: 4px;
        font-size: 13px;
        cursor: pointer;
    }
    .btn-add:hover { background-color: #5a6268; }

    .page-title {
        font-size: 20px;
        font-weight: 700;
        margin-bottom: 20px;
        padding-bottom: 15px;
        border-bottom: 2px solid #333;
    }
</style>
</head>

<body>
    <%@ include file="../common/admin_header.jsp" %>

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
            
            <div class="side-menu-item" onclick="location.href='${pageContext.request.contextPath}/admin_Image/product_main.jsp'">상품목록</div>
            <div class="side-menu-item" onclick="location.href='${pageContext.request.contextPath}/admin_Image/product_add.jsp'">상품등록</div>
            <div class="side-menu-item side-selected" onclick="location.href='${pageContext.request.contextPath}/admin_Image/product_update.jsp'">상품수정</div>
            <div class="side-menu-item" onclick="location.href='${pageContext.request.contextPath}/admin_Image/product_category.jsp'">카테고리설정</div>
        </aside>

        <div class="main-content-wrap">
            <main>
                <div class="page-title">상품 수정</div>
                
                <form id="updateForm" action="product_update_process.jsp" method="POST" enctype="multipart/form-data">
                    <input type="hidden" id="image_ID" name="image_ID">

                    <div id="table-wrap">
                        <table class="mainTable">
                            <colgroup>
                                <col style="width: 15%;">
                                <col style="width: 35%;">
                                <col style="width: 15%;">
                                <col style="width: 35%;">
                            </colgroup>
                            <tr>
                                <th>상품명 검색</th>
                                <td colspan="3">
                                    <div style="display: flex; gap: 10px;">
                                        <input type="text" id="search_title" style="width: 70%;" placeholder="검색할 상품명을 입력하세요"> 
                                        <input type="button" value="조회" id="btnSearch" class="btn-add">
                                    </div>
                                </td>
                            </tr>
                            <tr>
                                <th>상품명(수정)</th>
                                <td colspan="3">
                                    <input type="text" id="title" name="title" placeholder="상품명을 입력하세요">
                                </td>
                            </tr>
                            <tr>
                                <th>상품코드(ID)</th>
                                <td><input type="text" id="image_id_display" readonly></td>
                                <th>판매가격</th>
                                <td><input type="text" id="price" name="price"></td>
                            </tr>
                            <tr>
                                <th>확장자</th>
                                <td>
                                    <select id="extension" name="extension">
                                        <option value="JPG">JPG</option>
                                        <option value="PNG">PNG</option>
                                        <option value="PSD">PSD</option>
                                        <option value="AI">AI</option>
                                    </select>
                                </td>
                                <th>진열상태</th>
                                <td>
                                    <input type="radio" id="displayY" name="displayStatus" value="Y"> 진열함 &nbsp;&nbsp;
                                    <input type="radio" id="displayN" name="displayStatus" value="N"> 진열안함
                                </td>
                            </tr>
                            <tr>
                                <th>요약설명</th>
                                <td colspan="3"><input type="text" id="summary" name="summary"></td>
                            </tr>
                            <tr>
                                <th>카테고리 선택</th>
                                <td colspan="3">
                                    <select id="category_ID" name="category_ID" style="max-width: 300px;">
                                        <option value="">-- 분류를 선택하세요 --</option>
                                        <c:forEach var="cat" items="${categoryList}">
                                            <option value="${cat.categoryId}">${cat.categoryName}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>
                        </table>
                    </div>

                    <div id="table-wrap" style="margin-top: 30px;">
                        <table class="mainTable">
                            <colgroup>
                                <col style="width: 15%;">
                                <col style="width: 85%;">
                            </colgroup>
                            <tr>
                                <th>썸네일 이미지</th>
                                <td>
                                    <img id="thumbPreview" src="<c:url value='/common/images/cam.png'/>"
                                         style="width: 120px; height: 120px; display: block; margin-bottom: 10px; object-fit: contain; border: 1px solid #ddd; padding: 5px;">
                                    <input type="file" name="thumbFile" id="thumbFile" style="border:none; padding-left:0;">
                                </td>
                            </tr>
                            <tr>
                                <th>메인 이미지</th>
                                <td>
                                    <img id="mainPreview" src="<c:url value='/common/images/cam.png'/>"
                                         style="width: 120px; height: 120px; display: block; margin-bottom: 10px; object-fit: contain; border: 1px solid #ddd; padding: 5px;">
                                    <input type="hidden" id="mainUrl" name="mainUrl"> 
                                    <input type="button" value="파일 선택 (팝업)" id="btnAddMain" class="btn-add">
                                </td>
                            </tr>
                        </table>
                    </div>

                    <div class="btn-wrap">
                        <button type="button" id="btnSave" class="btn save-btn">수정 저장</button>
                        <button type="button" onclick="history.back()" class="btn cancel-btn">취소</button>
                    </div>
                </form>
            </main>
        </div>
    </div>

<script type="text/javascript">
$(function(){
    const contextPath = "/shopping_prj";

    /* ===============================
       공통 이미지 경로 보정 함수
    =============================== */
    function makeImagePath(path) {
        if (!path || path === "null") {
            return contextPath + "/common/images/cam.png";
        }
        if (path.startsWith("http")) return path;
        if (path.startsWith("/")) return contextPath + path;
        return contextPath + "/" + path;
    }

    /* ===============================
       1. 상품 조회
    =============================== */
    $("#btnSearch").on("click", function () {
        const title = $("#search_title").val().trim();
        if (!title) {
            alert("조회할 상품명을 입력하세요.");
            return;
        }

        $.ajax({
            url: "get_product_info_process.jsp",
            type: "GET",
            dataType: "json",
            data: { title },
            success: function (data) {
                if (data.result !== "success") {
                    alert("상품을 찾을 수 없습니다.");
                    return;
                }

                // 기본 정보 세팅
                $("#image_ID").val(data.image_ID);
                $("#image_id_display").val(data.image_ID);
                $("#title").val(data.title);
                $("#price").val(data.price);
                $("#extension").val(data.extension);
                $("#summary").val(data.summary);
                $("#category_ID").val(data.category_ID);

                if (data.displayStatus === "Y") {
                    $("#displayY").prop("checked", true);
                } else {
                    $("#displayN").prop("checked", true);
                }

                // 이미지 세팅
                const thumbSrc = makeImagePath(data.thumb_path);
                const mainSrc  = makeImagePath(data.main_path);

                $("#thumbPreview").attr("src", thumbSrc + "?t=" + Date.now());
                $("#mainPreview").attr("src", mainSrc + "?t=" + Date.now());

                // hidden 값 (저장용)
                $("#mainUrl").val(data.main_path);
            },
            error: function () {
                alert("서버 통신 오류");
            }
        });
    });

    /* ===============================
       2. 썸네일 변경 미리보기
    =============================== */
    $("#thumbFile").on("change", function(event) {
        const file = event.target.files[0]; 
        if (file) {
            if (!file.type.match('image.*')) {
                alert("이미지 파일만 선택 가능합니다.");
                return;
            }
            const reader = new FileReader();
            reader.onload = function(e) {
                $("#thumbPreview").attr("src", e.target.result);
            };
            reader.readAsDataURL(file);
        }
    });

    /* ===============================
       3. 메인 이미지 팝업
    =============================== */
    $("#btnAddMain").click(function() {
        var popupW = 900;
        var popupH = 650;
        var left = Math.ceil((window.screen.width - popupW)/2);
        var top = Math.ceil((window.screen.height - popupH)/2);
        
        window.open("imageDetail.jsp?imageType=main", "imgPopup", 
                    "width=" + popupW + ",height=" + popupH + ",left=" + left + ",top=" + top + ",scrollbars=yes");
    });

    /* ===============================
       4. 저장
    =============================== */
    $("#btnSave").on("click", function () {
        if (!$("#image_ID").val()) {
            alert("상품을 먼저 조회하세요.");
            return;
        }
        if ($("#title").val().trim() === "") {
            alert("상품명은 필수입니다.");
            return;
        }
        if (confirm("수정 내용을 저장하시겠습니까?")) {
            $("#updateForm").submit();
        }
    });
});

/* ===============================
   팝업에서 호출하는 이미지 업데이트 함수
=============================== */
function updateImage(type, url) {
    if (type !== "main") return;

    const contextPath = "/shopping_prj";
    if(!url) return;

    let cleanUrl = url;
    if (url.startsWith(contextPath)) {
        cleanUrl = url.substring(contextPath.length);
    }
    if (!cleanUrl.startsWith("/")) {
        cleanUrl = "/" + cleanUrl;
    }

    const finalSrc = contextPath + cleanUrl;

    $("#mainPreview").attr("src", finalSrc + "?t=" + Date.now());
    $("#mainUrl").val(url); 
}
</script>
</body>
</html>