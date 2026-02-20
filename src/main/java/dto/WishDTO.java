package dto;

public class WishDTO {
	private int wishId; // 고유 번호
	private String userId; // 사용자 ID
	private int imageId; // 이미지(상품) ID
	private String title; // 이미지 제목 (조인으로 가져옴)
	private String thumbnailUrl; // 썸네일 경로 (조인으로 가져옴)
	private int price; // 가격 (조인으로 가져옴)

	public WishDTO() {
	}

	public WishDTO(int wishId, String userId, int imageId, String title, String thumbnailUrl, int price) {
		this.wishId = wishId;
		this.userId = userId;
		this.imageId = imageId;
		this.title = title;
		this.thumbnailUrl = thumbnailUrl;
		this.price = price;
	}

	// Getters and Setters
	public int getWishId() {
		return wishId;
	}

	public void setWishId(int wishId) {
		this.wishId = wishId;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public int getImageId() {
		return imageId;
	}

	public void setImageId(int imageId) {
		this.imageId = imageId;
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

	public int getPrice() {
		return price;
	}

	public void setPrice(int price) {
		this.price = price;
	}
}