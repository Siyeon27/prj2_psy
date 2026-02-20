package dto;

import java.sql.Date;

public class DownloadDTO {
    // 1. 기본 테이블 컬럼 (DOWNLOAD / IMAGE_PURCHASE)
    private int downloadId;     // download_id 또는 purchase_id
    private String userId;      // user_id
    private int imageId;        // image_id
    private Date startDate;     // start_date (다운로드 시작일)
    private Date endDate;       // end_date (다운로드 만료일)
    private Date purchaseDate;  // purchase_date (구매일) - [추가됨]
    private String isCanceled;  // is_canceled (Y/N)
    
    // 2. 조인(JOIN) 데이터 & 화면 표시용
    private String title;           // 상품명
    private String thumbnailUrl;    // 썸네일 경로
    private String fileUrl;         // 원본 파일 경로 - [추가됨]
    private String extension;       // 확장자
    private String userName;        // 구매자 이름 - [추가됨]
    private int price;              // 가격 - [추가됨]
    private int remainingDays;      // 남은 기간
    private String status;          // 상태 (만료, 다운로드 가능 등)
    private int downloadStatus;     // 다운로드 상태 코드 - [추가됨]

    public DownloadDTO() {}

    // --- Getters & Setters ---

    public int getDownloadId() { return downloadId; }
    public void setDownloadId(int downloadId) { this.downloadId = downloadId; }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }

    public int getImageId() { return imageId; }
    public void setImageId(int imageId) { this.imageId = imageId; }

    public Date getStartDate() { return startDate; }
    public void setStartDate(Date startDate) { this.startDate = startDate; }

    public Date getEndDate() { return endDate; }
    public void setEndDate(Date endDate) { this.endDate = endDate; }

    public Date getPurchaseDate() { return purchaseDate; }
    public void setPurchaseDate(Date purchaseDate) { this.purchaseDate = purchaseDate; }

    public String getIsCanceled() { return isCanceled; }
    public void setIsCanceled(String isCanceled) { this.isCanceled = isCanceled; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getThumbnailUrl() { return thumbnailUrl; }
    public void setThumbnailUrl(String thumbnailUrl) { this.thumbnailUrl = thumbnailUrl; }

    public String getFileUrl() { return fileUrl; }
    public void setFileUrl(String fileUrl) { this.fileUrl = fileUrl; }

    public String getExtension() { return extension; }
    public void setExtension(String extension) { this.extension = extension; }

    public String getUserName() { return userName; }
    public void setUserName(String userName) { this.userName = userName; }

    public int getPrice() { return price; }
    public void setPrice(int price) { this.price = price; }

    public int getRemainingDays() { return remainingDays; }
    public void setRemainingDays(int remainingDays) { this.remainingDays = remainingDays; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public int getDownloadStatus() { return downloadStatus; }
    public void setDownloadStatus(int downloadStatus) { this.downloadStatus = downloadStatus; }

    @Override
    public String toString() {
        return "DownloadDTO [downloadId=" + downloadId + ", userId=" + userId + ", title=" + title + ", status=" + status + "]";
    }
}