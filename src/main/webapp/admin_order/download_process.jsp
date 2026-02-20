<%@page import="service.DownloadService"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.util.List"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
 HashMap<String, Object> input = new HashMap<String, Object>();
 SimpleDateFormat sdf = new SimpleDateFormat("yyyy/MM/dd");
 String key = "user_id";
 String word = request.getParameter("id");
 
 if(key != null){
	 input.put(key, word);
 }

 String startdateStr = request.getParameter("startdate");
 String enddateStr = request.getParameter("enddate");
 
 if(startdateStr != null && enddateStr != null){
	 input.put("startdate", startdateStr);
	 input.put("enddate", enddateStr);
 }
 
 
 DownloadService ds = new DownloadService();
 
 out.print(ds.creditOrderSearched(input));
%>