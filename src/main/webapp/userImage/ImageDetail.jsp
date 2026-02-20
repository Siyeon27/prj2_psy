<%@page import="service.DownloadService"%>
<%@page import="dto.CommentDTO"%>
<%@page import="service.CommentService"%>
<%@page import="java.util.List"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page import="service.ImageService, dto.ImageDTO, dao.LoginDAO, dto.MemberDTO" %>
<%@ page import="java.io.File" %> 

<%
    String ctx = request.getContextPath();
    // URL에서 imageId 가져오기
    String idParam = request.getParameter("id");
    String loginId = (String) session.getAttribute("loginId"); // 세션 아이디
   
    int myPoint = 0;
    int likeCount = 0;
    boolean isLiked = false;
    int downloadCount = 0;
    int myDownloadId = 0;
    
    // 실제 파일 용량을 담을 변수
    long realFileSize = 0;

    if (idParam != null && !idParam.isEmpty()) {
        int imageId = Integer.parseInt(idParam);
        
        // 1. 이미지 및 댓글 정보 조회
        ImageService service = ImageService.getInstance();
        ImageDTO image = service.getImageDetail(imageId);
        pageContext.setAttribute("image", image);
        
        // DB 값이 아닌 실제 파일 용량 계산 로직
        if(image != null && image.getFileUrl() != null) {
            String realPath = application.getRealPath(image.getFileUrl());
            File realFile = new File(realPath);
            
            if(realFile.exists()) {
                realFileSize = realFile.length(); // 실제 파일 크기 (byte)
            } else {
                realFileSize = image.getFileSize(); // 파일이 없으면 DB값 사용 (fallback)
            }
        }
        pageContext.setAttribute("realFileSize", realFileSize);
        
        // 댓글 조회
        CommentService cService = new CommentService();
        List<CommentDTO> commentList = cService.getCommentsByImage(imageId);
        pageContext.setAttribute("commentList", commentList);
   
        // 2. 좋아요 정보 조회 
        service.WishService wService = new service.WishService();
        likeCount = wService.getWishCount(imageId);
        
        // 3. 다운로드 정보 조회 
        DownloadService dService = new DownloadService();
        downloadCount = dService.getDownloadCount(imageId);

        // 4. 로그인 사용자 정보 통합 조회 (포인트, 좋아요여부, 구매여부)
        if(loginId != null) {
            // 회원 포인트
            LoginDAO memberDao = LoginDAO.getInstance();
            MemberDTO member = memberDao.getMemberById(loginId);
            if(member != null) myPoint = member.getCurrentCredit();
            
            // 내 좋아요 여부
            isLiked = wService.isLiked(loginId, imageId);
            
            // 내 구매 여부
            dao.DownloadDAO dDao = dao.DownloadDAO.getInstance();
            myDownloadId = dDao.checkValidDownload(loginId, imageId);
        }
        
        // 화면 전달
        pageContext.setAttribute("likeCount", likeCount);
        pageContext.setAttribute("isLiked", isLiked);
        pageContext.setAttribute("downloadCount", downloadCount);
        pageContext.setAttribute("myDownloadId", myDownloadId);
    }
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>상품 상세 - 디자인 템플릿</title>

<link href="https://maxcdn.bootstrapcdn.com/bootstrap/3.3.7/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css">
<script src="https://code.jquery.com/jquery-3.6.4.min.js"></script>
<script src="https://maxcdn.bootstrapcdn.com/bootstrap/3.3.7/js/bootstrap.min.js"></script>

<style>
/* 1. 레이아웃 & 기본 스타일  */
.detail-container {width: 1200px !important; margin: 30px auto; padding-bottom: 50px;}
.detail-container .row {display: flex !important; align-items: flex-start !important;}
.col-md-8 {width: 800px !important; flex: 0 0 800px !important; }

.info-box {
	width: 400px !important;
	flex: 0 0 400px !important;
	padding-left: 30px;
}

