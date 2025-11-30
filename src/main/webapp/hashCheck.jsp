<%@ page import="java.security.MessageDigest" %>

<%
String pwd = "admin123";

MessageDigest md = MessageDigest.getInstance("SHA-256");
byte[] bytes = md.digest(pwd.getBytes("UTF-8"));
StringBuilder sb = new StringBuilder();
for (byte b : bytes) {
    sb.append(String.format("%02x", b));
}

out.println("<h3>SHA-256 for 'admin123':</h3>");
out.println(sb.toString());
%>
