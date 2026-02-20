package dao;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import dto.ImageDTO;
import getconnection.GetConnection;

public class ImageDAO {
    
    private static ImageDAO iDAO;
    
    private ImageDAO() { }
    
    public static ImageDAO getInstance() {
        if(iDAO == null) {
            iDAO = new ImageDAO();
        }
        return iDAO;
    }//getInstance

    // =========================================================
    // 1. 조회 관련 메서드 (사용자/메인 화면/검색) - [코드 2 기준 통합]
    // =========================================================

    // 상세조회 (이미지 정보 + 키워드)
    public ImageDTO selectOne(int imageId) throws SQLException, IOException {
        ImageDTO dto = null;
        GetConnection db = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = db.getConn();
            
            // 4-1. 이미지 정보 조회
            String selectDetail = "select * from image where image_id = ?";
            pstmt = con.prepareStatement(selectDetail);
            pstmt.setInt(1, imageId);
            rs = pstmt.executeQuery();
            
            if(rs.next()) {
                dto = new ImageDTO();
                dto.setImageId(rs.getInt("image_id"));
                dto.setCategoryId(rs.getInt("category_id"));
                dto.setTitle(rs.getString("title"));
                dto.setSummary(rs.getString("summary"));
                dto.setExtension(rs.getString("extension"));
                dto.setFileUrl(rs.getString("file_url"));
                dto.setThumbnailUrl(rs.getString("thumbnail_url"));
                dto.setFileSize(rs.getInt("file_size"));
                dto.setPrice(rs.getInt("price"));
                dto.setViews(rs.getInt("views"));
                dto.setOnSale(rs.getString("on_sale"));
                
                // 4-2. 키워드 리스트 가져와서 DTO에 넣기 (메서드 분리)
                dto.setKeywords(selectKeywordsByImageId(con, imageId));
            }
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return dto;
    }//selectOne
    
    // 특정 이미지의 키워드 목록만 가져오는 헬퍼 메서드
    private List<String> selectKeywordsByImageId(Connection conn, int imageId) {
        List<String> list = new ArrayList<>();
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String selectKeywords = "select keyword from keyword where image_id = ? order by keyword_id asc";
        
        try {
            pstmt = conn.prepareStatement(selectKeywords);
            pstmt.setInt(1, imageId);
            rs = pstmt.executeQuery();
            while(rs.next()) {
                list.add(rs.getString("KEYWORD"));
            }
        } catch(Exception e) {
            e.printStackTrace();
        } finally {
            // Connection은 닫지 않음 (부모가 씀)
            try { if(rs!=null) rs.close(); if(pstmt!=null) pstmt.close(); } catch(Exception e) {}
        }
        return list;
    }//selectKeywordsByImageId
    
    // 전체 목록 조회 (최신순 48개)
    public List<ImageDTO> selectProductList() throws SQLException, IOException {
        List<ImageDTO> list = new ArrayList<>();
        GetConnection db = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
           con = db.getConn();
            String selectProductList = "SELECT * FROM (SELECT * FROM IMAGE ORDER BY image_ID DESC) WHERE ROWNUM <= 48";
            pstmt = con.prepareStatement(selectProductList);
            rs = pstmt.executeQuery();
            
            while(rs.next()) {
                ImageDTO dto = new ImageDTO();
                dto.setImageId(rs.getInt("image_id"));
                dto.setTitle(rs.getString("title"));
                dto.setThumbnailUrl(rs.getString("thumbnail_url"));
                dto.setPrice(rs.getInt("price"));
                // 필요한 컬럼 더 추가 가능
                list.add(dto);
            }
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }//selectProductList
    
