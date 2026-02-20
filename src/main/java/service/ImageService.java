package service;

import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;

import util.Pagination;
import dao.CategoryDAO;
import dao.ImageDAO;
import dto.CategoryDTO;
import dto.ImageDTO;

public class ImageService {
    
    private static ImageService instance = new ImageService();
    
    private ImageService() { }
    
    public static ImageService getInstance() {
        return instance;
    }
    
    private ImageDAO imageDAO = ImageDAO.getInstance();
    private CategoryDAO categoryDAO = CategoryDAO.getInstance();
    
    // =========================================================
    // 1. 사용자/메인/검색 기능 (코드 2번 기준 우선 적용)
    // =========================================================

    /**
     * [메인/검색 화면용] 카테고리 목록 가져오기
     * @return
     */
    public List<CategoryDTO> getCategoryList() {
        List<CategoryDTO> list = null;
        try {
            list = categoryDAO.selectAll();
        } catch (SQLException | IOException e) {
            e.printStackTrace();
        }
        return list;
    }//getCategoryList
  
    /**
     * [검색 기능] 키워드 검색 결과 가져오기
     * @param keyword
     * @return
     */
    public List<ImageDTO> searchImage(String keyword, int categoryId) {
        List<ImageDTO> list = new ArrayList<>();
        try {
            // 1. 카테고리 ID가 넘어왔다면, 카테고리로 필터링 (최우선)
            if (categoryId > 0) {
                list = imageDAO.selectByCategoryId(categoryId);
            } 
            // 2. 카테고리 ID가 없고 키워드만 있다면, 키워드로 검색
            else if (keyword != null && !keyword.trim().isEmpty()) {
                list = imageDAO.selectByKeyword(keyword); 
            } 
            // 3. 아무것도 없다면, 전체 목록 조회
            else {
                list = imageDAO.selectProductList(); 
            }
        } catch (SQLException | IOException e) {
            e.printStackTrace();
        }
        return list;
    }//searchImage
    
