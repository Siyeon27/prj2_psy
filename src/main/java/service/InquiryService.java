package service;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import dao.InquiryDAO;
import dto.InquiryDTO;

public class InquiryService {
    
    private static InquiryService instance;
    private InquiryDAO inquiryDAO;

    private InquiryService() {
        this.inquiryDAO = InquiryDAO.getInstance();
    }

    public static InquiryService getInstance() {
        if (instance == null) {
            instance = new InquiryService();
        }
        return instance;
    }

    /**
     * [조회] 총 문의글 수
     */
    public int getInquiryCount(String userId, String searchField, String searchText, String searchType) {
        int count = 0;
        try {
            count = inquiryDAO.selectTotalCount(userId, searchField, searchText, searchType);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return count;
    }

    /**
     * [조회] 문의 목록 가져오기 (페이징)
     */
    public List<InquiryDTO> getMyInquiryList(String userId, int page, int pageSize, String searchField, String searchText, String searchType) {
        int startRow = (page - 1) * pageSize + 1;
        int endRow = page * pageSize;
        
        List<InquiryDTO> list = null;
        try {
            list = inquiryDAO.selectInquiryList(userId, startRow, endRow, searchField, searchText, searchType);
        } catch (SQLException e) {
            e.printStackTrace();
            list = new ArrayList<>();
        }
        return list;
    }
    
    /**
     * [조회] 문의 상세 정보 가져오기
     */
    public InquiryDTO getInquiryDetail(int inquiryId) {
        InquiryDTO dto = null;
        try {
            dto = inquiryDAO.selectInquiryDetail(inquiryId);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return dto;
    }

    /**
     * [수정] 문의글 등록하기
     */
    public boolean registerInquiry(InquiryDTO dto) {
        boolean isSuccess = false;
        try {
            int pk = inquiryDAO.selectNextInquiryId();
            if(pk == 0) return false;
            
            dto.setInquiryId(pk);

            int result = inquiryDAO.insertInquiry(dto);

            if (result > 0 && dto.getFileName() != null) {
                inquiryDAO.insertAttachment(pk, dto.getFileName());
            }

            if (result > 0) isSuccess = true;
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return isSuccess;
    }
    
    /**
     * 문의글 삭제
     */
    public boolean deleteInquiry(int inquiryId) {
        boolean isSuccess = false;
        try {
            int result = inquiryDAO.deleteInquiry(inquiryId);
            if (result > 0) isSuccess = true;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return isSuccess;
    }
    
    /**
     * [관리자] 문의 목록 조회
     */
    public List<InquiryDTO> getAdminInquiryList(String startDate, String endDate, String category, String replyStatus, int page) {
        int pageSize = 10;
        int startRow = (page - 1) * pageSize + 1;
        int endRow = page * pageSize;
        
        List<InquiryDTO> list = null;
        try {
            list = inquiryDAO.selectAdminInquiryList(startDate, endDate, category, replyStatus, startRow, endRow);
        } catch (SQLException e) {
            e.printStackTrace();
            list = new ArrayList<>();
        }
        return list;
    }

    /**
     * [관리자] 문의글 삭제
     */
    public boolean removeInquiry(int id) {
        try {
            int result = inquiryDAO.deleteInquiry(id);
            return result > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * 사용자 ID에 맞는 전체 문의 목록 조회 (페이징 없음)
     */
    public List<InquiryDTO> showMemberInquiries(String userId) {
        List<InquiryDTO> list = null;
        try {
            list = inquiryDAO.selectMyInquiries(userId);
        } catch (SQLException e) {
            e.printStackTrace();
            list = new ArrayList<>();
        }
        return list;
    }
    
    /**
     * [수정] 문의글 수정하기 (추가됨)
     */
    public boolean modifyInquiry(InquiryDTO dto) {
        boolean isSuccess = false;
        try {
            // 1. 기본 정보 수정
            int result = inquiryDAO.updateInquiry(dto);
            
            // 2. 첨부파일이 변경된 경우 (새 파일명이 있을 때)
            if (result > 0 && dto.getFileName() != null) {
                // 기존 첨부파일 기록 삭제
                inquiryDAO.deleteAttachment(dto.getInquiryId());
                // 새 첨부파일 등록
                inquiryDAO.insertAttachment(dto.getInquiryId(), dto.getFileName());
            }

            if (result > 0) isSuccess = true;
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return isSuccess;
    }
    
    /**
     * [관리자] 검색 조건에 맞는 문의글 총 개수 조회 (추가됨)
     */
    public int getAdminInquiryCount(String startDate, String endDate, String category, String replyStatus) {
        int count = 0;
        try {
            count = inquiryDAO.countAdminInquiryList(startDate, endDate, category, replyStatus);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return count;
    }
}