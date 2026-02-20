package service;

import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;

import org.json.simple.JSONArray;
import org.json.simple.JSONObject;

import dao.DownloadDAO;
import dto.DownloadDTO;

public class DownloadService {
    
    private DownloadDAO downloadDAO;

    public DownloadService() {
        this.downloadDAO = DownloadDAO.getInstance();
    }

    // [1] 사용자용 기능
    public List<DownloadDTO> getDownloadList(String userId, String sort) {
        try {
            return downloadDAO.selectDownloadList(userId, sort);
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }

    public String getFileUrl(String userId, int downloadId) {
        try {
            return downloadDAO.selectFileUrl(userId, downloadId);
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }

    // [2] 관리자/주문 관리 기능
    public String creditOrderSearched(HashMap<String, Object> searchKey) {
        List<DownloadDTO> result = new ArrayList<DownloadDTO>();
        JSONObject jsonObj = new JSONObject();
        StringBuilder query = new StringBuilder();
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy/MM/dd");
        
        JSONArray jsonArr = new JSONArray();
        JSONObject jsonTemp = null;
        
        try {
            query.append(" AND ");
            
            if(searchKey.containsKey("user_id")) {
                query.append("u.user_id LIKE '%").append(searchKey.get("user_id")).append("%' AND ");
            }
            
            if(searchKey.containsKey("startdate")) {
                query.append("d.purchase_date BETWEEN '")
                     .append(searchKey.get("startdate"))
                     .append("' AND '")
                     .append(searchKey.get("enddate"))
                     .append("'");
            }
        
            String queryStr = query.toString().trim();
            if(queryStr.endsWith("AND")) {
                queryStr = queryStr.substring(0, queryStr.length() - 3);
            }
            
            result = downloadDAO.selectSearchOrder(queryStr);
            
            for(DownloadDTO dDTO : result) {
                jsonTemp = new JSONObject();
                Date purchase = dDTO.getPurchaseDate();
                
                jsonTemp.put("thumbnail_url", dDTO.getThumbnailUrl());
                jsonTemp.put("purchase_date", purchase != null ? sdf.format(purchase) : "");
                jsonTemp.put("purchase_id", dDTO.getDownloadId());
                jsonTemp.put("title", dDTO.getTitle());
                jsonTemp.put("name", dDTO.getUserName());
                jsonTemp.put("user_id", dDTO.getUserId());
                jsonTemp.put("price", dDTO.getPrice());
                
                jsonArr.add(jsonTemp);
            }
            jsonObj.put("pdList", jsonArr);
            
        } catch (SQLException e) {
            e.printStackTrace();
            jsonObj.put("pdList", new JSONArray());
        }
        
        return jsonObj.toJSONString();
    }
    
    public List<DownloadDTO> downloadOrder() {
        try {
            return downloadDAO.selectAllOrder();
        } catch (SQLException e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }
    
    public DownloadDTO downloadOrderDetail(int purchaseId) {
        try {
            return downloadDAO.selectOrder(purchaseId);
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }
    
    public boolean creditCancelOrder(int purchaseId) {
        boolean result = false;
        try {
            result = downloadDAO.updateCancel(purchaseId) == 1;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }
    
    public int getDownloadCount(int imageId) {
        int count = 0;
        try {
            // 이미 만들어둔 DAO 메서드 호출
            count = downloadDAO.selectDownloadCount(imageId);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return count;
    }
    
}