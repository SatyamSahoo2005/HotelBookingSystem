<%@ page import="java.sql.*" %>
<%@ page import="db.DatabaseConnection" %>

<%
Connection conn = DatabaseConnection.getConnection();
out.println("<h2>Connected Successfully</h2>");

Statement st = conn.createStatement();
ResultSet rs = st.executeQuery("SELECT DATABASE()");
rs.next();

out.println("<h3>Current Database: " + rs.getString(1) + "</h3>");
%>
