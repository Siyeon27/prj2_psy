<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Crepic - 약관동의</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<style>
/* 공통 컨테이너 */
.container {
    width: 100%;
    max-width: 1200px;
    margin: 0 auto;
    padding: 0 20px;
}

/* 컨텐츠 영역 */
.content {
    max-width: 800px;
    margin: 60px auto 100px;
}

.page-title {
    text-align: center;
    font-size: 32px;
    font-weight: 500;
    margin-bottom: 50px;
}

/* 단계 표시 */
.step-indicator {
    display: flex;
    justify-content: center;
    gap: 40px;
    margin-bottom: 60px;
    font-size: 14px;
    color: #aaa;
}

.step-item.active {
    color: #333;
    font-weight: bold;
}

.step-item:not(:last-child)::after {
    content: '>';
    margin-left: 40px;
    font-weight: 300;
    color: #ddd;
}

/* 약관 폼 */
.agreement-section { margin-bottom: 40px; }
.section-header {
    font-size: 14px;
    font-weight: 700;
    margin-bottom: 10px;
    color: #333;
}

/* 전체 동의 박스 */
.all-check-box {
    border-top: 2px solid #333;
    border-bottom: 1px solid #ddd;
    padding: 20px 0;
    margin-bottom: 30px;
}

.checkbox-wrapper {
    display: flex;
    align-items: center;
    cursor: pointer;
}

.checkbox-wrapper input[type="checkbox"] {
    width: 22px;
    height: 22px;
    margin-right: 10px;
    cursor: pointer;
    border: 1px solid #ddd;
    accent-color: #333;
}

.all-check-label {
    font-size: 16px;
    font-weight: 700;
}

/* 개별 약관 항목 */
.term-item {
    margin-bottom: 30px;
    border-bottom: 1px solid #eee;
    padding-bottom: 30px;
}

.term-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 15px;
    cursor: pointer;
}

.term-label {
    font-size: 14px;
    color: #555;
    pointer-events: none;
}

.term-header .checkbox-wrapper { pointer-events: auto; }

.toggle-btn {
    color: #999;
    cursor: pointer;
    transition: transform 0.3s ease;
}

.toggle-btn.rotated { transform: rotate(180deg); }

/* 약관 내용 박스 */
.term-content {
    background: #f9f9f9;
    border: 1px solid #e5e5e5;
    padding: 20px;
    height: 160px;
    overflow-y: auto;
    font-size: 13px; /* 글자 크기 약간 키움 (가독성) */
    color: #555;     /* 글자색 약간 진하게 */
    line-height: 1.6;
    border-radius: 2px;
    white-space: pre-line; /* 줄바꿈 적용 핵심 */
    display: block;
}

.term-content.hidden { display: none; }

