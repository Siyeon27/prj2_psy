<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html>
<head>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
<meta charset="UTF-8">
<title>이미지 상세등록</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-sRIl4kxILFvY47J16cr9ZwB07vP4J8+LH7qKQnuqkuIAvNWLzeN8tE5YBujZqJLB" crossorigin="anonymous">
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/js/bootstrap.bundle.min.js" integrity="sha384-FKyoEForCGlyvwx9Hj09JcYn3nv7wiPVlz7YYwJrWVcXK/BmnVDxM+D2scQbITxI" crossorigin="anonymous"></script>
<style type="text/css">
 #wrap{  margin: 0px auto; width: 850px; min-height: 800px; margin-top: 50px} 	

/* 컨테이너 좌우 균등 분할 및 높이 조정 */
#container{ 
    display: flex; 
    gap: 30px;     
    min-height: 550px;	 
    padding: 20px 0;
}	

strong > label {
    display: block;
    font-size: 1.2em;
    margin-bottom: 15px;
    font-weight: bold;
}

/* 기본 버튼 스타일 */
.btn {
    padding: 10px 22px;
    font-size: 14px;
    border-radius: 6px;
    border: none;
    cursor: pointer;
    margin-left: 10px;
    font-weight: 600;
}

/* 왼쪽 이미지 업로드 영역 */
.upload-area {
    flex: 1;
    display: flex;
    align-items: center;
    justify-content: center;
    border: 2px dashed #ccc;
    border-radius: 10px;
    height: 250px;
    cursor: pointer;
    position: relative;
}
.upload-area img {
    max-width: 100%;
    max-height: 100%;
    object-fit: contain; 
    opacity: 0.8; 
    transition: opacity 0.3s;
}
.upload-area:hover { border-color: #007bff; }


/* 오른쪽 검색어 영역 */
.keyword-area {
    flex: 1;
    display: flex;
    flex-direction: column;
}
.keyword-area label {
    font-weight: bold;
    margin-bottom: 5px;
}

/* 버튼 */
.modal-buttons {
    text-align: right;
    margin-top: 20px;
}
.modal-buttons input {
    padding: 8px 18px;
    border: none;
    border-radius: 5px;
    cursor: pointer;
    margin-left: 5px;
    font-weight: bold;
}
.save-btn { background-color: #2a73ff; color: #fff; }
.cancel-btn { background-color: #ff4b4b; color: #fff; }
.save-btn:hover {  filter: brightness(0.85); }
.cancel-btn:hover {  filter: brightness(0.85); }

.btn-keyword-y { background-color: #007bff; color: white;}
.btn-keyword-c { background-color: #6c757d; color: white;}
.btn-keyword-y:hover {  filter: brightness(0.9); }
.btn-keyword-c:hover {  filter: brightness(0.9); }
 
.keyword-buttons {
    display: flex;
    gap: 10px;
    width: 100%;
    margin-bottom: 20px;
}

.keyword-buttons input {
    width: 50%;
    padding: 10px 0;
    box-sizing: border-box;
}

/* 키워드 리스트 영역 스타일 */
#keywordList {
    min-height: 150px; 
    border: 1px solid #ddd;
    border-radius: 5px;
    padding: 10px;
    background-color: #f8f9fa;
    margin-top: 10px; 
}

/* 키워드 태그 스타일 */
.keyword-tag {
    display: inline-block;
    background-color: #e2f0ff;
    border: 1px solid #b3d9ff;
    padding: 5px 10px;
    margin-right: 5px;
    margin-bottom: 5px;
    border-radius: 20px;
    cursor: pointer;
    font-size: 0.9em;
    color: #333;        
    font-weight: 500;  
}

/* 선택된 키워드 스타일 */
.keyword-tag.selected {
    background-color: #007bff; 
    color: #fff;             
    border-color: #0056b3;
}
</style>
<script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script>

<script type="text/javascript">


$(function(){
    // 1. 부모 창 정보 세팅 (필요한 경우)
    let parentCategoryFolder = "picture"; 
    if (window.opener && !window.opener.closed) {
        parentCategoryFolder = window.opener.$("#category_folder").val() || "picture";
    }
    
    // 2. 이미지 업로드 미리보기 로직
    $("#uploadArea").click(function() { $("#fileInput").trigger("click"); }); 
    
    $("#fileInput").change(function() {
        const file = this.files[0];
        if (file) {
            const reader = new FileReader();
            reader.onload = function(e) {
                $("#uploadImage").attr("src", e.target.result).css("opacity", 1);
            };
            reader.readAsDataURL(file);
        }
    });

    // 3. 키워드 추가/삭제 로직
    $("#btnAdd").click(function() {
        let keywordInput = $("#input_keyword").val().trim();
        if (keywordInput.length === 0) { alert("키워드를 입력해주세요."); return; }
        
        let keywords = keywordInput.split(/[, \s]+/).filter(k => k.length >= 1); 
        keywords.forEach(keywordText => {
            let isDuplicate = false;
            $("#keywordList .keyword-tag").each(function() {
                if ($(this).text() === keywordText) { isDuplicate = true; return false; }
            });
            if (!isDuplicate) {
                let keywordElement = $('<span class="keyword-tag"></span>').text(keywordText);
                keywordElement.click(function() { $(this).toggleClass("selected"); });
                $("#keywordList").append(keywordElement);
            }
        });
        updateKeywordCount();
        $("#input_keyword").val("");
    });
    
    $("#btnDel").click(function() {
        $("#keywordList .keyword-tag.selected").remove();
        updateKeywordCount();
    });
    
    // 4. [수정됨] 저장 버튼 클릭 시 DB 저장 대신 부모창으로 전달만 수행
    $("#btnSave").click(function(){
        const fileInput = $("#fileInput")[0];
        if (!fileInput.files || fileInput.files.length === 0) {
            alert("이미지 파일을 선택해주세요.");
            return;
        }

        const selectedFile = fileInput.files[0];

        // 키워드를 콤마로 연결
        let keywordArr = [];
        $("#keywordList .keyword-tag").each(function(){
            keywordArr.push($(this).text().trim());
        });
        const keywordsString = keywordArr.join(",");

        // [방법 A] 부모창 함수 호출하여 파일 객체와 키워드 전달
        if (window.opener && !window.opener.closed) {
            if (window.opener.updateImage) {
                // updateImage(타입, 파일명, 실제파일객체, 키워드문자열)
                window.opener.updateImage('main', selectedFile.name, selectedFile, keywordsString);
                alert("이미지와 키워드가 설정되었습니다. 상품 등록 창에서 저장을 완료해주세요.");
                window.close();
            } else {
                alert("부모 창의 수신 함수(updateImage)를 찾을 수 없습니다.");
            }
        } else {
            alert("부모 창이 닫혀 있습니다.");
        }
    });

    $("#btnCancel").click(function(){ window.close(); });
});
</script>

</head>
<body>
<div id="wrap">
    <form id="registerForm" action="image_upload_process.jsp" method="post" enctype="multipart/form-data">
    <div id="container">
		
		<div style="flex: 1; display: flex; flex-direction: column;">
            <strong><label>이미지 등록</label></strong>
            <div class="upload-area" id="uploadArea">
                <img src="<c:url value='/common/images/upload.png'/>" alt="업로드 아이콘" id="uploadImage">
            </div>
            <input type="file" name="uploadFile" id="fileInput" accept="image/*" style="display: none;">
            
            </div>

        <div class="keyword-area">
            <label>검색어 입력 (최소 1자)</label>
          <input type="text" id="input_keyword" placeholder="키워드를 입력해주세요." 
          	style="margin-bottom: 10px; height: 38px; padding: 8px; border-radius: 5px; border: 1px solid #ccc;">
            
            <div class="keyword-buttons">	
                <input type="button" value="추가" class="btn-keyword-y" id="btnAdd">
                <input type="button" value="삭제" class="btn-keyword-c" id="btnDel">
       		</div>

             <label>등록된 키워드 (클릭하여 선택/해제) 
                 <span id="keywordCount" style="font-weight: normal; color: #555;"></span>
             </label>
             <div id="keywordList"></div>
             
             <input type="hidden" name="keywords" id="keywords">
             
            
            <div class="modal-buttons">
                <input type="button" value="저장" class="save-btn" id="btnSave"> 
                <input type="button" value="취소" class="cancel-btn" id="btnCancel">
            </div>
        </div>
    </div>
    </form>
</div>
</body>
</html>