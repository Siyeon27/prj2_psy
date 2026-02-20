package service;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import dao.WishDAO;
import dto.WishDTO;

public class WishService {
    
    private WishDAO wishDAO;

    public WishService() {
        this.wishDAO = WishDAO.getInstance();
    }

    // 내 위시리스트 가져오기
    public List<WishDTO> getMyWishList(String userId) {
        List<WishDTO> list = null;
        try {
            // DAO 호출 (기본 정렬)
            list = wishDAO.selectWishList(userId);
        } catch (SQLException e) {
            e.printStackTrace();
            list = new ArrayList<>(); // 에러 시 빈 리스트 반환
        }
        return list;
    }
    
    /**
     * 내 위시리스트 가져오기 (정렬 옵션 추가)
     * @param userId 사용자 ID
     * @param sort 정렬 기준 (recent, oldest 등)
     */
    public List<WishDTO> getWishList(String userId, String sort) {
        List<WishDTO> list = null;
        try {
            // DAO 호출
            list = wishDAO.selectWishList(userId, sort);
        } catch (SQLException e) {
            e.printStackTrace();
            list = new ArrayList<>(); // 에러 시 빈 리스트 반환
        }
        return list;
    }

    // 좋아요 토글 기능 (있으면 삭제, 없으면 추가)
    // return: true(추가됨), false(삭제됨)
    public boolean toggleWish(String userId, int imageId) {
        boolean isAdded = false;
        try {
            int count = wishDAO.checkWishExist(userId, imageId);
            if (count > 0) {
                // 이미 존재하면 삭제
                wishDAO.deleteWish(userId, imageId);
                isAdded = false;
            } else {
                // 없으면 추가
                wishDAO.insertWish(userId, imageId);
                isAdded = true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return isAdded;
    }
    
    /**
     * 좋아요 총 개수 조회
     * - 이미지 상세 페이지나, AJAX 응답에서 숫자를 갱신할 때 사용
     */
    public int getWishCount(int imageId) {
        int count = 0;
        try {
            // WishDAO에 새로 만든 selectTotalWishCount 호출
            count = wishDAO.selectTotalWishCount(imageId);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return count;
    }

    /**
     * [통합됨] 사용자 별 찜 목록 가져오기 (관리자/다른 사용자 조회용)
     * - 텍스트 파일의 기능 통합
     */
    public List<WishDTO> findWishlistMember(String userId) {
        List<WishDTO> list = null;
        try {
            // DAO의 기본 조회 메서드 재사용
            list = wishDAO.selectWishList(userId);
        } catch (SQLException e) {
            e.printStackTrace();
            list = new ArrayList<>();
        }
        return list;
    }
    
    /**
     * [추가] 내가 좋아요를 눌렀는지 확인 (화면 표시용)
     * return: true(눌렀음), false(안눌렀음)
     */
    public boolean isLiked(String userId, int imageId) {
        boolean result = false;
        try {
            // 이미 DAO에 만들어두신 checkWishExist 활용!
            if (wishDAO.checkWishExist(userId, imageId) > 0) {
                result = true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }
}