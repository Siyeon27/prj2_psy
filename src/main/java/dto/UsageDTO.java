package dto;

import java.sql.Timestamp;

public class UsageDTO {
    private int purchaseId;
    private String userId;
    private int imageId;
    private int purchaseCredit;
    private Timestamp purchaseDate;
    private String isCanceled;
    
    private String title;
    private String thumbnailUrl;

    public UsageDTO() {}

    public int getPurchaseId() { return purchaseId; }
    public void setPurchaseId(int purchaseId) { this.purchaseId = purchaseId; }
    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }
    public int getImageId() { return imageId; }
    public void setImageId(int imageId) { this.imageId = imageId; }
    public int getPurchaseCredit() { return purchaseCredit; }
    public void setPurchaseCredit(int purchaseCredit) { this.purchaseCredit = purchaseCredit; }
    public Timestamp getPurchaseDate() { return purchaseDate; }
    public void setPurchaseDate(Timestamp purchaseDate) { this.purchaseDate = purchaseDate; }
    public String getIsCanceled() { return isCanceled; }
    public void setIsCanceled(String isCanceled) { this.isCanceled = isCanceled; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getThumbnailUrl() { return thumbnailUrl; }
    public void setThumbnailUrl(String thumbnailUrl) { this.thumbnailUrl = thumbnailUrl; }
}