    /**
     * [기본형] 페이지 네이션용 (범위만 지정)
     * - 코드 1번의 기능을 유지하기 위해 남겨둠
     */
    public List<ImageDTO> selectImagesByPage(int startRow, int endRow) throws SQLException, IOException {
        List<ImageDTO> list = new ArrayList<>();
        GetConnection db = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = db.getConn();
            
            String sql = "SELECT * FROM ( "
                       + "    SELECT A.*, ROWNUM AS RNUM FROM ( "
                       + "        SELECT * FROM IMAGE ORDER BY IMAGE_ID DESC "
                       + "    ) A "
                       + ") WHERE RNUM BETWEEN ? AND ?";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, startRow); 
            pstmt.setInt(2, endRow);   
            
            rs = pstmt.executeQuery();
            
            while(rs.next()) {
                ImageDTO dto = new ImageDTO();
                dto.setImageId(rs.getInt("image_id"));
                dto.setTitle(rs.getString("title"));
                dto.setThumbnailUrl(rs.getString("thumbnail_url"));
                dto.setPrice(rs.getInt("price"));
                list.add(dto);
            }
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }

    /**
     * [확장형] 페이지 네이션 + 검색 + 카테고리 필터링
     * - 코드 2번 기준 (기능이 더 강력함)
     */
    public List<ImageDTO> selectImagesByPage(String keyword, int categoryId, int startRow, int endRow) throws SQLException, IOException {
        List<ImageDTO> list = new ArrayList<>();
        GetConnection db = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = db.getConn();
            
            // StringBuilder로 동적 쿼리 생성
            StringBuilder ImagesByPage = new StringBuilder();
            ImagesByPage.append("SELECT * FROM ( ");
            ImagesByPage.append("    SELECT A.*, ROWNUM AS RNUM FROM ( ");
            ImagesByPage.append("        SELECT DISTINCT i.* FROM IMAGE i ");
            ImagesByPage.append("        LEFT JOIN KEYWORD k ON i.IMAGE_ID = k.IMAGE_ID ");
            
            if (categoryId > 0) {
                ImagesByPage.append("        WHERE i.CATEGORY_ID = ? ");
            } else if (keyword != null && !keyword.trim().isEmpty()) {
                ImagesByPage.append("        WHERE k.KEYWORD LIKE ? OR i.TITLE LIKE ? ");
            }
            ImagesByPage.append("        ORDER BY i.IMAGE_ID DESC ");
            ImagesByPage.append("    ) A ");
            ImagesByPage.append(") WHERE RNUM BETWEEN ? AND ?");
            
            pstmt = con.prepareStatement(ImagesByPage.toString());
            
            int idx = 1;
            if (categoryId > 0) {
                pstmt.setInt(idx++, categoryId);
            } else if (keyword != null && !keyword.trim().isEmpty()) {
                String pattern = "%" + keyword + "%";
                pstmt.setString(idx++, pattern); // keyword 검색
                pstmt.setString(idx++, pattern); // title 검색
            }
            
            pstmt.setInt(idx++, startRow);
            pstmt.setInt(idx++, endRow);
            
            rs = pstmt.executeQuery();
            
            while(rs.next()) {
                ImageDTO dto = new ImageDTO();
                dto.setImageId(rs.getInt("image_id"));
                dto.setTitle(rs.getString("title"));
                dto.setThumbnailUrl(rs.getString("thumbnail_url"));
                dto.setPrice(rs.getInt("price"));
                list.add(dto);
            }
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }
   
    // 인기 키워드 테마 (메인 페이지용)
    public List<ImageDTO> selectPopularThemes() throws SQLException, IOException {
        List<ImageDTO> list = new ArrayList<>();
        GetConnection db = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = db.getConn();
            String selectPopularThemes = "SELECT keyword, thumbnail_url "
                    + "FROM ( "
                    + "    SELECT k.keyword, i.thumbnail_url, COUNT(*) as cnt "
                    + "    FROM keyword k "
                    + "    JOIN image i ON k.image_id = i.image_id "
                    + "    GROUP BY k.keyword, i.thumbnail_url "
                    + "    ORDER BY cnt DESC "
                    + ") WHERE ROWNUM <= 10";
            
            pstmt = con.prepareStatement(selectPopularThemes);
            rs = pstmt.executeQuery();
            
            while(rs.next()) {
                ImageDTO dto = new ImageDTO();
                dto.setTitle(rs.getString("KEYWORD"));
                dto.setThumbnailUrl(rs.getString("THUMBNAIL_URL"));
                list.add(dto);
            }
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }//selectPopularThemes
    
    // 조회수 증가
    public void updateview(int imageId) throws SQLException, IOException {
        GetConnection db = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        
        try {
            con = db.getConn();;
            String updateviewCount = "update image set views = views + 1 where image_id = ?";
            pstmt = con.prepareStatement(updateviewCount);
            pstmt.setInt(1, imageId);
            pstmt.executeUpdate();
        } finally {
            db.dbClose(con, pstmt, null);
        }
    }//updateview
    
    // 카테고리로 이미지 검색
    public List<ImageDTO> selectByCategoryId(int categoryId) throws SQLException, IOException {
        List<ImageDTO> list = new ArrayList<>();
        GetConnection db = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = db.getConn();
            String selectByCategorySql = "select * from image where category_id = ? order by image_id desc";
            
            pstmt = con.prepareStatement(selectByCategorySql);
            pstmt.setInt(1, categoryId);
            rs = pstmt.executeQuery();
            
            while(rs.next()) {
                ImageDTO dto = new ImageDTO();
                dto.setImageId(rs.getInt("image_id"));
                dto.setTitle(rs.getString("title"));
                dto.setThumbnailUrl(rs.getString("thumbnail_url"));
                dto.setPrice(rs.getInt("price"));
                list.add(dto);
            }
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }
    
    // 키워드로 이미지 검색 (코드 2번 기준: Title까지 검색 포함)
    public List<ImageDTO> selectByKeyword(String searchWord) throws SQLException, IOException {
        List<ImageDTO> list = new ArrayList<>();
        GetConnection db = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = db.getConn();
            
            // KEYWORD 테이블과 LEFT JOIN해서 검색 (키워드 또는 제목에 검색어가 포함된 것)
            String selectBySearch = "select distinct i.* "
                    + "from image i "
                    + "left join keyword k on i.image_id = k.image_id "
                    + "where k.keyword like ? or i.title like ? "
                    + "order by i.image_id desc";
            
            pstmt = con.prepareStatement(selectBySearch);
            String likePattern = "%" + searchWord + "%";
            pstmt.setString(1, likePattern); // k.keyword 검색용
            pstmt.setString(2, likePattern); // i.title 검색용
            
            rs = pstmt.executeQuery();
            
            while(rs.next()) {
                ImageDTO dto = new ImageDTO();
                dto.setImageId(rs.getInt("image_id"));
                dto.setTitle(rs.getString("title"));
                dto.setThumbnailUrl(rs.getString("thumbnail_url"));
                dto.setPrice(rs.getInt("price"));
                list.add(dto);
            }
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }//selectByKeyword
    
    // [인기순/트렌드] 조회수가 높은 이미지 목록 가져오기
    public List<ImageDTO> selectBestImages() throws SQLException, IOException {
        List<ImageDTO> list = new ArrayList<>();
        GetConnection db = GetConnection.getInstance();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = db.getConn();
            // 조회수(VIEWS)가 높은 순서대로 30개 가져오기
            String selectBestImages = 
                    "select * from (select * from image order by views desc) where rownum <= 30";
            
            pstmt = conn.prepareStatement(selectBestImages);
            rs = pstmt.executeQuery();
            
            while(rs.next()) {
                ImageDTO dto = new ImageDTO();
                dto.setImageId(rs.getInt("image_id"));
                dto.setTitle(rs.getString("title"));
                dto.setThumbnailUrl(rs.getString("thumbnail_url"));
                dto.setPrice(rs.getInt("price"));
                dto.setViews(rs.getInt("views"));
                list.add(dto);
            }
        } finally {
            db.dbClose(conn, pstmt, rs);
        }
        return list;
    }
    
    /**
     * 문의 작성 페이지 등에서 사용할 상품 요약 정보 조회
     * (썸네일, 제목, 가격만 가볍게 조회)
     */
    public ImageDTO selectImageDetail(int imageId) throws SQLException {
        ImageDTO dto = null;
        GetConnection db = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = db.getConn();
            // 필요한 컬럼만 조회
            String sql = "SELECT image_id, title, price, thumbnail_url FROM IMAGE WHERE image_id = ?";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, imageId);
            
            rs = pstmt.executeQuery();
            
            if(rs.next()) {
                dto = new ImageDTO();
                dto.setImageId(rs.getInt("image_id"));
                dto.setTitle(rs.getString("title"));
                dto.setPrice(rs.getInt("price"));
                dto.setThumbnailUrl(rs.getString("thumbnail_url"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return dto;
    }

    // =========================================================
    // 2. 관리자/등록/수정 관련 메서드 (코드 1에서 가져옴)
    // =========================================================

    public ImageDTO selectOneProductByTitle(String title) throws SQLException {
        ImageDTO iDTO = null;
        GetConnection gc = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = gc.getConn();
            StringBuilder sql = new StringBuilder();
            sql.append(" SELECT i.image_id, i.category_id, i.title, i.summary, i.extension, ");
            sql.append("        i.file_url, i.thumbnail_url, i.file_size, i.price, i.views, i.on_sale, ");
            sql.append("        c.category_name "); 
            sql.append(" FROM image i ");
            sql.append(" LEFT OUTER JOIN category c ON i.category_id = c.category_id "); 
            sql.append(" WHERE i.title = ? "); 
            
            pstmt = con.prepareStatement(sql.toString());
            pstmt.setString(1, title);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                iDTO = new ImageDTO();
                iDTO.setImageId(rs.getInt("IMAGE_ID"));
                iDTO.setCategoryId(rs.getInt("CATEGORY_ID"));
                iDTO.setCategoryName(rs.getString("category_name")); 
                iDTO.setTitle(rs.getString("TITLE"));
                iDTO.setSummary(rs.getString("SUMMARY"));
                iDTO.setExtension(rs.getString("EXTENSION"));
                iDTO.setFileUrl(rs.getString("FILE_URL"));
                iDTO.setThumbnailUrl(rs.getString("THUMBNAIL_URL"));
                iDTO.setFileSize(rs.getInt("FILE_SIZE"));
                iDTO.setPrice(rs.getInt("PRICE"));
                iDTO.setViews(rs.getInt("VIEWS"));
                iDTO.setOnSale(rs.getString("ON_SALE"));
            }
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            gc.dbClose(con, pstmt, rs);
        }
        return iDTO;
    }

    // Map을 이용한 복합 검색 (관리자 페이지용)
    public List<ImageDTO> selectProductsBySearch(Map<String, String> conditions) throws SQLException {
        List<ImageDTO> list = new ArrayList<ImageDTO>();
        GetConnection gc = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        String productName = conditions.get("productName");
        String priceRange = conditions.get("priceRange");
        String extension = conditions.get("extension");
        String displayStatus = conditions.get("displayStatus"); 
        String category = conditions.get("category"); 
        
        try {
            con = gc.getConn();
            StringBuilder selectProduct = new StringBuilder();
            selectProduct.append(" SELECT i.image_id, i.category_id, i.title, i.summary, i.extension, ");
            selectProduct.append("        i.file_url, i.thumbnail_url, i.file_size, i.price, i.views, i.on_sale, ");
            selectProduct.append("        c.category_name "); 
            selectProduct.append(" FROM image i ");
            selectProduct.append(" LEFT OUTER JOIN category c ON i.category_id = c.category_id ");
            selectProduct.append(" WHERE 1=1 "); 
            
            List<Object> parameters = new ArrayList<>();

            if (productName != null && !productName.isEmpty()) {
                selectProduct.append(" AND i.title LIKE ? ");
                parameters.add("%" + productName + "%");
            }
            if (displayStatus != null && !displayStatus.isEmpty()) {
                selectProduct.append(" AND i.on_sale = ? ");
                parameters.add(displayStatus);
            }
            if (category != null && !category.isEmpty()) {
                selectProduct.append(" AND i.category_id = ? ");
                parameters.add(category); 
            }
            if (extension != null && !extension.isEmpty()) {
                selectProduct.append(" AND i.extension = ? ");
                parameters.add(extension);
            }

            if (priceRange != null && !priceRange.isEmpty()) {
                switch (priceRange) {
                    case "3000d": selectProduct.append(" AND i.price < ? "); parameters.add(3000); break;
                    case "5000d": selectProduct.append(" AND i.price >= ? AND i.price < ? "); parameters.add(3000); parameters.add(5000); break;
                    case "10000d": selectProduct.append(" AND i.price >= ? AND i.price < ? "); parameters.add(5000); parameters.add(10000); break;
                    case "10000up": selectProduct.append(" AND i.price >= ? "); parameters.add(10000); break;
                }
            }
            
            pstmt = con.prepareStatement(selectProduct.toString());
            for (int i = 0; i < parameters.size(); i++) {
                pstmt.setObject(i + 1, parameters.get(i));
            }
            
            rs = pstmt.executeQuery();
            while (rs.next()) {
                ImageDTO iDTO = new ImageDTO();
                iDTO.setImageId(rs.getInt("IMAGE_ID"));
                iDTO.setCategoryId(rs.getInt("CATEGORY_ID"));
                iDTO.setCategoryName(rs.getString("category_name")); 
                iDTO.setTitle(rs.getString("TITLE"));
                iDTO.setSummary(rs.getString("SUMMARY"));
                iDTO.setExtension(rs.getString("EXTENSION"));
                iDTO.setFileUrl(rs.getString("FILE_URL"));
                iDTO.setThumbnailUrl(rs.getString("THUMBNAIL_URL"));
                iDTO.setFileSize(rs.getInt("FILE_SIZE"));
                iDTO.setPrice(rs.getInt("PRICE"));
                iDTO.setViews(rs.getInt("VIEWS"));
                iDTO.setOnSale(rs.getString("ON_SALE")); 
                list.add(iDTO);
            }
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            gc.dbClose(con, pstmt, rs); 
        }
        return list;
    }

    // 상품 등록 (키워드 포함)
    public int insertProduct(ImageDTO iDTO) throws SQLException {
        int result = 0;
        GetConnection gc = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = gc.getConn();
            
            // 시퀀스 번호(image_id)를 바로 가져오기 위해 "image_id" 컬럼 지정
            String sql = "INSERT INTO image (image_id, category_id, title, summary, extension, file_url, thumbnail_url, file_size, price, views, on_sale) "
                       + "VALUES (seq_image_id.NEXTVAL, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?)";
            
            String[] keyColumn = {"image_id"}; // 리턴받을 컬럼명
            pstmt = con.prepareStatement(sql, keyColumn);
            
            pstmt.setInt(1, iDTO.getCategoryId());         
            pstmt.setString(2, iDTO.getTitle()); 
            pstmt.setString(3, iDTO.getSummary());
            pstmt.setString(4, iDTO.getExtension());   
            pstmt.setString(5, iDTO.getFileUrl());      
            pstmt.setString(6, iDTO.getThumbnailUrl()); 
            pstmt.setInt(7, iDTO.getFileSize());        
            pstmt.setInt(8, iDTO.getPrice());            
            pstmt.setString(9, iDTO.getOnSale()); 
            
            result = pstmt.executeUpdate();

            // 상품 등록 성공 시 키워드 등록 로직 실행
            if (result > 0) {
                rs = pstmt.getGeneratedKeys(); // 방금 INSERT된 image_id 가져오기
                if (rs.next()) {
                    int newImageId = rs.getInt(1);
                    List<String> keywords = iDTO.getKeywords();
                    
                    if (keywords != null && !keywords.isEmpty()) {
                        String keySql = "INSERT INTO keyword (keyword_id, image_id, keyword) VALUES (seq_keyword_id.NEXTVAL, ?, ?)";
                        try (PreparedStatement kPstmt = con.prepareStatement(keySql)) {
                            for (String word : keywords) {
                                kPstmt.setInt(1, newImageId);
                                kPstmt.setString(2, word.trim());
                                kPstmt.addBatch(); // 성능을 위해 배치 처리
                            }
                            kPstmt.executeBatch();
                        }
                    }
                }
            }
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            gc.dbClose(con, pstmt, rs); 
        }
        return result;
    }

    public int updateProduct(ImageDTO iDTO) throws SQLException {
        if (iDTO.getTitle() == null || iDTO.getTitle().trim().isEmpty()) {
            throw new SQLException("상품명(Title)은 필수 입력 사항입니다.");
        }
        int result = 0;
        GetConnection gc = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;

        StringBuilder sql = new StringBuilder();
        sql.append(" UPDATE image SET category_id = ?, title = ?, summary = ?, extension = ?, ");
        sql.append(" file_size = ?, price = ?, views = ?, on_sale = ? ");
        if (iDTO.getFileUrl() != null) sql.append(", file_url = ? ");
        if (iDTO.getThumbnailUrl() != null) sql.append(", thumbnail_url = ? ");
        sql.append(" WHERE image_id = ? ");

        try {
            con = gc.getConn();
            pstmt = con.prepareStatement(sql.toString());
            int idx = 1;
            pstmt.setInt(idx++, iDTO.getCategoryId());
            pstmt.setString(idx++, iDTO.getTitle());
            pstmt.setString(idx++, iDTO.getSummary());
            pstmt.setString(idx++, iDTO.getExtension());
            pstmt.setInt(idx++, iDTO.getFileSize());
            pstmt.setInt(idx++, iDTO.getPrice());
            pstmt.setInt(idx++, iDTO.getViews());
            pstmt.setString(idx++, iDTO.getOnSale());
            if (iDTO.getFileUrl() != null) pstmt.setString(idx++, iDTO.getFileUrl());
            if (iDTO.getThumbnailUrl() != null) pstmt.setString(idx++, iDTO.getThumbnailUrl());
            pstmt.setInt(idx++, iDTO.getImageId());
            result = pstmt.executeUpdate();
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            gc.dbClose(con, pstmt, null);
        }
        return result;
    }

    public int deleteProduct(int imageId) throws SQLException {
        int result = 0;
        GetConnection gc = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;

        try {
            con = gc.getConn();
            String sql = "DELETE FROM image WHERE image_id = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, imageId); 
            result = pstmt.executeUpdate();
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            gc.dbClose(con, pstmt, null); 
        }
        return result;
    }

    public int deleteMultipleProducts(String[] ids) throws SQLException {
        int result = 0;
        if (ids == null || ids.length == 0) return 0;
        
        GetConnection gc = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;

        try {
            con = gc.getConn();
            con.setAutoCommit(false); // [중요] 트랜잭션 시작

            // 1. 참조하고 있는 키워드들을 먼저 삭제
            StringBuilder sqlKey = new StringBuilder("DELETE FROM keyword WHERE image_id IN (");
            for (int i = 0; i < ids.length; i++) {
                sqlKey.append("?");
                if (i < ids.length - 1) sqlKey.append(",");
            }
            sqlKey.append(")");
            
            pstmt = con.prepareStatement(sqlKey.toString());
            for (int i = 0; i < ids.length; i++) {
                pstmt.setString(i + 1, ids[i]);
            }
            pstmt.executeUpdate(); // 키워드 삭제 실행
            pstmt.close(); // 다음 쿼리를 위해 닫기

            // 2. 실제 상품(image) 삭제
            StringBuilder sqlImg = new StringBuilder("DELETE FROM image WHERE image_id IN (");
            for (int i = 0; i < ids.length; i++) {
                sqlImg.append("?");
                if (i < ids.length - 1) sqlImg.append(",");
            }
            sqlImg.append(")");
            
            pstmt = con.prepareStatement(sqlImg.toString());
            for (int i = 0; i < ids.length; i++) {
                pstmt.setString(i + 1, ids[i]);
            }
            result = pstmt.executeUpdate(); // 상품 삭제 실행

            con.commit(); // [중요] 모두 성공하면 커밋
        } catch (Exception e) {
            if(con != null) con.rollback(); // 오류 발생 시 되돌리기
            e.printStackTrace();
        } finally {
            gc.dbClose(con, pstmt, null);
        }
        return result;
    }

    public boolean checkDuplicateName(String productName) {
        boolean exists = false;
        GetConnection gc = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = gc.getConn(); 
            String sql = "SELECT COUNT(*) FROM image WHERE title = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, productName);
            rs = pstmt.executeQuery();
            if (rs.next() && rs.getInt(1) > 0) {
                exists = true;
            }
        } catch (SQLException | IOException e) {
            e.printStackTrace();
        } finally {
            try { gc.dbClose(con, pstmt, rs); } catch (SQLException e) { e.printStackTrace(); }
        }
        return exists;
    }

    public boolean moveProductsToOtherCategory(int oldId, int newId) {
        boolean flag = false;
        GetConnection gc = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;

        try {
            con = gc.getConn(); 
            String sql = "UPDATE image SET category_id = ? WHERE category_id = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, newId);
            pstmt.setInt(2, oldId);
            pstmt.executeUpdate();
            flag = true;
        } catch (SQLException | IOException e) {
            e.printStackTrace();
        } finally {
            try { gc.dbClose(con, pstmt, null); } catch (SQLException e) { e.printStackTrace(); }
        }
        return flag;
    }

    public ImageDTO selectOneProductById(int imageId) throws SQLException {
        ImageDTO iDTO = null;
        GetConnection gc = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = gc.getConn();
            String sql = "SELECT * FROM image WHERE image_id = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, imageId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                iDTO = new ImageDTO();
                iDTO.setImageId(rs.getInt("IMAGE_ID"));
                iDTO.setCategoryId(rs.getInt("CATEGORY_ID"));
                iDTO.setTitle(rs.getString("TITLE"));
                iDTO.setSummary(rs.getString("SUMMARY"));
                iDTO.setExtension(rs.getString("EXTENSION"));
                iDTO.setFileUrl(rs.getString("FILE_URL"));
                iDTO.setThumbnailUrl(rs.getString("THUMBNAIL_URL"));
                iDTO.setPrice(rs.getInt("PRICE"));
                iDTO.setOnSale(rs.getString("ON_SALE"));
                iDTO.setViews(rs.getInt("VIEWS"));
                iDTO.setFileSize(rs.getInt("FILE_SIZE"));
            }
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            gc.dbClose(con, pstmt, rs);
        }
        return iDTO;
    }
    
    // 별도 키워드 등록 메서드 (필요시 사용)
    public boolean insertKeywords(int imageId, List<String> keywords) {
        boolean flag = false;
        GetConnection gc = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;

        try {
            con = gc.getConn();
            String sql = "INSERT INTO keyword (keyword_id, image_id, keyword) VALUES (seq_keyword_id.NEXTVAL, ?, ?)";
            pstmt = con.prepareStatement(sql);

            for (String word : keywords) {
                pstmt.setInt(1, imageId);
                pstmt.setString(2, word.trim());
                pstmt.executeUpdate();
            }
            
            flag = true;
        } catch (SQLException | IOException e) {
            e.printStackTrace();
        } finally {
            try { 
                gc.dbClose(con, pstmt, null); 
            } catch (SQLException e) { 
            }
        }
        return flag;
    }
    
}