    /**
     * [더보기 버튼용 - 확장형] 키워드와 카테고리를 포함한 페이징
     * (코드 2번 기준)
     */
    public List<ImageDTO> getMoreImages(String keyword, int categoryId, int start, int end) {
        List<ImageDTO> list = new ArrayList<>();
        try {
            list = imageDAO.selectImagesByPage(keyword, categoryId, start, end);
        } catch (SQLException | IOException e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * [더보기 버튼용 - 기본형] 단순 범위 페이징
     * (코드 1번 기능 유지 - 메인 페이지 등에서 사용)
     */
    public List<ImageDTO> getMoreImages(int start, int end) {
        List<ImageDTO> list = new ArrayList<>();
        try {
            list = imageDAO.selectImagesByPage(start, end);
        } catch (SQLException | IOException e) {
            e.printStackTrace();
        }
        return list;
    }
    
    /**
     * [상세 페이지] 이미지 상세 정보 가져오기
     * @param imageId
     * @return
     */
    public ImageDTO getImageDetail(int imageId) {
        ImageDTO dto = null;
        try {
            // 1. 조회수 증가 (상세페이지 들어갔으니까!)
            imageDAO.updateview(imageId);
            
            // 2. 상세 정보 가져오기
            dto = imageDAO.selectOne(imageId);
            
        } catch (SQLException | IOException e) {
            e.printStackTrace();
        }
        return dto;
    }//getImageDetail
    
    /**
     * [메인 페이지] 인기 테마 가져오기
     * @return
     */
    public List<ImageDTO> getMainPopularThemes() {
        List<ImageDTO> list = null;
        try {
            list = imageDAO.selectPopularThemes();
        } catch (SQLException | IOException e) {
            e.printStackTrace();
        }
        return list;
    }//getMainPopularThemes
    
    /**
     * [메인 페이지] 요즘 트렌드 이미지 (조회수 높은 순)
     * @return
     */
    public List<ImageDTO> selectBestImages() {
        List<ImageDTO> list = null;
        try {
            // [수정] selectRecentList(최신순) 대신 selectBestImages(인기순)를 호출
            list = imageDAO.selectBestImages(); 
        } catch (SQLException | IOException e) {
            e.printStackTrace();
        }
        return list;
    }//getBestImageList
    
    /**
     * 문의 작성 페이지용 간단한 이미지 정보 (조회수 증가 X)
     * - 썸네일, 제목, 가격 등 표시용
     */
    public ImageDTO getSimpleImageDetail(int imageId) {
        ImageDTO dto = null;
        try {
            // 조회수 증가 없이 정보만 가져옴
            dto = imageDAO.selectImageDetail(imageId);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return dto;
    }

    // =========================================================
    // 2. 관리자/등록/수정 관련 메서드 (코드 1번에서 가져옴)
    // =========================================================
    
    /**
     * 상품 상세 조회 (관리자용)
     */
    public ImageDTO getProductDetail(String title) {
        ImageDTO iDTO = null;
        try {
            iDTO = imageDAO.selectOneProductByTitle(title);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return iDTO;
    }

    /**
     * 상품 검색 및 리스트 조회 (관리자용 복합 검색)
     */
    public List<ImageDTO> searchProducts(Map<String, String> searchConditions) {
        List<ImageDTO> list = new ArrayList<>();
        try {
            list = imageDAO.selectProductsBySearch(searchConditions); 
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    } 
    
    /**
     * 상품 추가
     */
    public boolean addProduct(ImageDTO iDTO) {
        boolean flag = false;
        try {
            // 1. 필수 값 체크
            if (iDTO.getTitle() == null || iDTO.getTitle().trim().isEmpty()) {
                return false;
            }
            
            // 2. DAO의 insertProduct 호출 
            int result = imageDAO.insertProduct(iDTO);
            
            if(result > 0) {
                flag = true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return flag;
    }

    /**
     * 상품 수정
     */
    public boolean updateProduct(ImageDTO iDTO) {
        try {
            return imageDAO.updateProduct(iDTO) > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * 단일 상품 삭제
     */
    public boolean removeProduct(int imageId) {
        try {
            return imageDAO.deleteProduct(imageId) > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * 다중 상품 삭제
     */
    public boolean removeMultipleProducts(String[] ids) {
        if (ids == null || ids.length == 0) {
            return false;
        }

        boolean success = false;
        try {
            int result = imageDAO.deleteMultipleProducts(ids);
            if (result > 0) {
                success = true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            success = false;
        }
        return success;
    }
    
    /**
     * 상품명 중복 체크
     */
    public boolean checkDuplicateName(String productName) {
        return imageDAO.checkDuplicateName(productName);
    }

    /**
     * HTTP 요청 파라미터를 분석하여 필터링된 리스트 반환 (관리자용)
     */
    public List<ImageDTO> getFilteredProducts(HttpServletRequest request) {
        String productName = request.getParameter("productName");
        String priceRange = request.getParameter("priceRange");
        String extension = request.getParameter("extension");
        String displayStatus = request.getParameter("displayStatus");
        String category = request.getParameter("category");

        Map<String, String> searchConditions = new HashMap<>();
        searchConditions.put("productName", productName);
        searchConditions.put("priceRange", priceRange);
        searchConditions.put("extension", extension);
        searchConditions.put("displayStatus", displayStatus);
        searchConditions.put("category", category);

        // 내부 searchProducts 메서드 호출
        return searchProducts(searchConditions);
    }
    
    /**
     * 페이지네이션 객체 생성 (관리자용)
     */
    public Pagination<ImageDTO> getProductPage(HttpServletRequest request) {
        List<ImageDTO> allProducts = getFilteredProducts(request);
        String pageParam = request.getParameter("currentPage");
        
        // 10개 단위 페이징
        return new Pagination<ImageDTO>(allProducts, pageParam, 10);
    }
    
    /**
     * 상품 상세 조회 (ID 기준 - 관리자 수정용 등)
     */
    public ImageDTO getProductDetailById(int imageId) {
        try {
            return imageDAO.selectOneProductById(imageId);
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }
    
    /**
     * 키워드 포함 상품 등록 (JSP 호출용)
     */
    public boolean registerImageWithKeywords(ImageDTO iDTO, List<String> keywords) {
        try {
            // DTO에 키워드 설정
            iDTO.setKeywords(keywords);
            // insertProduct 내부에서 키워드 처리까지 수행됨 (DAO 로직)
            int result = imageDAO.insertProduct(iDTO);
            return result > 0;
            
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
 
}