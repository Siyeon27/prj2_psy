<%@page import="dto.PaymentDTO"%>
<%@page import="service.MemberService"%>
<%@page import="service.PaymentService"%>
<%@ page contentType="text/plain; charset=UTF-8" %>


<%


    // 1. 파라미터 수신
    String orderId = request.getParameter("orderId");

    // 2. Service 인스턴스 생성 (싱글톤 적용)
    PaymentService ps = PaymentService.getInstance();
    MemberService ms = MemberService.getInstance(); // 기존 코드 유지

    // 3. 결제 키 및 주문 정보 조회
    String paymentKey = ps.getPaymentKey(orderId);
    PaymentDTO pDTO = ps.creditOrderDetail(orderId);

    // 4. 환불 처리 실행
    // pDTO.getPrice() -> pDTO.getTotalAmount()로 메서드명 수정 (DTO 필드명 일치)
    if(pDTO != null) {
        ps.cancelPayment(pDTO.getUserId(), paymentKey, "사용자 요청", pDTO.getTotalAmount(), orderId);
    }
%>