package dto;

import java.sql.Date;

public class AnswerDTO {
    private int answerId;       // answer_id
    private int inquiryId;      // inquiry_id (오타 inpuiry_ID 수정)
    private String userId;      // user_id (답변자/관리자)
    private String content;     // content
    private Date writeDate;     // write_date

    public AnswerDTO() {
        super();
    }

    public AnswerDTO(int answerId, int inquiryId, String userId, String content, Date writeDate) {
        super();
        this.answerId = answerId;
        this.inquiryId = inquiryId;
        this.userId = userId;
        this.content = content;
        this.writeDate = writeDate;
    }

    // Getters & Setters
    public int getAnswerId() { return answerId; }
    public void setAnswerId(int answerId) { this.answerId = answerId; }

    public int getInquiryId() { return inquiryId; }
    public void setInquiryId(int inquiryId) { this.inquiryId = inquiryId; }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public Date getWriteDate() { return writeDate; }
    public void setWriteDate(Date writeDate) { this.writeDate = writeDate; }

    @Override
    public String toString() {
        return "AnswerDTO [answerId=" + answerId + ", inquiryId=" + inquiryId + ", userId=" + userId + ", content=" + content + "]";
    }
}