.img-frame {
	background-color: #f9f9f9;
	text-align: center;
	border: 1px solid #eee;
	padding: 30px;
	border-radius: 8px;
	min-height: 500px;
}

/* 워터마크를 감싸는 컨테이너 */
.watermark-wrapper {
    position: relative;
    display: inline-block;
    overflow: hidden;
    user-select: none;
}

.watermark-pattern-layer {
    position: absolute;
    top: -50%;
    left: -50%;
    width: 200%;
    height: 200%;
    transform: rotate(-30deg);
    background-image: url('<%=ctx%>/common/images/watermark.png');
    background-repeat: repeat;
    background-size: 250px auto; 
    opacity: 0.2;
    pointer-events: none;
    z-index: 10;
}

.watermark-center-layer {
    position: absolute;
    top: 50%;
    left: 50%;
    transform: translate(-50%, -50%);
    width: auto !important;
    height: auto !important;
    max-width: 75% !important;
    max-height: 75% !important;
    opacity: 0.6 !important; 
    pointer-events: none;
    z-index: 20;
    -webkit-user-drag: none;
}

.img-frame img {
	display: block;
	max-width: 100%;
	max-height: 600px;
	box-shadow: 0 5px 15px rgba(0, 0, 0, 0.05);
}

/* 2. 좋아요 및 태그 영역 */
.action-row {
	display: flex;
	justify-content: space-between;
	align-items: center;
	padding: 15px 0;
	border-top: 1px solid #eee;
}

.btn-like {
	background: #fff;
	border: 1px solid #ddd;
	color: #555;
	padding: 8px 15px;
	border-radius: 30px;
	font-weight: bold;
	cursor: pointer;
	transition: 0.2s;
	display: flex;
	align-items: center;
	gap: 5px;
}

