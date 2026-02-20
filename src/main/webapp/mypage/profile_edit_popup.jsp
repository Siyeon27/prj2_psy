<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>프로필 이미지 편집</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<link href="https://cdnjs.cloudflare.com/ajax/libs/cropperjs/1.5.13/cropper.min.css" rel="stylesheet">
<script src="https://cdnjs.cloudflare.com/ajax/libs/cropperjs/1.5.13/cropper.min.js"></script>

<style>
    body { margin: 0; padding: 0; font-family: 'Noto Sans KR', sans-serif; background-color: #fff; display: flex; justify-content: center; align-items: center; min-height: 100vh; }
    .edit-container { width: 100%; max-width: 800px; text-align: center; padding: 20px; box-sizing: border-box; }
    .page-title { font-size: 20px; font-weight: 700; color: #555; margin-bottom: 20px; }
    
    .crop-canvas { 
        width: 100%; max-width: 400px; height: 400px; 
        background-color: #333; margin: 0 auto 20px auto; 
        display: flex; justify-content: center; align-items: center; 
        overflow: hidden; 
    }
    
    .preview-img { max-width: 100%; display: block; opacity: 0; transition: opacity 0.3s; }
    
    .btn-row { display: flex; justify-content: center; gap: 10px; margin-bottom: 10px; }
    .btn-outline { padding: 8px 16px; background-color: #fff; border: 1px solid #3b82f6; color: #3b82f6; font-size: 14px; border-radius: 4px; cursor: pointer; }
    .btn-outline:hover { background-color: #f0f7ff; }
    .cropper-view-box, .cropper-face { border-radius: 50%; }
</style>
</head>
<body>

    <div class="edit-container">
        <h1 class="page-title">이미지 자르기</h1>

        <div class="crop-canvas">
            <img id="image" class="preview-img">
        </div>

        <div class="btn-row">
            <button type="button" class="btn-outline" onclick="rotate(-90)">↺ 회전</button>
            <button type="button" class="btn-outline" onclick="rotate(90)">↻ 회전</button>
        </div>

        <div class="btn-row">
            <button type="button" class="btn-outline" onclick="window.close()">취소</button>
            <button type="button" class="btn-outline" style="background:#3b82f6; color:white;" onclick="confirmCrop()">적용하기</button>
        </div>
    </div>

<script>
    let cropper;
    const image = document.getElementById('image');

    // [핵심 변경] 페이지 로드 시 실행
    window.addEventListener('DOMContentLoaded', function() {
        
        // 1. sessionStorage에서 부모가 저장해둔 이미지 꺼내기
        const storedImage = sessionStorage.getItem('tempCropImage');

        if (storedImage) {
            // 이미지 소스 설정
            image.src = storedImage;
            
            // 이미지가 로드되면 Cropper 붙이기
            image.onload = function() {
                image.style.opacity = 1; 
                initCropper();
            }
        } else {
            alert("이미지 데이터를 불러오지 못했습니다.");
            window.close();
        }
    });

    function initCropper() {
        if(cropper) cropper.destroy();

        cropper = new Cropper(image, {
            aspectRatio: 1,       // 1:1 비율
            viewMode: 1,
            dragMode: 'move',
            autoCropArea: 0.8,
            restore: false,
            guides: false,
            center: true,
            highlight: false,
            cropBoxMovable: false, 
            cropBoxResizable: false,
            toggleDragModeOnDblclick: false
        });
    }

    function rotate(degree) {
        if(cropper) cropper.rotate(degree);
    }

    function confirmCrop() {
        if (!cropper) return;

        // 크롭된 이미지 캔버스 생성
        const canvas = cropper.getCroppedCanvas({
            width: 300,
            height: 300,
            fillColor: '#fff',
            imageSmoothingEnabled: true,
            imageSmoothingQuality: 'high',
        });

        // Base64 변환
        const croppedDataUrl = canvas.toDataURL('image/jpeg', 0.9);

        // 부모창(my_info.jsp)으로 데이터 전송 및 미리보기 갱신
        if (window.opener && !window.opener.closed) {
            // 부모창의 함수 실행
            if (typeof window.opener.updateProfilePreview === 'function') {
                window.opener.updateProfilePreview(croppedDataUrl);
                
                // 사용한 임시 데이터 삭제 (메모리 정리)
                sessionStorage.removeItem('tempCropImage');
                
                window.close(); // 닫기
            } else {
                alert("부모창 함수(updateProfilePreview)를 찾을 수 없습니다.");
            }
        } else {
            alert("부모창이 닫혀있습니다.");
        }
    }
</script>

</body>
</html>