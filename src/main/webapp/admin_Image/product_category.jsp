<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="dto.CategoryDTO"%>
<%@ page import="dao.CategoryDAO"%>
<%@ page import="java.util.List"%>

<%
    // 카테고리 목록 조회
    CategoryDAO cDAO = CategoryDAO.getInstance();
    List<CategoryDTO> categoryList = cDAO.selectCategoryList();
    request.setAttribute("categoryList", categoryList);

    // [수정] 헤더에서 '상품관리'가 활성화되도록 "product"로 변경
    request.setAttribute("activeMenu", "product");
%>

<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta http-equiv="X-UA-Compatible" content="IE=edge">
<meta name="viewport" content="initial-scale=1.0">

<title>카테고리 설정</title>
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
        min-height: 600px; /* 카테고리 영역 높이 확보 */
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

    /* [카테고리 관리 전용 스타일] */
    .category-container { display: flex; gap: 30px; width: 100%; margin-top: 20px; }
    
    .left-panel { 
        width: 350px; 
        background: #fff; 
        border: 1px solid #ddd; 
        padding: 20px; 
        border-radius: 8px; 
    }
    
    .right-panel { 
        flex: 1; 
        background: #fff; 
        border: 1px solid #ddd; 
        padding: 30px; 
        border-radius: 8px; 
    }

    .category-list-box { 
        height: 450px; 
        overflow-y: auto; 
        border: 1px solid #eee; 
        margin-top: 15px; 
        border-radius: 4px; 
        background-color: #fafafa;
    }
    
    .category-item { 
        padding: 15px; 
        border-bottom: 1px solid #eee; 
        cursor: pointer; 
        display: flex; 
        justify-content: space-between; 
        align-items: center;
        transition: 0.2s;
        background: #fff;
    }
    .category-item:hover { background-color: #f0f7ff; }
    .category-item.active { 
        background-color: #e3f2fd; 
        border-left: 4px solid #2196F3; 
        font-weight: bold; 
        color: #1565C0;
    }

    /* 버튼 및 입력폼 스타일 */
    .btn-row { display: flex; justify-content: flex-end; gap: 10px; margin-top: 20px; }
    
    .btn-add-cat { 
        width: 100%; 
        padding: 10px; 
        background: #2196F3; 
        color: #fff; 
        border: none; 
        border-radius: 4px; 
        font-weight: bold; 
        cursor: pointer;
        transition: background 0.2s;
    }
    .btn-add-cat:hover { background: #1976D2; }

    .save-btn { background-color: #2196F3; color: #fff; padding: 10px 22px; border-radius: 4px; border: none; font-weight: 600; cursor: pointer; }
    .cancel-btn { background-color: #ff4b4b; color: #fff; padding: 10px 22px; border-radius: 4px; border: none; font-weight: 600; cursor: pointer; }
    .save-btn:hover, .cancel-btn:hover { filter: brightness(0.9); }

    input[type="text"] { width: 100%; border: 1px solid #ddd; padding: 10px; border-radius: 4px; font-size: 14px; }
    textarea { width: 100%; border: 1px solid #ddd; padding: 10px; border-radius: 4px; font-size: 14px; resize: none; }
    textarea[readonly] { background-color: #f9f9f9; color: #666; line-height: 1.6; }
    
    label { font-weight: bold; margin-bottom: 8px; display: block; color: #333; margin-top: 15px; }
    label:first-child { margin-top: 0; }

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
            <div class="side-menu-item" onclick="location.href='${pageContext.request.contextPath}/admin_Image/product_update.jsp'">상품수정</div>
            <div class="side-menu-item side-selected" onclick="location.href='${pageContext.request.contextPath}/admin_Image/product_category.jsp'">카테고리설정</div>
        </aside>

        <div class="main-content-wrap">
            <main>
                <div class="page-title">카테고리 설정</div>
                
                <div class="category-container">
                    <div class="left-panel">
                        <button type="button" id="btnNew" class="btn-add-cat"><i class="fas fa-plus"></i> 새 카테고리 추가</button>
                        <div class="category-list-box" id="categoryList">
                            <c:forEach var="cat" items="${categoryList}">
                                <div class="category-item" data-id="${cat.categoryId}" data-name="${cat.categoryName}">
                                    <span>${cat.categoryName}</span> 
                                    <small style="color:#888;">ID: ${cat.categoryId}</small>
                                </div>
                            </c:forEach>
                        </div>
                    </div>

                    <div class="right-panel">
                        <form id="categoryForm">
                            <input type="hidden" id="categoryId" name="categoryId">
                            
                            <label for="categoryName">카테고리 명칭</label>
                            <input type="text" id="categoryName" name="categoryName" placeholder="카테고리를 선택하거나 추가하세요.">
                            
                            <label for="productLinks">할당된 상품 리스트</label>
                            <textarea id="productLinks" rows="15" readonly placeholder="카테고리를 선택하면 상품 목록이 표시됩니다."></textarea>

                            <div class="btn-row">
                                <button type="button" id="btnSave" class="save-btn">저장</button>
                                <button type="button" id="btnDelete" class="cancel-btn">삭제</button>
                            </div>
                        </form>
                    </div>
                </div>
            </main>
        </div>
    </div>

<script>
$(function() {
    // 엔터키 저장 방지 및 트리거
    $("#categoryName").on("keydown", function(e) {
        if (e.keyCode === 13) { 
            e.preventDefault(); 
            $("#btnSave").click(); 
        }
    });

    // 1. 카테고리 클릭 시 상품 목록 AJAX 로드
    $(document).on("click", ".category-item", function() {
        $(".category-item").removeClass("active");
        $(this).addClass("active");

        const id = $(this).attr("data-id"); 
        const name = $(this).attr("data-name");

        $("#categoryId").val(id);
        $("#categoryName").val(name);

        // AJAX 통신
        $.ajax({
            url: "../admin_category/get_category_products.jsp", 
            type: "GET",
            data: { categoryId: id },
            dataType: "text", 
            success: function(res) {
                $("#productLinks").val(res.trim());
            },
            error: function() {
                $("#productLinks").val("상품 정보를 불러오는 중 오류가 발생했습니다.");
            }
        });
    });

    // 2. 신규 추가 모드
    $("#btnNew").click(function() {
        $(".category-item").removeClass("active");
        
        // 이미 신규 추가 행이 있다면 새로 만들지 않음
        if($("#categoryList [data-id='0']").length === 0) {
            const newItemHtml = `
                <div class="category-item active" data-id="0" data-name="새 카테고리">
                    <span>새 카테고리</span> <small style="color:#2196F3;">ID: NEW</small>
                </div>
            `;
            $("#categoryList").prepend(newItemHtml);
        } else {
            $("#categoryList [data-id='0']").addClass("active");
        }

        $("#categoryId").val("0"); 
        $("#categoryName").val("").attr("placeholder", "카테고리 이름을 입력하세요").focus();
        $("#productLinks").val("신규 카테고리에는 등록된 상품이 없습니다.");
    });

    // 3. 삭제 버튼 클릭 시
    $("#btnDelete").on("click", function() {
        const id = $("#categoryId").val();
        if(!id || id == "0") {
            alert("삭제할 카테고리를 선택하거나 저장된 카테고리만 삭제 가능합니다.");
            return;
        }
        
        if(confirm("정말 삭제하시겠습니까? \n(해당 카테고리의 상품은 '기타' 또는 미분류 처리될 수 있습니다.)")) {
            location.href = "../admin_category/category_process.jsp?mode=delete&categoryId=" + id;
        }
    });

    // 4. 저장 버튼 클릭 시
    $("#btnSave").on("click", function() {
        const name = $("#categoryName").val().trim();
        const id = $("#categoryId").val();
        
        if(!name) {
            alert("카테고리 이름을 입력하세요.");
            $("#categoryName").focus();
            return;
        }
        
        const mode = (id === "0" || id === "") ? "insert" : "update";
        const form = $("#categoryForm");
        
        form.attr("action", "../admin_category/category_process.jsp?mode=" + mode);
        form.attr("method", "POST");
        form.submit();
    });
});
</script>
</body>
</html>