.term-content::-webkit-scrollbar { width: 8px; }
.term-content::-webkit-scrollbar-thumb { background: #ccc; border-radius: 4px; }

/* 버튼 */
.btn-group {
    display: flex;
    justify-content: center;
    gap: 10px;
    margin-top: 60px;
}

.btn {
    width: 50%;
    height: 55px;
    font-size: 16px;
    font-weight: 500;
    cursor: pointer;
    border: 1px solid #333;
    transition: 0.2s;
}

.btn-cancel { background: #fff; color: #333; border-color: #ccc; }
.btn-next { background: #000; color: #fff; border-color: #000; }

.btn-cancel:hover { background: #f5f5f5; }
.btn-next:hover { background: #333; }
</style>

<script>
    $(document).ready(function() {
        // 1. 전체 동의
        $('#checkAll').on('change', function() {
            $('.term-chk').prop('checked', $(this).prop('checked'));
        });

        // 2. 개별 체크
        $('.term-chk').on('change', function() {
            var total = $('.term-chk').length;
            var checked = $('.term-chk:checked').length;
            $('#checkAll').prop('checked', total === checked);
        });

        // 3. 접기/펼치기
        $('.toggle-btn').on('click', function() {
            var $termItem = $(this).closest('.term-item');
            var $content = $termItem.find('.term-content');
            $content.slideToggle(300);
            $(this).toggleClass('rotated');
            $content.toggleClass('hidden'); 
        });

        // 4. 다음 버튼
        $('.btn-next').on('click', function() {
            var total = $('.term-chk').length;
            var checked = $('.term-chk:checked').length;
            
            if(total === checked) {
                location.href = 'step2_info.jsp';
            } else {
                alert('필수 약관에 모두 동의해야 합니다.');
            }
        });

        // 5. 취소 버튼
        $('.btn-cancel').on('click', function() {
            history.back();
        });
    });
</script>
</head>
<body>

    <jsp:include page="/common/header.jsp" />

    <div class="container content">
        <h1 class="page-title">회원 가입</h1>
        <div class="step-indicator">
            <div class="step-item active">1. 약관동의</div>
            <div class="step-item">2. 정보입력</div>
            <div class="step-item">3. 가입완료</div>
        </div>

        <div class="agreement-section">
            <div class="section-header">전체 동의</div>
            <div class="all-check-box">
                <label class="checkbox-wrapper"> 
                    <input type="checkbox" id="checkAll"> 
                    <span class="all-check-label">모든 약관을 확인하고 전체 동의합니다.</span>
                </label>
            </div>

            <div class="term-item">
                <div class="term-header">
                    <label class="checkbox-wrapper"> 
                        <input type="checkbox" class="term-chk"> 
                        <span class="term-label">이용약관 동의 (필수)</span>
                    </label> 
                    <i class="fa-solid fa-chevron-up toggle-btn"></i>
                </div>
                <div class="term-content"><strong>제1조(목적)</strong>
이 약관은 OO 회사(전자상거래 사업자)가 운영하는 OO 사이버 몰(이하 “몰”이라 한다)에서 제공하는 인터넷 관련 서비스(이하 “서비스”라 한다)를 이용함에 있어 사이버 몰과 이용자의 권리.의무 및 책임사항을 규정함을 목적으로 합니다.
※「PC통신, 무선 등을 이용하는 전자상거래에 대해서도 그 성질에 반하지 않는 한 이 약관을 준용합니다.」

<strong>제2조(정의)</strong>
① “몰”이란 OO 회사가 재화 또는 용역(이하 “재화 등”이라 함)을 이용자에게 제공하기 위하여 컴퓨터 등 정보통신설비를 이용하여 재화 등을 거래할 수 있도록 설정한 가상의 영업장을 말하며, 아울러 사이버몰을 운영하는 사업자의 의미로도 사용합니다.
② “이용자”란 “몰”에 접속하여 이 약관에 따라 “몰”이 제공하는 서비스를 받는 회원 및 비회원을 말합니다.
③ ‘회원’이라 함은 “몰”에 회원등록을 한 자로서, 계속적으로 “몰”이 제공하는 서비스를 이용할 수 있는 자를 말합니다.
④ ‘비회원’이라 함은 회원에 가입하지 않고 “몰”이 제공하는 서비스를 이용하는 자를 말합니다.

<strong>제3조 (약관 등의 명시와 설명 및 개정)</strong>
① “몰”은 이 약관의 내용과 상호 및 대표자 성명, 영업소 소재지 주소(소비자의 불만을 처리할 수 있는 곳의 주소를 포함), 전화번호.모사전송번호.전자우편주소, 사업자등록번호, 통신판매업 신고번호, 개인정보보호책임자등을 이용자가 쉽게 알 수 있도록 00 사이버몰의 초기 서비스화면(전면)에 게시합니다.
② “몰은 이용자가 약관에 동의하기에 앞서 약관에 정하여져 있는 내용 중 청약철회.배송책임.환불조건 등과 같은 중요한 내용을 이용자가 이해할 수 있도록 별도의 연결화면 또는 팝업화면 등을 제공하여 이용자의 확인을 구하여야 합니다.
③ “몰”은 「전자상거래 등에서의 소비자보호에 관한 법률」 등 관련 법을 위배하지 않는 범위에서 이 약관을 개정할 수 있습니다.
④ “몰”이 약관을 개정할 경우에는 적용일자 및 개정사유를 명시하여 현행약관과 함께 몰의 초기화면에 그 적용일자 7일 이전부터 적용일자 전일까지 공지합니다.

<strong>제4조 (서비스의 제공 및 변경)</strong>
① “몰”은 다음과 같은 업무를 수행합니다.
1. 재화 또는 용역에 대한 정보 제공 및 구매계약의 체결
2. 구매계약이 체결된 재화 또는 용역의 배송
3. 기타 “몰”이 정하는 업무
② “몰”은 재화 또는 용역의 품절 또는 기술적 사양의 변경 등의 경우에는 장차 체결되는 계약에 의해 제공할 재화 또는 용역의 내용을 변경할 수 있습니다.</div>
            </div>

            <div class="term-item">
                <div class="term-header">
                    <label class="checkbox-wrapper"> 
                        <input type="checkbox" class="term-chk"> 
                        <span class="term-label">개인정보 수집 및 이용 동의 (필수)</span>
                    </label> 
                    <i class="fa-solid fa-chevron-up toggle-btn"></i>
                </div>
                <div class="term-content">** 본 양식은 쇼핑몰 운영에 도움을 드리고자 샘플로 제공되는 서식으로 쇼핑몰 운영형태에 따른 수정이 필요합니다. **

<strong>1. 개인정보 수집목적 및 이용목적</strong>
가. 서비스 제공에 관한 계약 이행 및 서비스 제공에 따른 요금정산
- 콘텐츠 제공, 구매 및 요금 결제, 물품배송 또는 청구지 등 발송, 금융거래 본인 인증 및 금융 서비스
나. 회원 관리
- 회원제 서비스 이용에 따른 본인확인, 개인 식별, 불량회원의 부정 이용 방지와 비인가 사용 방지, 가입 의사 확인, 연령확인, 만14세 미만 아동 개인정보 수집 시 법정 대리인 동의여부 확인, 불만처리 등 민원처리, 고지사항 전달

<strong>2. 수집하는 개인정보 항목</strong>
- 이름, 생년월일, 성별, 로그인ID, 비밀번호, 자택 전화번호, 휴대전화번호, 이메일
- (14세미만 가입자의 경우) 법정대리인의 정보

<strong>3. 개인정보의 보유기간 및 이용기간</strong>
원칙적으로, 개인정보 수집 및 이용목적이 달성된 후에는 해당 정보를 지체 없이 파기합니다. 단, 다음의 정보에 대해서는 아래의 이유로 명시한 기간 동안 보존합니다.

가. 회사 내부 방침에 의한 정보 보유 사유
o 부정거래 방지 및 쇼핑몰 운영방침에 따른 보관 : OO년

나. 관련 법령에 의한 정보보유 사유
o 계약 또는 청약철회 등에 관한 기록
- 보존이유 : 전자상거래등에서의소비자보호에관한법률
- 보존기간 : 5년
o 대금 결제 및 재화 등의 공급에 관한 기록
- 보존이유 : 전자상거래등에서의소비자보호에관한법률
- 보존기간 : 5년
o 소비자 불만 또는 분쟁처리에 관한 기록
- 보존이유 : 전자상거래등에서의소비자보호에관한법률
- 보존기간 : 3년
o 로그 기록
- 보존이유: 통신비밀보호법
- 보존기간 : 3개월

※ 동의를 거부할 수 있으나 거부시 회원 가입이 불가능합니다.</div>
            </div>

            <div class="btn-group">
                <button class="btn btn-cancel">취소</button>
                <button class="btn btn-next">다음</button>
            </div>
        </div>
    </div>

</body>
</html>