.btn-like i {color: #ccc; font-size: 16px; transition: 0.2s; }
.btn-like.active { border-color: #ff6b6b; color: #ff6b6b;}
.btn-like.active i {color: #ff6b6b;}
.btn-like:hover { border-color: #ff6b6b;color: #ff6b6b;}
.btn-like:hover i {color: #ff6b6b;}

/* 3. 우측 정보 카드 디자인 */
.info-card {
	border: 1px solid #ddd;
	padding: 30px;
	background: #fff;
	border-radius: 8px;
	box-shadow: 0 2px 10px rgba(0, 0, 0, 0.03);
    padding-bottom: 20px !important;
}

.stats-row {
	display: flex;
	justify-content: space-between;
	align-items: center;
	margin-bottom: 25px;
	color: #555;
	border-bottom: 1px solid #eee;
	padding-bottom: 20px;
}

.stats-item {
	text-align: center;
	flex: 1;
	position: relative;
}

.stats-item:not(:last-child)::after {
	content: "";
	position: absolute;
	right: 0;
	top: 10%;
	height: 80%;
	border-right: 1px solid #eee;
}

.stats-item i {
	display: block;
	font-size: 20px;
	margin-bottom: 8px;
	color: #bbb;
}

.stats-item span {
	font-weight: bold;
	color: #333;
	font-size: 15px;
}

.license-badge {
	display: inline-block;
	background-color: #333;
	color: #fff;
	padding: 6px 12px;
	font-size: 12px;
	font-weight: bold;
	margin-bottom: 15px;
}

.product-title {
	font-size: 20px;
	font-weight: bold;
	color: #333;
	margin-bottom: 20px;
	border-bottom: 2px solid #333;
	padding-bottom: 15px;
}

.spec-list {
	font-size: 13px;
	color: #666;
	line-height: 2.2;
	margin-bottom: 30px;
}

.spec-label {
	color: #999;
	display: inline-block;
	width: 60px;
}

/* 4. 가격 및 구매/다운로드 버튼 */
.price-area {text-align: right; margin-bottom: 10px;}
.price-text {font-size: 28px; font-weight: 900; color: #333;}

.btn-purchase {
	width: 100%;
	background-color: #338fed;
	color: white;
	border: none;
	padding: 15px 0;
	font-size: 18px;
	font-weight: bold;
	border-radius: 4px;
	transition: 0.2s;
}

.btn-download {
	width: 100%;
	background-color: #ff6b6b;
	color: white;
	border: none;
	padding: 15px 0;
	font-size: 18px;
	font-weight: bold;
	border-radius: 4px;
	transition: 0.2s;
}

.btn-purchase:hover {background-color: #2779bd;}
.btn-download:hover {background-color: #ff5252; color: white;}

.copyright-note {
    clear: both;
    text-align: center;
    color: #999;
    font-size: 13px;
    margin-top: 15px; 
    padding-top: 15px;
    border-top: 1px solid #f5f5f5;
}

/* 5. 댓글 및 기타  */
.tag-badge {
	display: inline-block;
	background: #fff;
	border: 1px solid #ddd;
	color: #666;
	padding: 5px 12px;
	border-radius: 20px;
	margin-right: 5px;
	font-size: 13px;
	text-decoration: none;
}

.comment-area {margin-top: 50px;}
.comment-input-box {
	display: flex;
    gap: 10px;
    margin-bottom: 20px;
    align-items: center;
}

.comment-input-box input {
	width: 1050px !important; 
    flex: none !important;
    padding: 10px;
    border: 1px solid #ddd;
    border-radius: 4px;
    outline: none;
    transition: border-color 0.2s;
}

.comment-input-box input:focus {
    border-color: #338fed;
}

.btn-comment {
	background: #fff;
	border: 1px solid #ddd;
	padding: 10px 20px;
	border-radius: 30px;
}

.comment-actions {float: right;
    position: relative;
    z-index: 5;
}

.comment-actions a {
   font-size: 14px !important;
    padding: 4px 10px;
    border: 1px solid #eee;
    border-radius: 4px;
    background-color: #fcfcfc;
    color: #888 !important;
    text-decoration: none !important;
    transition: all 0.2s ease;
    margin-left: 5px;
    display: inline-block;
}

.comment-actions a:hover {
    background-color: #f0f0f0;
    color: #338fed !important;
    border-color: #338fed;
}

.edit-box {
    display: flex;
    gap: 8px;
    margin-top: 5px;
}
.edit-input {
    flex: 1;
    padding: 5px 10px;
    border: 1px solid #338fed;
    border-radius: 4px;
    outline: none;
}
.btn-save { color: #338fed !important; font-weight: bold; }
.btn-cancel { color: #999 !important; }

/* 6. 모달 스타일  */
.custom-modal-body {padding: 40px 20px; text-align: center;}

.custom-modal-title {
	font-size: 16px;
	margin-bottom: 30px;
	line-height: 1.6;
	color: #333;
}

.price-highlight {
	font-weight: 900;
	font-size: 22px;
	color: #333;
}

.modal-btn-group {
	display: flex;
	gap: 10px;
	justify-content: center;
}

.modal-btn {
	width: 120px;
	padding: 10px 0;
	border-radius: 4px;
	font-weight: bold;
	background: #fff;
	border: 1px solid #338fed;
	color: #338fed;
	transition: 0.2s;
}

.modal-btn.confirm {background: #338fed; color: #fff;}

.btn-inquiry {
    display: block !important;
    width: 80px !important;
    margin: 8px auto 0 !important;
    background-color: #fff;
    color: #ccc;
    border: 1px solid #eee;
    padding: 3px 0;
    font-size: 11px !important;
    font-weight: normal;
    border-radius: 4px;
    transition: 0.2s;
    text-align: center;
}

.btn-inquiry:hover {
    background-color: #fcfcfc;
    color: #338fed !important;
    border-color: #338fed;
}
</style>

</head>

<script>
    var currentPrice = ${image.price != null ? image.price : 0};  // 상품 가격
    var userPoint = <%=myPoint%>;      // 내 포인트
    var loginId = "<%=loginId%>";      // 로그인 아이디

    window.onload = function() {
        console.log("페이지 로드 및 이미지 보호 기능 활성화");
        
        // 이미지 영역 우클릭 및 드래그 방지
        const watermarkArea = document.querySelector('.watermark-wrapper');
        if(watermarkArea) {
            watermarkArea.oncontextmenu = function() {
                alert("무단 복제 및 도용을 금지합니다.");
                return false;
            };
            watermarkArea.ondragstart = function() { return false; };
        }
    };
    
    // ★★★ [핵심 수정] 로그인 체크 시 현재 URL을 함께 전달 ★★★
    function checkLogin() {
        if (!loginId || loginId === "null" || loginId === "") {
            alert("로그인이 필요한 서비스입니다.");
            
            // 현재 보고 있는 페이지의 전체 주소 (파라미터 포함) 가져오기
            var currentUrl = window.location.href;
            
            // 특수문자 등이 포함될 수 있으므로 인코딩
            var encodedUrl = encodeURIComponent(currentUrl);
            
            // returnUrl 파라미터를 붙여서 로그인 페이지로 이동
            location.href = "<%=ctx%>/login/login.jsp?returnUrl=" + encodedUrl;
            return false;
        }
        return true;
    }
   
    
    // 구매 로직
    function checkPurchase() {
    	if (!checkLogin()) return; // 로그인 안되어 있으면 checkLogin에서 이동 처리함
    	
        if (userPoint < currentPrice) {
            if (confirm("충전금이 부족합니다. 충전 페이지로 이동하시겠습니까?")) {
                location.href = "<%=ctx%>/payment/payment.jsp";
            }
            return;
        }
        $("#modalPriceText").text(currentPrice.toLocaleString() + "원");
        $("#purchaseModal").modal('show');
    }

    // 모달창에서 '구매하기' 최종 클릭 시
    function realPurchase() {
        $.ajax({
            type: "POST",
            url: "PurchaseAction.jsp",
            data: { imageId: "${image.imageId}" },
            success: function(response) {
                var data = response.trim().split("|");
                
                if (data[0] === "success") {
                    var downloadId = data[1];
                    
                    $("#purchaseModal").modal('hide');
                    
                    var btn = $("#mainBtn");
                    btn.removeClass("btn-purchase").addClass("btn-download").text("다운로드");
                    btn.attr("onclick", "downloadFile(" + downloadId + ")");
                    
                    userPoint = userPoint - currentPrice;
                    $(".header-point-text").text(userPoint.toLocaleString() + "원");
                    
                    alert("구매가 완료되었습니다! 이제 다운로드가 가능합니다.");
                } else if (response === "insufficient_points") {
                    alert("충전금이 부족합니다.");
                } else {
                    alert("구매 처리 중 오류가 발생했습니다.");
                }
            }
        });
    }

    // 실제 파일 다운로드 실행
    function downloadFile(downloadId) {
        location.href = "FileDownloadAction.jsp?downloadId=" + downloadId;
    }
    
    function moveInquiry() {
    	if (!checkLogin()) return;
    	 location.href = "<%=ctx%>/inquiry_write.jsp?imgId=${image.imageId}"
    }
    
    // 댓글 관련 로직
    function sendCommentData(action, content, commentId) {
    	if (!checkLogin()) return;
        
        var $form = $('<form action="CommentAction.jsp" method="post"></form>');
        $form.append('<input type="hidden" name="imageId" value="${image.imageId}">');
        $form.append('<input type="hidden" name="action" value="' + action + '">');
        $form.append('<input type="hidden" name="content" value="' + content + '">');
        if(commentId) $form.append('<input type="hidden" name="commentId" value="' + commentId + '">');
        
        $form.appendTo('body').submit();
    }

    function submitComment() {
        var content = $("#commentContent").val();
        if (!content) return alert("내용을 입력해주세요.");
        sendCommentData('insert', content);
    }

    function deleteComment(commentId) {
        if (confirm("삭제하시겠습니까?")) sendCommentData('delete', '', commentId);
    }

    function editComment(commentId, oldContent) {
        var $contentP = $("#content-" + commentId);
        $("#actions-" + commentId).hide();

       var html = '<div class="edit-box">' +
                   '<input type="text" id="edit-input-' + commentId + '" class="edit-input" value="' + oldContent + '">' +
                   '<div class="comment-actions">' +
                   '    <a href="javascript:void(0);" class="btn-save" onclick="saveEdit(' + commentId + ')">저장</a>' +
                   '    <a href="javascript:void(0);" class="btn-cancel" onclick="cancelEdit(' + commentId + ', \'' + oldContent + '\')">취소</a>' +
                   '</div>' +
                   '</div>';
        
        $contentP.html(html);
        $("#edit-input-" + commentId).focus();
    }
    
    function saveEdit(commentId) {
        var newContent = $("#edit-input-" + commentId).val();
        if (!newContent) return alert("내용을 입력해주세요.");
        sendCommentData('update', newContent, commentId);
    }

    function cancelEdit(commentId, oldContent) {
        $("#content-" + commentId).html(oldContent);
        $("#actions-" + commentId).show();
    }
    
    // 좋아요(찜) 토글 로직
    function toggleLike() {
    	if (!checkLogin()) return;
        
        $.ajax({
            type: "POST",
            url: "WishAction.jsp",
            data: { imageId: "${image.imageId}" },
            success: function(response) {
                var data = response.trim().split("|");
                var status = data[0]; 
                var count = data[1];  
                
                $("#likeCountDisplay").text(count);
                
                var $btn = $("#btnLike");
                var $icon = $btn.find("i");
                
                if (status === "add") {
                    $btn.addClass("active");
                    $icon.removeClass("far").addClass("fas");
                } else {
                    $btn.removeClass("active");
                    $icon.removeClass("fas").addClass("far");
                }
            }
        });
    }
</script>

<body>
    <jsp:include page="/common/header.jsp"/>

    <div class="detail-container container">
        <div class="row">
            <div class="col-md-8">
				<div class="img-frame">
					<div class="watermark-wrapper">
						<img src="<%=ctx%>${image.thumbnailUrl}" alt="${image.title}"
							class="main-product-image">

						<div class="watermark-pattern-layer"></div>

						<img src="<%=ctx%>/common/images/watermark.png"
							class="watermark-center-layer" alt="watermark center">
					</div>
				</div>

				<div class="action-row">
                    <div class="tag-area">
                        <c:forEach var="tag" items="${image.keywords}"> 
                            <a href="<%=ctx%>/userImage/ImageSearch.jsp?keyword=${tag}" class="tag-badge">#${tag}</a>
                        </c:forEach>
                    </div>

                    <button type="button" id="btnLike" class="btn-like ${isLiked ? 'active' : ''}" onclick="toggleLike()">
                        <i class="${isLiked ? 'fas' : 'far'} fa-heart"></i>
                        <span id="txtLike">좋아요</span>
                    </button>
                </div>
            </div>

            <div class="col-md-4 info-box">
                <div class="info-card">
                    <div class="stats-row">
                        <div class="stats-item">
                            <i class="far fa-eye"></i> <span>${image.views}</span><br>Views
                        </div>
                        <div class="stats-item">
                            <i class="fas fa-download"></i> <span>${downloadCount}</span><br>Downloads
                        </div>
                        <div class="stats-item">
                            <i class="far fa-heart"></i> <span id="likeCountDisplay">${likeCount}</span><br>Like
                        </div>
                    </div>

                    <div class="license-badge">일반 라이선스 구매</div>
                    <div class="product-title">${image.title}</div>

                    <div class="spec-list">
                        <div><span class="spec-label">확장자</span> <strong>${image.extension}</strong></div>
                        <div>
                            <span class="spec-label">용량</span>
                            <c:choose>
                                <c:when test="${realFileSize == null || realFileSize == 0}">
                                    0 MB
                                </c:when>
                                <c:when test="${realFileSize < 1048576}">
                                    <fmt:formatNumber value="${realFileSize / 1024.0}" pattern="#,##0.0" /> KB
                                </c:when>
                                <c:otherwise>
                                    <fmt:formatNumber value="${realFileSize / 1024.0 / 1024.0}" pattern="#,##0.00" /> MB
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <div><span class="spec-label">설명</span> ${not empty image.summary ? image.summary : '등록된 설명이 없습니다.'}</div>
                    </div>
                    <div class="price-area">
                         <span class="price-text">₩ <fmt:formatNumber value="${image.price}" pattern="#,###" /></span>
                    </div>

                    <c:choose>
                        <c:when test="${myDownloadId > 0}">
                            <button type="button" id="mainBtn" class="btn-download" onclick="downloadFile(${myDownloadId})">다운로드</button>
                        </c:when>
                        <c:otherwise>
                            <button type="button" id="mainBtn" class="btn-purchase" onclick="checkPurchase()">구매하기</button>
                        </c:otherwise>
                    </c:choose>


					<div class="copyright-note">
						<i class="fas fa-check-circle"></i> 상업적 사용 가능 (비상업적 포함)
					</div>

					<button type="button" class="btn-inquiry" onclick="moveInquiry()">
						<i class="far fa-question-circle"></i> 문의하기
					</button>
				</div>
            </div>
        </div>

        <div class="row comment-area">
            <div class="col-md-12">
                <h4>댓글 (${commentList.size()})</h4>

				<div class="comment-input-box">
					<input type="text" id="commentContent" placeholder="댓글을 입력해주세요"
						onclick="checkLogin()">
					<button class="btn-comment" onclick="submitComment()">댓글
						쓰기</button>
				</div>

				<div class="comment-list">
					<c:forEach var="comment" items="${commentList}">
						<div class="media comment-item">
							<div class="media-body">
								<h5 class="media-heading">
									<strong>${comment.userName}</strong> <small
										class="comment-date"> <fmt:formatDate
											value="${comment.commentDate}" pattern="yyyy-MM-dd HH:mm" />
									</small>

									<c:if test="${not empty loginId and loginId eq comment.userId}">
										<span id="actions-${comment.commentId}"
											class="comment-actions"> <a href="javascript:void(0);"
											onclick="editComment(${comment.commentId}, '${comment.content}')">수정</a>
											<a href="javascript:void(0);"
											onclick="deleteComment(${comment.commentId})">삭제</a>
										</span>
									</c:if>
								</h5>
								<p id="content-${comment.commentId}">${comment.content}</p>
							</div>
						</div>
					</c:forEach>
				</div>
			</div>
        </div>
    </div>
    
    <div id="purchaseModal" class="modal fade" role="dialog">
      <div class="modal-dialog">
        <div class="modal-content">
          <div class="modal-body custom-modal-body">
            <div class="custom-modal-title">
                구매하기 클릭 시 해당 금액(<span id="modalPriceText" class="price-highlight"></span>)이 차감됩니다.<br><br>
                해당 이미지를 구매 하시겠습니까?
            </div>
            <div class="modal-btn-group">
                <button type="button" class="modal-btn confirm" onclick="realPurchase()">구매하기</button>
                <button type="button" class="modal-btn" data-dismiss="modal">취소</button>
            </div>
          </div>
        </div>
      </div>
    </div>

    <jsp:include page="/common/footer.jsp" />
</body>
</html>