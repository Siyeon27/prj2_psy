package dto;

import java.sql.Date;

public class InquiryDTO {
    // 1. 기본 컬럼 (DB: INQUIRY 테이블)
    private int inquiryId;      // inquiry_id
    private String userId;      // user_id
    private int imageId;        // image_id
    private String title;       // title
    private String type;        // type (LIC, ORD, GEN 등)
    private String content;     // content
    private Date writeDate;     // write_date
    
    // [텍스트 코드에서 가져온 필드 추가]
    private String password;    // password (비밀글용)
    
    // 2. 부가 정보 (JOIN 또는 로직 처리용)
    private String status;      // 답변 상태 (답변완료/미답변) - has_answer 대체
    private String userName;    // 작성자 이름 (user_name)
    
    // 3. 첨부파일 정보 (DB: ATTACHMENT 테이블)
    private String fileName;    // file_name

    // 4. 상품 정보 (DB: IMAGE 테이블 JOIN)
    private String imageTitle;
    private String imageThumbnail;
    private int imagePrice;

    // 5. 답변 정보 (DB: ANSWER 테이블 JOIN)
    private String answerContent;
    private Date answerDate;

    // --- 생성자 ---
    public InquiryDTO() {}

    // --- Getter & Setter (CamelCase 통일) ---
    public int getInquiryId() { return inquiryId; }
    public void setInquiryId(int inquiryId) { this.inquiryId = inquiryId; }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }

    public int getImageId() { return imageId; }
    public void setImageId(int imageId) { this.imageId = imageId; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getType() { return type; }
    public void setType(String type) { this.type = type; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public Date getWriteDate() { return writeDate; }
    public void setWriteDate(Date writeDate) { this.writeDate = writeDate; }
    
    // [추가된 필드]
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getUserName() { return userName; }
    public void setUserName(String userName) { this.userName = userName; }

    public String getFileName() { return fileName; }
    public void setFileName(String fileName) { this.fileName = fileName; }

    public String getImageTitle() { return imageTitle; }
    public void setImageTitle(String imageTitle) { this.imageTitle = imageTitle; }

    public String getImageThumbnail() { return imageThumbnail; }
    public void setImageThumbnail(String imageThumbnail) { this.imageThumbnail = imageThumbnail; }

    public int getImagePrice() { return imagePrice; }
    public void setImagePrice(int imagePrice) { this.imagePrice = imagePrice; }

    public String getAnswerContent() { return answerContent; }
    public void setAnswerContent(String answerContent) { this.answerContent = answerContent; }

    public Date getAnswerDate() { return answerDate; }
    public void setAnswerDate(Date answerDate) { this.answerDate = answerDate; }

    // --- 편의 메서드 ---
    
    // 유형 코드를 한글로 변환
    public String getTypeLabel() {
        if ("LIC".equals(this.type)) return "상품/라이선스";
        if ("ORD".equals(this.type)) return "결제/주문";
        if ("GEN".equals(this.type)) return "일반 문의";
        return this.type; // 매칭되는 게 없으면 코드 그대로 반환
    }
    
    @Override
    public String toString() {
        return "InquiryDTO [inquiryId=" + inquiryId + ", userId=" + userId + ", title=" + title + ", status=" + status + "]";
    }
}