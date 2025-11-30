<%@ page import="java.sql.*" %>
<%@ page import="db.DatabaseConnection" %>

<%
    request.setCharacterEncoding("UTF-8");

    String username = request.getParameter("username");
    String password = request.getParameter("password");

    // SHA-256 hash function
    String hashedPassword = null;
    try {
        java.security.MessageDigest md = java.security.MessageDigest.getInstance("SHA-256");
        byte[] bytes = md.digest(password.getBytes("UTF-8"));
        StringBuilder sb = new StringBuilder();
        for (byte b : bytes)
            sb.append(String.format("%02x", b));
        hashedPassword = sb.toString();
    } catch (Exception e) { e.printStackTrace(); }

    Connection conn = DatabaseConnection.getConnection();

    PreparedStatement ps = conn.prepareStatement(
        "SELECT admin_id, username FROM admin WHERE username=? AND password=?"
    );

    ps.setString(1, username);
    ps.setString(2, hashedPassword);

    ResultSet rs = ps.executeQuery();

    if (rs.next()) {
        session.setAttribute("admin_id", rs.getInt("admin_id"));
        session.setAttribute("admin_username", rs.getString("username"));
%>
        <script>
            alert("Admin Login Successful!");
            window.location.href = "adminDashboard.jsp";
        </script>
<%
    } else {
%>
        <script>
            alert("Invalid username or password!");
            window.location.href = "adminLogin.jsp";
        </script>
<%
    }
%>
