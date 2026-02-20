package util;

import java.util.List;
import java.util.ArrayList;

public class Pagination<T> {
    private int currentPage;   // 현재 페이지
    private int pageSize;      // 한 페이지당 보여줄 데이터 개수
    private int totalCount;    // 전체 데이터 수
    private int totalPages;    // 전체 페이지 수
    private List<T> list;      // 현재 페이지 데이터 리스트

    // 페이징 블록 처리를 위한 변수 추가
    private int startPage;     // 화면에 보여질 시작 페이지 번호
    private int endPage;       // 화면에 보여질 마지막 페이지 번호
    private boolean prev;      // [이전] 버튼 활성화 여부
    private boolean next;      // [다음] 버튼 활성화 여부
    private int pageBlock = 5; // 한 번에 보여줄 페이지 번호 개수 (예: 1~5, 6~10)

    public Pagination(List<T> allList, String pageParam, int pageSize) {
        this.pageSize = pageSize;
        this.totalCount = allList.size();
        
        // 1. 전체 페이지 수 계산
        this.totalPages = (int) Math.ceil((double) totalCount / pageSize);
        if(this.totalPages == 0) this.totalPages = 1;

        // 2. 현재 페이지 설정
        try {
            this.currentPage = (pageParam != null) ? Integer.parseInt(pageParam) : 1;
        } catch (NumberFormatException e) {
            this.currentPage = 1;
        }
        
        if (this.currentPage < 1) this.currentPage = 1;
        if (this.currentPage > totalPages) this.currentPage = totalPages;

        // 3. 현재 페이지에 해당하는 데이터 슬라이싱 (subList)
        int startIdx = (currentPage - 1) * pageSize;
        int endIdx = Math.min(startIdx + pageSize, totalCount);

        if (startIdx < totalCount) {
            this.list = allList.subList(startIdx, endIdx);
        } else {
            this.list = new ArrayList<>();
        }

        // 4. 페이징 블록(네비게이션) 계산 로직 추가
        // 시작 페이지 = ((현재페이지-1) / 블록단위) * 블록단위 + 1
        this.startPage = ((currentPage - 1) / pageBlock) * pageBlock + 1;
        
        // 끝 페이지 = 시작페이지 + 블록단위 - 1
        this.endPage = startPage + pageBlock - 1;
        if (endPage > totalPages) endPage = totalPages; // 전체 페이지수를 넘지 않도록

        // 이전/다음 버튼 활성화 여부
        this.prev = startPage > 1;
        this.next = endPage < totalPages;
    }

    public int getCurrentPage() { return currentPage; }
    public int getTotalPages() { return totalPages; }
    public List<T> getList() { return list; }
    public int getTotalCount() { return totalCount; }
    
    public int getStartPage() { return startPage; }
    public int getEndPage() { return endPage; }
    
    public boolean isPrev() { return prev; }
    public boolean getPrev() { return prev; }
    
    public boolean isNext() { return next; }
    public boolean getNext() { return next; }
}