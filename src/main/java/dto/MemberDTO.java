package dto;

import java.sql.Date;

public class MemberDTO {
	// 기본 회원 정보 (USERS 테이블)
	private String userId;
	private String email;
	private String password;
	private String name;
	private String phone;
	private String profileImage;
	private Date joinDate;
	private String userType; // 'U':일반, 'A':관리자
	private String isWithdrawn; // 'N':가입, 'Y':탈퇴

	// 부가 정보 (USER_CREDIT 테이블 등에서 가져올 정보)
	private int currentCredit; // 현재 보유 크레딧
	private int totalCredit; // 누적 크레딧 (필요 시)
	private int downloads; // 다운로드 횟수

	public MemberDTO() {
	}

	// 전체 필드 생성자
	public MemberDTO(String userId, String email, String password, String name, String phone, String profileImage,
			Date joinDate, String userType, String isWithdrawn, int currentCredit, int totalCredit, int downloads) {
		this.userId = userId;
		this.email = email;
		this.password = password;
		this.name = name;
		this.phone = phone;
		this.profileImage = profileImage;
		this.joinDate = joinDate;
		this.userType = userType;
		this.isWithdrawn = isWithdrawn;
		this.totalCredit = totalCredit;
		this.downloads = downloads;
		this.currentCredit=currentCredit;
	}

	// Getter & Setter
	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public String getPassword() {
		return password;
	}

	public void setPassword(String password) {
		this.password = password;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public String getPhone() {
		return phone;
	}

	public void setPhone(String phone) {
		this.phone = phone;
	}

	public String getProfileImage() {
		return profileImage;
	}

	public void setProfileImage(String profileImage) {
		this.profileImage = profileImage;
	}

	public Date getJoinDate() {
		return joinDate;
	}

	public void setJoinDate(Date joinDate) {
		this.joinDate = joinDate;
	}

	public String getUserType() {
		return userType;
	}

	public void setUserType(String userType) {
		this.userType = userType;
	}

	public String getIsWithdrawn() {
		return isWithdrawn;
	}

	public void setIsWithdrawn(String isWithdrawn) {
		this.isWithdrawn = isWithdrawn;
	}

	public int getCurrentCredit() {
		return currentCredit;
	}

	public void setCurrentCredit(int currentCredit) {
		this.currentCredit = currentCredit;
	}

	public int getTotalCredit() {
		return totalCredit;
	}

	public void setTotalCredit(int totalCredit) {
		this.totalCredit = totalCredit;
	}

	public int getDownloads() {
		return downloads;
	}

	public void setDownloads(int downloads) {
		this.downloads = downloads;
	}

	@Override
	public String toString() {
		return "MemberDTO [userId=" + userId + ", name=" + name + ", credit=" + currentCredit + "]";
	}
}