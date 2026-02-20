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

<title>상품등록</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">

<link href="https://www.crowdpic.net/boot/bootstrap/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css">
<script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script>

<style type="text/css">
    /* [공통 레이아웃] comment.jsp 기준 */
    * { box-sizing: border-box; }
    body { font-family: 'Noto Sans KR', sans-serif; margin: 0; padding: 0; background-color: #F5F6F8; padding-top: 50px; }
    
    #wrap { display: flex; min-height: 100vh; }

    /* [사이드바 스타일] comment.jsp와 동일하게 통일 */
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
        margin-left: 240px; /* 사이드바 너비만큼 여백 */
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

    /* [프로필 영역] comment.jsp와 동일 */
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

    /* [로그아웃 버튼] comment.jsp와 동일 */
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

    /* [폼 테이블 스타일] */
    #table-wrap { width: 100%; margin-bottom: 30px; }
    .mainTable, .product-list {
        width: 100%;
        border-collapse: collapse;
        margin-bottom: 20px;
    }
    .mainTable th, .mainTable td, .product-list th, .product-list td {
        padding: 12px 15px;
        border: 1px solid #eee;
        vertical-align: middle;
        font-size: 13px;
    }
    .mainTable th, .product-list th {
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

    /* [라디오 버튼 그룹] */
    .radio-group { padding: 5px 0; }
    .radio-group input[type="radio"] { display: none; }
    .radio-label {
        display: inline-block;
        padding: 6px 15px;
        margin-right: 5px;
        border: 1px solid #ddd;
        border-radius: 20px;
        cursor: pointer;
        background: #fff;
        font-size: 13px;
        transition: all 0.2s;
    }
    .radio-group input[type="radio"]:checked + .radio-label {
        background: #2196F3;
        color: #fff;
        border-color: #2196F3;
    }

    /* [하단 버튼 영역] */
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
    }
    .save-btn { background-color: #2196F3; color: #fff; }
    .cancel-btn { background-color: #ff4b4b; color: #fff; }
    .save-btn:hover, .cancel-btn:hover { filter: brightness(0.9); }

    /* [이미지 추가 버튼] */
    .btn-add {
        padding: 6px 15px;
        background-color: #6c757d;
        color: #fff;
        border: none;
        border-radius: 4px;
        font-size: 13px;
        cursor: pointer;
    }
    .image-guide { color: #888; display: block; margin-top: 5px; font-size: 12px; }
    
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
            <div class="side-menu-item side-selected" onclick="location.href='${pageContext.request.contextPath}/admin_Image/product_add.jsp'">상품등록</div>
            <div class="side-menu-item" onclick="location.href='${pageContext.request.contextPath}/admin_Image/product_update.jsp'">상품수정</div>
            <div class="side-menu-item" onclick="location.href='${pageContext.request.contextPath}/admin_Image/product_category.jsp'">카테고리설정</div>
        </aside>

        <div class="main-content-wrap">
            <main>
                <div class="page-title">상품 등록</div>
                
                <form id="registForm" action="product_regist_process.jsp" method="POST" enctype="multipart/form-data">
                    <div id="table-wrap">
                        <table class="mainTable">
                            <colgroup>
                                <col style="width: 15%;">
                                <col style="width: 35%;">
                                <col style="width: 15%;">
                                <col style="width: 35%;">
                            </colgroup>
                            <tr>
                                <th>상품명</th>
                                <td><input type="text" name="productName" id="productName"></td>
                                <th>상품코드</th>
                                <td><input type="text" name="productCode"></td>
                            </tr>
                            <tr>
                                <th>판매가격</th>
                                <td><input type="text" name="price"></td>
                                <th>확장자</th>
                                <td>
                                    <select name="extension">
                                        <option value="">전체</option>
                                        <option value="JPG">JPG</option>
                                        <option value="PNG">PNG</option>
                                        <option value="PSD">PSD</option>
                                        <option value="AI">AI</option>
                                    </select>
                                </td>
                            </tr>
                            <tr>
                                <th>요약설명</th>
                                <td colspan="3"><input type="text" name="summary"></td>
                            </tr>
                            <tr>
                                <th>진열상태</th>
                                <td colspan="3">
                                    <div class="radio-group">
                                        <input type="radio" id="displayY" name="displayStatus" value="Y" checked>
                                        <label for="displayY" class="radio-label">진열함</label>
                                        
                                        <input type="radio" id="displayN" name="displayStatus" value="N">
                                        <label for="displayN" class="radio-label">진열안함</label>
                                    </div>
                                </td>
                            </tr>
                            <tr>
                                <th>카테고리 선택</th>
                                <td colspan="3">
                                    <select name="category" id="categorySelect" onchange="updateFolderName()" style="max-width: 300px;">
                                        <option value="">-- 분류를 선택하세요 --</option>
                                        <c:forEach var="cat" items="${categoryList}">
                                            <option value="${cat.categoryId}">${cat.categoryName}</option>
                                        </c:forEach>
                                    </select>
                                    <input type="hidden" name="category_folder" id="category_folder">
                                </td>
                            </tr>
                        </table>
                    </div>

                    <div id="table-wrap">
                        <table class="product-list">
                            <colgroup>
                                <col style="width: 15%;">
                                <col style="width: 85%;">
                            </colgroup>
                            <tbody>
                                <tr>
                                    <th>썸네일 이미지</th>
                                    <td>
                                        <img id="thumbPreview" src="<c:url value='/common/images/cam.png'/>"
                                             style="width: 120px; height: 120px; display: block; margin-bottom: 10px; object-fit: contain; border: 1px solid #ddd; padding: 5px;">
                                        <input type="file" id="thumbFile" name="thumbFile" accept="image/*" style="border:none; padding-left:0;">
                                        <small class="image-guide">※ 썸네일 이미지를 직접 업로드해주세요.</small>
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
                            </tbody>
                        </table>
                    </div>
                    
                    <input type="hidden" name="keywords" id="keywords">
                    <div class="btn-wrap">
                        <button type="submit" class="btn save-btn">상품 등록</button>
                        <button type="button" class="btn cancel-btn" onclick="history.back()">취소</button>
                    </div>
                </form>
            </main>
        </div>
    </div>

<script type="text/javascript">
// [전역 변수] 팝업에서 넘겨받을 파일 객체와 키워드를 저장
let selectedMainFile = null; 

/**
 * 1. 엔터키 전송 방지
 */
$(document).on("keydown", "input", function(e) {
    if (e.keyCode === 13) {
        e.preventDefault();
        return false;
    }
});

/**
 * 2. 카테고리 선택 시 폴더명 hidden 필드 업데이트
 */
function updateFolderName() {
    const categoryId = $("#categorySelect").val();
    let folderName = "etc"; 

    switch(String(categoryId)) {
        case "1": folderName = "picture"; break;
        case "2": folderName = "template"; break;
        case "3": folderName = "illust"; break;
        case "4": folderName = "3d"; break;
        case "5": folderName = "icon"; break;
        default: folderName = "etc";
    }

    $("#category_folder").val(folderName);
    console.log("매핑된 폴더명 확인:", folderName); 
}

/**
 * 3. 팝업창(imageDetail.jsp)에서 호출하는 데이터 수신 함수
 */
 function updateImage(type, fileName, fileObj, keywords) {
    if(type === 'main') {
        selectedMainFile = fileObj; // 파일 객체 보관
        
        // [중요] 팝업에서 넘어온 "사과,바나나" 문자열을 hidden 필드에 넣음
        $("#keywords").val(keywords); 
        console.log("전달받은 키워드:", keywords); // 확인용

        // 미리보기 로직
        if (fileObj) {
            const reader = new FileReader();
            reader.onload = function(e) {
                $("#mainPreview").attr("src", e.target.result).show();
            }
            reader.readAsDataURL(fileObj);
        }
    }
}

$(function(){
    let isNameChecked = false;

    // 상품명 중복 체크 로직
    $("input[name='productName']").on("blur", function() {
        const productName = $(this).val().trim();
        if(productName === "") return;
        $.ajax({
            url: "check_product_name.jsp",
            type: "POST",
            data: { "productName": productName },
            success: function(response) {
                if(response.trim() === "exists") {
                    alert("이미 사용 중인 상품명입니다.");
                    isNameChecked = false;
                } else {
                    isNameChecked = true;
                }
            }
        });
    });

    // 4. 썸네일 직접 선택 시 미리보기
    $("#thumbFile").on("change", function(event) {
        const file = event.target.files[0];
        if (file) {
            const reader = new FileReader();
            reader.onload = function(e) { 
                $("#thumbPreview").attr("src", e.target.result).show(); 
            }
            reader.readAsDataURL(file);
        }
    });

    // 5. 메인 이미지 팝업 열기 버튼 
    $("#btnAddMain").on("click", function() { 
        const popupW = 900;
        const popupH = 650;
        const left = (window.screen.width / 2) - (popupW / 2) + window.screenLeft;
        const top = (window.screen.height / 2) - (popupH / 2) + window.screenTop;
        const options = "width=" + popupW + ",height=" + popupH + ",left=" + left + ",top=" + top + ",scrollbars=yes,resizable=yes";

        const popup = window.open("imageDetail.jsp?imageType=main", "imgPopup", options);
        if (!popup || popup.closed || typeof popup.closed == 'undefined') {
            alert('브라우저 팝업 차단 설정으로 인해 창을 열 수 없습니다.');
        } else {
            popup.focus();
        }
    });

    // 6. [핵심] 최종 저장 버튼 클릭 (유효성 검사 및 FormData 전송)
    $("#registForm").on("submit", function(e) {
        e.preventDefault(); 

        // [유효성 검사 1] 필수 텍스트값
        if($("#productName").val().trim() === "") { alert("상품명을 입력해주세요."); return false; }
        if($("input[name='price']").val().trim() === "") { alert("가격을 입력해주세요."); return false; }
        if(!$("#categorySelect").val()) { alert("카테고리를 선택해주세요."); return false; }

        // [유효성 검사 2] 확장자 선택 확인
        const extSelect = $("select[name='extension']").val(); 
        if(extSelect === "") {
            alert("확장자를 선택해주세요.");
            return false;
        }

        // [유효성 검사 3] 썸네일 파일 누락 확인
        const thumbFileValue = $("#thumbFile").val(); 
        if(!thumbFileValue || thumbFileValue === "") {
            alert("썸네일 이미지를 추가해주세요.");
            $("#thumbFile").focus();
            return false;
        }

        // [유효성 검사 4] 메인 이미지(팝업) 누락 확인
        if(!selectedMainFile) {
            alert("메인 이미지를 설정해주세요.");
            return false;
        }

        // [유효성 검사 5] 실제 파일과 선택한 확장자 일치 여부 (옵션)
        const mainExt = selectedMainFile.name.split('.').pop().toUpperCase();
        if(extSelect !== "전체" && extSelect !== "" && extSelect !== mainExt) {
            alert("선택하신 확장자(" + extSelect + ")와 실제 파일(" + mainExt + ")이 다릅니다.");
            return false;
        }

        // FormData 생성 및 데이터 추가
        const formData = new FormData(this);
        const folderValue = $("#category_folder").val() || "etc";
        
        formData.append("category_folder", folderValue); // 폴더명 명시적 추가
        formData.append("uploadFile", selectedMainFile); // 팝업에서 받은 실제 파일객체 추가

        $.ajax({
            url: "product_regist_process.jsp",
            type: "POST",
            data: formData,
            processData: false,
            contentType: false,
            success: function(res) {
                alert("상품이 성공적으로 등록되었습니다.");
                location.href = "product_main.jsp";
            },
            error: function() {
                alert("서버 통신 중 오류가 발생했습니다.");
            }
        });
    });
});
</script>
</body>
</html>