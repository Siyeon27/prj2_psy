package service;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import dao.CommentDAO;
import dto.CommentDTO;

public class CommentService {
    
    private CommentDAO commentDAO;

    public CommentService() {
        this.commentDAO = CommentDAO.getInstance();
    }

    // ==========================================================
    // [관리자용 기능]
    // ==========================================================

    // [1] 관리자용 댓글 목록 조회 (검색 + 페이징)
    public List<CommentDTO> getAdminCommentList(String startDate, String endDate, 
                                                String category, String keyword, 
                                                int page) {
        List<CommentDTO> list = new ArrayList<>();
        int pageSize = 10;
        int startRow = (page - 1) * pageSize;

        try {
            list = commentDAO.selectAdminCommentList(startDate, endDate, category, keyword, startRow, pageSize);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // [2] 전체 개수 조회 (페이징 계산용)
    public int getTotalCount(String startDate, String endDate, String category, String keyword) {
        int count = 0;
        try {
            count = commentDAO.selectCommentCount(startDate, endDate, category, keyword);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return count;
    }

    // ==========================================================
    // [공통 및 사용자 기능]
    // ==========================================================

    /**
     * 댓글 삭제 (통합됨: 두 코드 모두 메소드명이 removeComment로 동일)
     */
    public boolean removeComment(int commentId) {
        boolean isSuccess = false;
        try {
            int result = commentDAO.deleteComment(commentId);
            if (result > 0) isSuccess = true;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return isSuccess;
    }

    /**
     * [Code A 스타일] 내 댓글 목록 가져오기
     */
    public List<CommentDTO> getMyComments(String userId) {
        List<CommentDTO> list = null;
        try {
            list = commentDAO.selectMyComments(userId);
        } catch (SQLException e) {
            System.out.println("[Service Error] 댓글 조회 중 오류 발생 (getMyComments)");
            e.printStackTrace();
            list = new ArrayList<>(); 
        }
        return list;
    }
    
    /**
     * [Code B 스타일] 사용자 아이디 당 댓글 가져옴
     * - 요청하신 대로 메소드명이 다르기 때문에 제거하지 않고 남겨둠.
     * - 기능은 getMyComments와 동일 (같은 DAO 호출)
     */
    public List<CommentDTO> findCommentsMember(String userId) {
        List<CommentDTO> result = new ArrayList<>();
        try {
            result = commentDAO.selectMyComments(userId);
        } catch (SQLException e) {
            System.out.println("[Service Error] 댓글 조회 중 오류 발생 (findCommentsMember)");
            e.printStackTrace();
        }
        return result;
    }
    
    /**
     * [Code B 기능] 댓글 ID로 작성자(UserID) 찾기
     */
    public String findUser(int commentId) {
        String userId = null;
        try {
            userId = commentDAO.selectUserId(commentId);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return userId;
    }
    
 // [추가] 특정 이미지의 댓글 목록 가져오기
    public List<CommentDTO> getCommentsByImage(int imageId) {
        List<CommentDTO> list = new ArrayList<>();
        try {
            list = commentDAO.selectCommentsByImage(imageId);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // [추가] 댓글 쓰기
    public boolean addComment(CommentDTO dto) {
        boolean isSuccess = false;
        try {
            if (commentDAO.insertComment(dto) > 0) isSuccess = true;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return isSuccess;
    }

    // [추가] 댓글 수정
    public boolean modifyComment(int commentId, String content) {
        boolean isSuccess = false;
        try {
            if (commentDAO.updateComment(commentId, content) > 0) isSuccess = true;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return isSuccess;
    }
    

    // [추가] 카테고리 이름 목록 가져오기
    public List<String> getCategoryNameList() {
        List<String> list = new ArrayList<>();
        try {
            list = commentDAO.selectCategoryNameList();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}