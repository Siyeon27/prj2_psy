package dto;

import java.sql.Timestamp;

public class CommentDTO {
    // ==========================================
    // [기본 필드]
    // ==========================================
    private int commentId;      
    private int imageId;        
    private String userId;      
    private String content;     
    private Timestamp commentDate; // 시:분:초 유지를 위해 Timestamp 사용
    
    // ==========================================
    // [JOIN 필드]
    // ==========================================
    private String title;       // 상품명 (imageTitle 대신 사용)
    private String thumbnailUrl;// 썸네일 (이미지 관련 URL 통일)
    private String userName;    // 작성자 이름
    private String category;    // 카테고리명

    // ==========================================
    // [생성자]
    // ==========================================
    public CommentDTO() {
        super();
    }

    // ==========================================
    // [Getters and Setters]
    // ==========================================
    public int getCommentId() { 
        return commentId; 
    }
    public void setCommentId(int commentId) { 
        this.commentId = commentId; 
    }

    public int getImageId() { 
        return imageId; 
    }
    public void setImageId(int imageId) { 
        this.imageId = imageId; 
    }

    public String getUserId() { 
        return userId; 
    }
    public void setUserId(String userId) { 
        this.userId = userId; 
    }

    public String getContent() { 
        return content; 
    }
    public void setContent(String content) { 
        this.content = content; 
    }

    public Timestamp getCommentDate() { 
        return commentDate; 
    }
    public void setCommentDate(Timestamp commentDate) { 
        this.commentDate = commentDate; 
    }

    public String getTitle() { 
        return title; 
    }
    public void setTitle(String title) { 
        this.title = title; 
    }

    public String getThumbnailUrl() { 
        return thumbnailUrl; 
    }
    public void setThumbnailUrl(String thumbnailUrl) { 
        this.thumbnailUrl = thumbnailUrl; 
    }

    public String getUserName() { 
        return userName; 
    }
    public void setUserName(String userName) { 
        this.userName = userName; 
    }

    public String getCategory() { 
        return category; 
    }
    public void setCategory(String category) { 
        this.category = category; 
    }

    // ==========================================
    // [toString]
    // ==========================================
    @Override
    public String toString() {
        return "CommentDTO ["
                + "commentId=" + commentId 
                + ", imageId=" + imageId 
                + ", userId=" + userId 
                + ", content=" + content 
                + ", commentDate=" + commentDate 
                + ", title=" + title 
                + ", thumbnailUrl=" + thumbnailUrl 
                + ", userName=" + userName 
                + ", category=" + category 
                + "]";
    }
}