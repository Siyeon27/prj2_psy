<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Crepic - 정보입력</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

<style>
/* --- 스타일 정의 --- */
body { margin: 0; padding: 0; font-family: 'Noto Sans KR', sans-serif; }
.container { width: 100%; max-width: 1200px; margin: 0 auto; padding: 0 20px; }
.content { max-width: 800px; margin: 60px auto 100px; }
.page-title { text-align: center; font-size: 32px; font-weight: 500; margin-bottom: 50px; }

/* Step Indicator */
.step-indicator { display: flex; justify-content: center; gap: 40px; margin-bottom: 60px; font-size: 14px; color: #aaa; }
.step-item.active { color: #333; font-weight: bold; }
.step-item:not(:last-child)::after { content: '>'; margin-left: 40px; font-weight: 300; color: #ddd; }

/* Table */
.info-form-table { width: 100%; border-top: 2px solid #333; border-collapse: collapse; }
.info-form-table th, .info-form-table td { border-bottom: 1px solid #e5e5e5; padding: 15px 20px; vertical-align: middle; }
.info-form-table th { background-color: #f9f9f9; width: 180px; text-align: left; font-weight: 500; font-size: 14px; color: #333; }
.required-dot { color: #ff4d4d; margin-right: 5px; font-weight: bold; }
.info-form-table td { background-color: #fff; }

/* Inputs */
.input-field { width: 100%; max-width: 300px; height: 40px; border: 1px solid #ddd; padding: 0 10px; outline: none; font-size: 14px; color: #333; transition: all 0.2s; box-sizing: border-box; }
.input-field:focus { border-color: #333; }

/* Phone */
.phone-wrapper { display: flex; align-items: center; gap: 10px; }
.phone-select, .phone-input { height: 40px; border: 1px solid #ddd; padding: 0 10px; outline: none; color: #333; transition: all 0.2s; box-sizing: border-box; }
.phone-select { width: 80px; }
.phone-input { width: 80px; text-align: center; }

/* Buttons */
.btn-group { display: flex; justify-content: center; gap: 10px; margin-top: 60px; }
.btn { width: 50%; height: 55px; font-size: 16px; font-weight: 500; cursor: pointer; border: 1px solid #333; transition: 0.2s; }
.btn-cancel { background: #fff; color: #333; border-color: #ccc; }
.btn-submit { background: #000; color: #fff; border-color: #000; }
.btn-cancel:hover { background: #f5f5f5; }
.btn-submit:hover { background: #333; }

/* Additional UI Elements */
.input-group { display: flex; align-items: center; gap: 10px; }
.btn-check { height: 40px; padding: 0 15px; background: #333; color: #fff; border: 1px solid #333; cursor: pointer; font-size: 13px; white-space: nowrap; transition: 0.2s; }
.btn-check:hover { background: #555; }
.msg-id-check { font-size: 12px; margin-top: 5px; display: block; height: 15px; }
.text-success { color: #28a745; font-weight: bold; }
.text-danger { color: #dc3545; font-weight: bold; }

/* Shake Effect */
@keyframes shake {
    0% { transform: translateX(0); }
    25% { transform: translateX(-5px); border-color: #ff4d4f; }
    50% { transform: translateX(5px); }
    75% { transform: translateX(-5px); }
    100% { transform: translateX(0); border-color: #ddd; }
}
.shake-input { animation: shake 0.4s ease-in-out; border-color: #ff4d4f !important; }

/* ★★★ 핵심 스타일: 빨간 줄 및 에러 메시지 ★★★ */
.input-error {
    border: 1px solid #dc3545 !important;
    border-bottom: 2px solid #dc3545 !important;
    background-color: #fff8f8;
}
.error-msg-text {
    color: #dc3545;
    font-size: 12px;
    margin-top: 5px;
    display: none; /* 평소엔 숨김 */
    font-weight: bold;
}
</style>

<script>
    // 전역 변수: 중복확인 통과 여부
    var isIdChecked = false;
    var isEmailChecked = false; // 이메일 통과 여부
    var isPhoneChecked = false; // 전화번호 통과 여부

    $(document).ready(function() {
        
        // ==========================================================
        // 1. 비밀번호 유효성 검사 (onBlur)
        // ==========================================================
        $("input[name='userpw']").on("blur", function() {
            var pw = $(this).val();
            var $input = $(this);
            var $msg = $("#pwMsg");

            // 빈 값일 경우 초기화
            if(pw === "") {
                $input.removeClass("input-error");
                $msg.hide();
                return;
            }

            // 조건 검사 로직 (길이 및 조합)
            var num = pw.search(/[0-9]/g);
            var eng = pw.search(/[a-z]/ig);
            var spe = pw.search(/[`~!@@#$%^&*|₩₩₩'₩";:₩/?]/gi);
            
            var checkCount = 0;
            if(num >= 0) checkCount++;
            if(eng >= 0) checkCount++;
            if(spe >= 0) checkCount++;

            if(pw.length < 10 || pw.length > 16) {
                $msg.text("비밀번호는 10자 ~ 16자 이내로 입력해주세요.").show();
                $input.addClass("input-error");
            } else if (checkCount < 2) {
                $msg.text("영문, 숫자, 특수문자 중 2가지 이상 혼합해주세요.").show();
                $input.addClass("input-error");
            } else {
                // 통과
                $input.removeClass("input-error");
                $msg.hide();
                
                // 비밀번호 확인 칸이 이미 입력되어 있다면 일치 여부 재검사
                var pwConfirm = $("input[name='userpw_confirm']").val();
                if(pwConfirm !== "") {
                    $("input[name='userpw_confirm']").trigger("blur");
                }
            }
        });

        // ==========================================================
        // 2. 비밀번호 확인 일치 검사 (onBlur)
        // ==========================================================
        $("input[name='userpw_confirm']").on("blur", function() {
            var pwConfirm = $(this).val();
            var pwOriginal = $("input[name='userpw']").val();
            var $input = $(this);
            var $msg = $("#pwConfirmMsg");

            if(pwConfirm === "") {
                $input.removeClass("input-error");
                $msg.hide();
                return;
            }

            if(pwOriginal !== pwConfirm) {
                $msg.text("비밀번호가 일치하지 않습니다.").show();
                $input.addClass("input-error");
            } else {
                // 일치
                $input.removeClass("input-error");
                $msg.hide();
            }
        });


        // ==========================================================
        // 3. 이메일 중복 검사 (onBlur + AJAX)
        // ==========================================================
        $("input[name='email']").on("blur", function() {
            var email = $(this).val();
            var $input = $(this);
            var $msg = $("#emailMsg");
            var emailReg = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;

            if(email === "") {
                $input.removeClass("input-error");
                $msg.hide();
                return;
            }

            if(!emailReg.test(email)) {
                $msg.text("올바른 이메일 형식이 아닙니다.").show();
                $input.addClass("input-error");
                isEmailChecked = false;
                return;
            }

            $.ajax({
                url: "check_duplicate_process.jsp",
                type: "post",
                data: { type: "email", value: email },
                dataType: "json",
                success: function(res) {
                    if (res.result == "fail") {
                        $input.addClass("input-error");
                        $msg.text("이미 사용 중인 이메일입니다.").show();
                        isEmailChecked = false;
                    } else {
                        $input.removeClass("input-error");
                        $msg.hide();
                        isEmailChecked = true;
                    }
                },
                error: function(xhr, status, error) { console.error("AJAX Error"); }
            });
        });

        // ==========================================================
        // 4. 전화번호 중복 검사 (onBlur + AJAX)
        // ==========================================================
        $("input[name='phone3']").on("blur", function() {
            var p1 = $("select[name='phone1']").val();
            var p2 = $("input[name='phone2']").val();
            var p3 = $(this).val();

            if(p2.length < 3 || p3.length < 4) return;

            var fullPhone = p1 + "-" + p2 + "-" + p3;
            var $inputs = $(".phone-select, .phone-input");
            var $msg = $("#phoneMsg");

            $.ajax({
                url: "check_duplicate_process.jsp",
                type: "post",
                data: { type: "phone", value: fullPhone },
                dataType: "json",
                success: function(res) {
                    if (res.result == "fail") {
                        $inputs.addClass("input-error");
                        $msg.text("이미 등록된 전화번호입니다.").show();
                        isPhoneChecked = false;
                    } else {
                        $inputs.removeClass("input-error");
                        $msg.hide();
                        isPhoneChecked = true;
                    }
                },
                error: function(xhr, status, error) { console.error("AJAX Error"); }
            });
        });

        // 입력 수정 시 에러 스타일 즉시 제거 (선택 사항)
        $("input[name='userpw'], input[name='userpw_confirm'], input[name='email']").on("focus", function() {
            $(this).removeClass("input-error");
            // 해당 input 바로 뒤에 있는 에러 메시지 span 숨김
            $(this).siblings(".error-msg-text").hide();
        });
        $(".phone-input, .phone-select").on("focus", function() {
            $(".phone-select, .phone-input").removeClass("input-error");
            $("#phoneMsg").hide();
        });

    }); // end document.ready


    // -----------------------------------------------------------
    // 기존 유틸리티 및 폼 검증 함수
    // -----------------------------------------------------------

    function showValidationError(msg, targetElement) {
        Swal.fire({
            icon: 'warning',
            title: '입력 확인',
            text: msg,
            confirmButtonColor: '#000',
            confirmButtonText: '확인'
        });

        if (targetElement) {
            var $target = $(targetElement);
            $target.addClass('shake-input');
            $target.focus();
            setTimeout(function() { $target.removeClass('shake-input'); }, 500);
        }
    }

    function resetIdCheck() {
        isIdChecked = false;
        $("#idCheckResult").text("").removeClass("text-success text-danger");
    }

    function checkDuplicateId() {
        var userid = $("input[name='userid']").val();
        var idReg = /^[a-z0-9]{4,16}$/;

        if(!idReg.test(userid)) {
            showValidationError("아이디는 영문 소문자와 숫자 조합 4~16자로 입력해주세요.", "input[name='userid']");
            return;
        }

        $.ajax({
            url: "check_duplicate_process.jsp",
            type: "post",
            data: { type: "id", value: userid },
            dataType: "json",
            success: function(res) {
                if(res.result == "ok") {
                    $("#idCheckResult").text("사용 가능한 아이디입니다.")
                                       .removeClass("text-danger").addClass("text-success");
                    isIdChecked = true;
                } else {
                    $("#idCheckResult").text("이미 사용 중인 아이디입니다.")
                                       .removeClass("text-success").addClass("text-danger");
                    isIdChecked = false;
                    $("input[name='userid']").focus();
                }
            },
            error: function() { Swal.fire('오류', '서버 통신 중 문제가 발생했습니다.', 'error'); }
        });
    }

    // 폼 제출 검증
    function validateForm() {
        var form = document.joinForm;

        // 1. 아이디 체크
        if(!isIdChecked) {
            showValidationError("아이디 중복확인을 진행해주세요.", form.userid);
            return;
        }

        // 2. 비밀번호 체크 (입력창에 빨간줄이 있으면 제출 차단)
        if($("input[name='userpw']").hasClass("input-error")) {
             showValidationError("비밀번호 형식을 확인해주세요.", form.userpw);
             return;
        }
        if($("input[name='userpw_confirm']").hasClass("input-error")) {
             showValidationError("비밀번호가 일치하지 않습니다.", form.userpw_confirm);
             return;
        }
        // (혹시 blur 이벤트를 안 거치고 바로 눌렀을 때를 대비한 이중 체크)
        if(form.userpw.value == "") {
             showValidationError("비밀번호를 입력해주세요.", form.userpw);
             return;
        }

        // 3. 이름 체크
        if(form.username.value.trim() == "") {
            showValidationError("이름을 입력해주세요.", form.username);
            return;
        }
        
        // 4. 이메일/전화번호 에러 체크
        if($("input[name='email']").hasClass("input-error")) {
            showValidationError("이메일을 확인해주세요.", form.email);
            return;
        }
        if($("input[name='phone3']").hasClass("input-error") || $(".phone-input").hasClass("input-error")) {
            showValidationError("전화번호를 확인해주세요.", form.phone3);
            return;
        }

        form.submit();
    }
</script>
</head>
<body>

    <jsp:include page="/common/header.jsp" />

    <div class="container content">
        <h1 class="page-title">회원 가입</h1>

        <div class="step-indicator">
            <div class="step-item">1. 약관동의</div>
            <div class="step-item active">2. 정보입력</div>
            <div class="step-item">3. 가입완료</div>
        </div>

        <form name="joinForm" action="step3_complete.jsp" method="post">
            <table class="info-form-table">
                <tr>
                    <th><span class="required-dot">*</span> 아이디</th>
                    <td>
                        <div class="input-group">
                            <input type="text" name="userid" class="input-field"
                                maxlength="16" placeholder="영문소문자/숫자 4~16자"
                                oninput="resetIdCheck()"> 
                            <button type="button" class="btn-check" onclick="checkDuplicateId()">중복확인</button>
                        </div>
                        <span id="idCheckResult" class="msg-id-check"></span>
                    </td>
                </tr>
                <tr>
                    <th><span class="required-dot">*</span> 비밀번호</th>
                    <td>
                        <input type="password" name="userpw" class="input-field"
                        maxlength="16" placeholder="영문/숫자/특수문자 중 2가지 이상 10~16자">
                        <span id="pwMsg" class="error-msg-text"></span>
                    </td>
                </tr>
                <tr>
                    <th><span class="required-dot">*</span> 비밀번호 확인</th>
                    <td>
                        <input type="password" name="userpw_confirm"
                        class="input-field" maxlength="16">
                        <span id="pwConfirmMsg" class="error-msg-text"></span>
                    </td>
                </tr>
                <tr>
                    <th><span class="required-dot">*</span> 이름</th>
                    <td><input type="text" name="username" class="input-field">
                    </td>
                </tr>
                <tr>
                    <th><span class="required-dot">*</span> 휴대전화</th>
                    <td>
                        <div class="phone-wrapper">
                            <select name="phone1" class="phone-select">
                                <option value="010">010</option>
                                <option value="011">011</option>
                                <option value="016">016</option>
                            </select> - <input type="text" name="phone2" class="phone-input"
                                maxlength="4"
                                oninput="this.value = this.value.replace(/[^0-9]/g, '');">
                            - <input type="text" name="phone3" class="phone-input"
                                maxlength="4"
                                oninput="this.value = this.value.replace(/[^0-9]/g, '');">
                        </div>
                        <span id="phoneMsg" class="error-msg-text"></span>
                    </td>
                </tr>
                <tr>
                    <th><span class="required-dot">*</span> 이메일</th>
                    <td>
                        <input type="email" name="email" class="input-field"
                        style="max-width: 100%; width: 300px;">
                        <span id="emailMsg" class="error-msg-text"></span>
                    </td>
                </tr>
            </table>

            <div class="btn-group">
                <button type="button" class="btn btn-cancel"
                    onclick="history.back()">취소</button>
                <button type="button" class="btn btn-submit"
                    onclick="validateForm()">가입하기</button>
            </div>
        </form>
    </div>

</body>
</html>