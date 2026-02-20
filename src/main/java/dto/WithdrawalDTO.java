package dto;

import java.sql.Date;

public class WithdrawalDTO {
    private int no;
    private String name;        // 추가됨
    private String userId;      // camelCase 유지 (user_id -> userId)
    private String email;
    private String phone;
    private String reason;
    private String isWithdraw;  // 'Y' or 'N'
    private Date withdrawDate;  // camelCase 유지 (withdraw_date -> withdrawDate)

    public WithdrawalDTO() {}

    // name 필드가 추가된 생성자
    public WithdrawalDTO(int no, String name, String userId, String email, String phone, String reason, String isWithdraw, Date withdrawDate) {
        this.no = no;
        this.name = name;
        this.userId = userId;
        this.email = email;
        this.phone = phone;
        this.reason = reason;
        this.isWithdraw = isWithdraw;
        this.withdrawDate = withdrawDate;
    }

    // Getters and Setters
    public int getNo() { return no; }
    public void setNo(int no) { this.no = no; }
    
    public String getName() { return name; } // 추가됨
    public void setName(String name) { this.name = name; } // 추가됨
    
    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }
    
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    
    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }
    
    public String getIsWithdraw() { return isWithdraw; }
    public void setIsWithdraw(String isWithdraw) { this.isWithdraw = isWithdraw; }
    
    public Date getWithdrawDate() { return withdrawDate; }
    public void setWithdrawDate(Date withdrawDate) { this.withdrawDate = withdrawDate; }

    // 디버깅 용도로 유용한 toString 추가
    @Override
    public String toString() {
        return "WithdrawalDTO [no=" + no + ", name=" + name + ", userId=" + userId 
                + ", email=" + email + ", phone=" + phone + ", reason=" + reason 
                + ", isWithdraw=" + isWithdraw + ", withdrawDate=" + withdrawDate + "]";
    }
}