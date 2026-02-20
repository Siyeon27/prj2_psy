<%@page import="dto.DownloadDTO"%>
<%@page import="service.MemberService"%>
<%@page import="service.DownloadService"%>
<%@ page contentType="text/plain; charset=UTF-8" %>
<%
String purchase_id = request.getParameter("purchase_id");

DownloadService ds = new DownloadService();
MemberService ms = MemberService.getInstance();

DownloadDTO dDTO = ds.downloadOrderDetail(Integer.parseInt(purchase_id));

boolean r1 = ms.changeCancelDownload(dDTO.getUserId(), dDTO.getPrice());
boolean r2 = ds.creditCancelOrder(dDTO.getDownloadId());

if(r1 && r2){
	out.print("success");
} else {
	out.print("fail");
}
%>
