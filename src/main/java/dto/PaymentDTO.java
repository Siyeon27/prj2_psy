package dto;

import java.sql.Timestamp;
import java.util.Date; 

public class PaymentDTO {
    // 1. 기본 필드
    private String orderId;     // 주문번호
    private String userId;      // 사용자 ID
    private int productId;      // 상품 ID
    private String orderName;   // 주문명
    private String paymentKey;  // 토스 결제 키
    private int totalAmount;    // 결제 금액 (실제 돈)
    private String method;      // 결제 수단
    private String status;      // 결제 상태
    
    private Timestamp requestedAt; // 요청 일시
    private Timestamp approvedAt;  // 승인 일시
    private Timestamp canceledAt;  // 취소 일시
    private Date createdAt;        // 생성 일시

    private int chargedCredit;  // 충전된 크레딧 양 (상품의 크레딧 값)
    private int user_credit;    // [추가됨] 사용자의 현재 보유 크레딧

    public PaymentDTO() {}

    // --- Getters & Setters ---
    public String getOrderId() { return orderId; }
    public void setOrderId(String orderId) { this.orderId = orderId; }
    
    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }
    
    public int getProductId() { return productId; }
    public void setProductId(int productId) { this.productId = productId; }
    
    public String getOrderName() { return orderName; }
    public void setOrderName(String orderName) { this.orderName = orderName; }
    
    public String getPaymentKey() { return paymentKey; }
    public void setPaymentKey(String paymentKey) { this.paymentKey = paymentKey; }
    
    public int getTotalAmount() { return totalAmount; }
    public void setTotalAmount(int totalAmount) { this.totalAmount = totalAmount; }
    
    public String getMethod() { return method; }
    public void setMethod(String method) { this.method = method; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    public Timestamp getRequestedAt() { return requestedAt; }
    public void setRequestedAt(Timestamp requestedAt) { this.requestedAt = requestedAt; }
    
    public Timestamp getApprovedAt() { return approvedAt; }
    public void setApprovedAt(Timestamp approvedAt) { this.approvedAt = approvedAt; }
    
    public Timestamp getCanceledAt() { return canceledAt; }
    public void setCanceledAt(Timestamp canceledAt) { this.canceledAt = canceledAt; }

    public Date getCreatedAt() { return createdAt; }
    public void setCreatedAt(Date createdAt) { this.createdAt = createdAt; }

    public int getChargedCredit() { return chargedCredit; }
    public void setChargedCredit(int chargedCredit) { this.chargedCredit = chargedCredit; }

    // [추가됨] user_credit Getter/Setter
    public int getUser_credit() { return user_credit; }
    public void setUser_credit(int user_credit) { this.user_credit = user_credit; }

    // --- JSP 호환용 별칭 메서드 ---
    public int getPrice() { return totalAmount; } // 결제 금액
    public int getAmount() { return chargedCredit; } // 충전된 크레딧 양
}