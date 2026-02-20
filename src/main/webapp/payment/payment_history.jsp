<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="service.PaymentService" %>
<%@ page import="dto.PaymentDTO" %>
<%
	//[로그인 체크]
	// 1. 세션에서 아이디 가져오기
	String userId = (String) session.getAttribute("loginId");
	
	// 2. 로그인되어 있지 않다면 로그인 페이지로 이동
	if (userId == null) {
	    // alert을 띄우고 이동하려면 아래 방식 사용, 바로 이동하려면 response.sendRedirect 사용
	    out.println("<script>");
	    out.println("alert('로그인이 필요한 서비스입니다.');");
	    out.println("location.href='" + request.getContextPath() + "/login/login.jsp';"); // 로그인 페이지 경로 확인 필요
	    out.println("</script>");
	    return; // 중요: 아래 코드가 실행되지 않도록 여기서 멈춤
	}

    // 2. 파라미터 수신 (페이지, 정렬, 개수)
    int currentPage = 1;
    String pageParam = request.getParameter("page");
    if (pageParam != null && !pageParam.isEmpty()) {
        try { currentPage = Integer.parseInt(pageParam); } catch(Exception e) {}
    }
    
    // 정렬 (기본: recent)
    String sortParam = request.getParameter("sort");
    if(sortParam == null || sortParam.isEmpty()) sortParam = "recent";

    // 페이지당 개수 (기본: 12)
    String sizeParam = request.getParameter("size");
    int pageSize = 12;
    if(sizeParam != null && !sizeParam.isEmpty()) {
        try { pageSize = Integer.parseInt(sizeParam); } catch(Exception e) {}
    }
    
    // 3. Service를 통해 데이터 조회
    PaymentService service = PaymentService.getInstance();
    
    // 총 게시물 수
    int totalCount = service.getMyPaymentCount(userId);
    
    // 리스트 조회 (Service 내부에서 startRow, endRow 계산)
    List<PaymentDTO> historyList = service.getMyPaymentHistory(userId, currentPage, pageSize, sortParam);
    
    // 총 페이지 수 계산
    int totalPages = (int) Math.ceil((double)totalCount / pageSize);
    if (currentPage > totalPages && totalPages > 0) currentPage = totalPages;

    // 포맷터
    DecimalFormat df = new DecimalFormat("#,###");
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>결제 내역 - Crepic</title>
    <link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

    <style type="text/css">
        /* 기존 CSS 유지 */
        body { margin: 0; padding: 0; background-color: #f5f6f7; }
        #wrap { display: flex; flex-direction: column; min-height: 100vh; }
        .main-wrapper { display: flex; width: 100%; min-height: calc(100vh - 200px); border-top: 1px solid #eee; }
        .content-body { flex-grow: 1; background: #f5f6f7; padding: 40px; display: flex; flex-direction: column; align-items: center; }
        
        .history-container { width: 100%; max-width: 1100px; }
        .page-title { text-align: center; font-size: 28px; color: #333; margin-bottom: 40px; font-weight: 300; }
        
        .filter-wrapper { display: flex; justify-content: flex-end; gap: 10px; margin-bottom: 20px; }
        .custom-select { padding: 6px 12px; border: 1px solid #ddd; border-radius: 4px; font-size: 13px; color: #555; outline: none; background-color: #fff; cursor: pointer; }

        .history-list { display: flex; flex-direction: column; gap: 20px; margin-bottom: 60px; }
        .history-item { background: #fff; border: 1px solid #ddd; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
        .item-row { display: flex; align-items: center; text-align: center; }

        /* 컬럼 비율 */
        .col-desc { flex: 2; } .col-date { flex: 1.5; } .col-method { flex: 1; }
        .col-amt { flex: 1; } .col-credit { flex: 1; } .col-cancel-amt { flex: 1; }
        .col-cancel-date { flex: 1; } .col-status { flex: 1; } .col-refund { flex: 1.2; }

        .item-header { background-color: #e9ecef; padding: 12px 0; border-bottom: 1px solid #ddd; font-size: 13px; font-weight: bold; color: #555; }
        .item-body { padding: 25px 0; font-size: 14px; color: #333; }

        .text-desc { font-weight: bold; color: #555; line-height: 1.4; word-break: break-all; padding: 0 10px; }
        .text-date { color: #888; font-size: 13px; }
        .text-blue { color: #3b82f6; font-weight: bold; font-size: 13px; }
        .text-credit { color: #3b82f6; font-weight: bold; }
        .text-center-placeholder { color: #aaa; }

        .btn-refund { background-color: #dc3545; color: #fff; border: none; padding: 6px 14px; border-radius: 4px; font-size: 12px; font-weight: bold; cursor: pointer; transition: background 0.2s; }
        .btn-refund:hover { background-color: #c82333; }
        .btn-refund:disabled { background-color: #ccc; cursor: not-allowed; }

        .pagination-wrapper { display: flex; justify-content: center; margin-bottom: 20px; }
        .custom-pagination { display: flex; list-style: none; padding: 0; margin: 0; border-radius: 4px; box-shadow: 0 2px 5px rgba(0,0,0,0.05); }
        .page-item { margin: 0; }
        .page-link { display: flex; align-items: center; justify-content: center; min-width: 40px; height: 40px; border: 1px solid #dee2e6; background-color: #fff; color: #555; text-decoration: none; font-size: 14px; font-weight: 500; margin-left: -1px; transition: all 0.2s; }
        .page-item:first-child .page-link { border-top-left-radius: 4px; border-bottom-left-radius: 4px; }
        .page-item:last-child .page-link { border-top-right-radius: 4px; border-bottom-right-radius: 4px; }
        .page-item.active .page-link { background-color: #3b82f6; border-color: #3b82f6; color: #fff; z-index: 1; font-weight: 600; }
        .page-item.disabled .page-link { color: #ccc; pointer-events: none; background-color: #f9f9f9; }
        .page-item .page-link:hover:not(.active) { background-color: #f1f3f5; color: #333; z-index: 2; }
        
        /* 모달 스타일 */
        .modal-content { border: none; border-radius: 12px; box-shadow: 0 10px 30px rgba(0,0,0,0.1); }
        .modal-body { padding: 40px; }
        .refund-info-box { border: 1px solid #e0e0e0; border-radius: 8px; overflow: hidden; margin-bottom: 40px; }
        .refund-header-row { display: flex; background-color: #fff; border-bottom: 1px solid #f0f0f0; padding: 15px 0; font-size: 13px; color: #333; font-weight: bold; }
        .refund-data-row { display: flex; background-color: #fff; padding: 20px 0; font-size: 14px; color: #555; align-items: center; }
        .r-col { flex: 1; text-align: center; }
        .refund-confirm-text { text-align: center; font-size: 20px; font-weight: bold; color: #222; margin-bottom: 30px; line-height: 1.5; }
        .modal-btn-area { display: flex; justify-content: center; gap: 15px; }
        .btn-modal-action { width: 140px; padding: 12px 0; font-size: 16px; font-weight: bold; border-radius: 4px; border: none; }
        .btn-confirm-refund { background-color: #d30000; color: #fff; }
        .btn-confirm-refund:hover { background-color: #b30000; color: #fff; }
        .btn-cancel-modal { background-color: #f2f2f2; color: #333; }
        .btn-cancel-modal:hover { background-color: #e2e2e2; color: #333; }
        
        .result-icon { font-size: 50px; margin-bottom: 20px; }
        .result-title { font-size: 22px; font-weight: bold; margin-bottom: 10px; color: #333; }
        .result-message { color: #666; margin-bottom: 30px; font-size: 15px; }
        .btn-result-confirm { background-color: #3b82f6; color: #fff; width: 120px; padding: 10px 0; border: none; border-radius: 4px; font-weight: bold; transition: 0.2s; }
        .btn-result-confirm:hover { background-color: #2563eb; }
    </style>
    
    <script>
        $(document).ready(function() {
            // [추가] 정렬/개수 변경 시 페이지 이동
            $('#sortSelect, #sizeSelect').on('change', function() {
                const sort = $('#sortSelect').val();
                const size = $('#sizeSelect').val();
                location.href = "payment_history.jsp?sort=" + sort + "&size=" + size + "&page=1";
            });

            // 환불 모달 띄우기
            $('.btn-refund').on('click', function() {
                const txId = $(this).data('txid');
                const date = $(this).data('date');
                const item = $(this).data('item');
                const method = $(this).data('method');
                const amount = $(this).data('amount');
                const paymentKey = $(this).data('key'); 

                $('#modal-txid').text(txId);
                $('#modal-date').text(date);
                $('#modal-item').text(item);
                $('#modal-method').text(method);
                $('#modal-amount').text(amount);
                
                $('.btn-confirm-refund').data('key', paymentKey);
                $('.btn-confirm-refund').data('txid', txId);
                $('.btn-confirm-refund').data('amount', amount);

                const refundModal = new bootstrap.Modal(document.getElementById('refundModal'));
                refundModal.show();
            });
            
            // 환불 요청
            $('.btn-confirm-refund').on('click', function() {
                const $btn = $(this);
                const paymentKey = $btn.data('key');
                const orderId = $btn.data('txid');
                const amount = $btn.data('amount');

                $btn.prop('disabled', true).text('처리 중...');

                $.ajax({
                    url: '<%= request.getContextPath() %>/payment/payment_cancel_process.jsp',
                    method: 'POST',
                    dataType: 'json',
                    data: {
                        paymentKey: paymentKey,
                        orderId: orderId,
                        amount: amount.replace(/[^0-9]/g, "") // 숫자만 추출
                    },
                    success: function(response) {
                        $('#refundModal').modal('hide');
                        $btn.prop('disabled', false).text('환불요청');

                        if (response.success) {
                            showResultModal(true, "환불 완료", "정상적으로 환불되었습니다.", function() {
                                location.reload(); 
                            });
                        } else {
                            showResultModal(false, "환불 실패", response.message);
                        }
                    },
                    error: function() {
                        $('#refundModal').modal('hide');
                        $btn.prop('disabled', false).text('환불요청');
                        showResultModal(false, "오류 발생", "서버와의 통신 중 문제가 발생했습니다.");
                    }
                });
            });

            function showResultModal(isSuccess, title, msg, callback) {
                const iconHtml = isSuccess 
                    ? '<i class="fa-solid fa-circle-check result-icon" style="color: #3b82f6;"></i>' 
                    : '<i class="fa-solid fa-circle-exclamation result-icon" style="color: #dc3545;"></i>';
                $('#result-icon-container').html(iconHtml);
                $('#result-title').text(title);
                $('#result-message').text(msg);
                
                $('#btn-result-confirm').off('click').on('click', function() {
                    $('#resultModal').modal('hide');
                    if (callback) callback();
                });
                const resultModal = new bootstrap.Modal(document.getElementById('resultModal'));
                resultModal.show();
            }
        });
    </script>
</head>
<body>

<div id="wrap">
    <jsp:include page="../common/header.jsp"/>
    
    <div class="main-wrapper">
        <jsp:include page="../common/sidebar.jsp">
            <jsp:param name="activeMenu" value="history"/>
        </jsp:include>

        <main class="content-body">
            <div class="history-container">
                <h2 class="page-title">결제 내역</h2>

                <div class="filter-wrapper">
                    <select id="sortSelect" class="custom-select">
                        <option value="recent" <%= "recent".equals(sortParam) ? "selected" : "" %>>최신순</option>
                        <option value="oldest" <%= "oldest".equals(sortParam) ? "selected" : "" %>>오래된순</option>
                    </select>
                    <select id="sizeSelect" class="custom-select">
                        <option value="12" <%= pageSize == 12 ? "selected" : "" %>>12개씩 보기</option>
                        <option value="24" <%= pageSize == 24 ? "selected" : "" %>>24개씩 보기</option>
                    </select>
                </div>

                <div class="history-list">
                    <% if (historyList.isEmpty()) { %>
                        <div style="text-align: center; padding: 80px 0; color: #999;">
                            <i class="fa-regular fa-folder-open" style="font-size: 40px; margin-bottom: 15px;"></i><br>
                            결제 내역이 없습니다.
                        </div>
                    <% } else {
                        for (PaymentDTO item : historyList) {
                            String dateStr = (item.getApprovedAt() != null) ? sdf.format(item.getApprovedAt()) : "-";
                            boolean isDone = "DONE".equals(item.getStatus());
                            boolean isCanceled = "CANCELED".equals(item.getStatus());
                            
                            String cancelDateStr = "-";
                            String cancelAmountStr = "-";
                            
                            if (isCanceled) {
                                cancelDateStr = (item.getCanceledAt() != null) ? sdf.format(item.getCanceledAt()) : "취소완료";
                                cancelAmountStr = "-" + df.format(item.getTotalAmount()) + "원";
                            }
                            
                            String methodDisplay = "기타";
                            String methodCode = item.getMethod();
                            if(methodCode != null) {
                                if(methodCode.contains("CARD")) methodDisplay = "신용카드";
                                else if(methodCode.contains("TRANSFER")) methodDisplay = "계좌이체";
                                else if(methodCode.contains("VIRTUAL")) methodDisplay = "가상계좌";
                                else if(methodCode.contains("MOBILE")) methodDisplay = "휴대폰";
                                else if(methodCode.contains("POINT")) methodDisplay = "무료포인트";
                                else methodDisplay = methodCode; 
                            }
                    %>
                        <div class="history-item">
                            <div class="item-row item-header">
                                <div class="col-desc">거래번호</div>
                                <div class="col-date">날짜</div>
                                <div class="col-method">결제방법</div>
                                <div class="col-amt">결제 금액</div>
                                <div class="col-credit">충전 크레딧</div>
                                <div class="col-cancel-amt">취소 금액</div>
                                <div class="col-cancel-date">취소일시</div>
                                <div class="col-status">상태</div>
                                <div class="col-refund">환불</div>
                            </div>
                            <div class="item-row item-body">
                                <div class="col-desc text-desc"><%= item.getOrderId() %></div>
                                <div class="col-date text-date"><%= dateStr %></div>
                                <div class="col-method"><%= methodDisplay %></div>
                                <div class="col-amt"><%= df.format(item.getTotalAmount()) %>원</div>
                                <div class="col-credit text-credit"><%= df.format(item.getChargedCredit()) %> C</div>
                                <div class="col-cancel-amt" style="color: #dc3545; font-weight: bold;"><%= cancelAmountStr %></div>
                                <div class="col-cancel-date" style="color: #888; font-size: 13px;"><%= cancelDateStr %></div>
                                
                                <div class="col-status">
                                    <% if (isDone) { %>
                                        <span class="text-blue">결제완료</span>
                                    <% } else if (isCanceled) { %>
                                        <span style="color: #dc3545; font-weight: bold;">환불완료</span>
                                    <% } else { %>
                                        <span><%= item.getStatus() %></span>
                                    <% } %>
                                </div>
                                
                                <div class="col-refund">
                                    <% if (isDone) { %>
                                        <button class="btn-refund" 
                                                data-txid="<%= item.getOrderId() %>"
                                                data-key="<%= item.getPaymentKey() %>"
                                                data-date="<%= dateStr %>"
                                                data-item="<%= item.getOrderName() %>"
                                                data-method="<%= methodDisplay %>"
                                                data-amount="<%= df.format(item.getTotalAmount()) %>원">
                                            환불하기
                                        </button>
                                    <% } else if (isCanceled) { %>
                                        <button class="btn-refund" disabled style="background-color: #e9ecef; color: #999; border: 1px solid #dee2e6; cursor: default;">
                                            환불완료
                                        </button>
                                    <% } else { %>
                                        <span class="text-center-placeholder">-</span>
                                    <% } %>
                                </div>
                            </div>
                        </div>
                    <% 
                        }
                    } 
                    %>
                </div>

                <% if (totalPages > 0) { %>
                <div class="pagination-wrapper">
                    <ul class="custom-pagination">
                        <li class="page-item <%= (currentPage == 1) ? "disabled" : "" %>">
                            <a class="page-link" href="?page=<%= currentPage - 1 %>&sort=<%= sortParam %>&size=<%= pageSize %>"><i class="fa-solid fa-angle-left"></i></a>
                        </li>
                        <% 
                            int pageStart = Math.max(1, currentPage - 2);
                            int pageEnd = Math.min(totalPages, currentPage + 2);
                            for (int i = pageStart; i <= pageEnd; i++) { 
                        %>
                            <li class="page-item <%= (i == currentPage) ? "active" : "" %>">
                                <a class="page-link" href="?page=<%= i %>&sort=<%= sortParam %>&size=<%= pageSize %>"><%= i %></a>
                            </li>
                        <% } %>
                        <li class="page-item <%= (currentPage == totalPages) ? "disabled" : "" %>">
                            <a class="page-link" href="?page=<%= currentPage + 1 %>&sort=<%= sortParam %>&size=<%= pageSize %>"><i class="fa-solid fa-angle-right"></i></a>
                        </li>
                    </ul>
                </div>
                <% } %>
            </div>
            <jsp:include page="/common/chat.jsp" />
        </main>
    </div>

    <jsp:include page="../common/footer.jsp"/>
    
    <div class="modal fade" id="refundModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-lg">
            <div class="modal-content">
                <div class="modal-body">
                    <div class="refund-info-box">
                        <div class="refund-header-row">
                            <div class="r-col">거래번호</div>
                            <div class="r-col">날짜</div>
                            <div class="r-col">환불상품</div>
                            <div class="r-col">결제방법</div>
                            <div class="r-col">환불금액</div>
                        </div>
                        <div class="refund-data-row">
                            <div class="r-col" id="modal-txid">-</div>
                            <div class="r-col" id="modal-date">-</div>
                            <div class="r-col" id="modal-item">-</div>
                            <div class="r-col" id="modal-method">-</div>
                            <div class="r-col" id="modal-amount">-</div>
                        </div>
                    </div>
                    <div class="refund-confirm-text">
                        위 결제 내역에 대한 환불을 진행합니다.<br>
                        계속 진행하시겠습니까?
                    </div>
                    <div class="modal-btn-area">
                        <button type="button" class="btn btn-modal-action btn-confirm-refund">환불요청</button>
                        <button type="button" class="btn btn-modal-action btn-cancel-modal" data-bs-dismiss="modal">취소</button>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="modal fade" id="resultModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-body text-center" style="padding: 40px;">
                    <div id="result-icon-container"></div>
                    <h3 id="result-title" class="result-title"></h3>
                    <p id="result-message" class="result-message"></p>
                    <button type="button" class="btn-result-confirm" id="btn-result-confirm">확인</button>
                </div>
            </div>
        </div>
    </div>

</div>

</body>
</html>