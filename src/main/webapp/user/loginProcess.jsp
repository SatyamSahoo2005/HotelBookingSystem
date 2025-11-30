<%@ page import="java.sql.*" %>
<%@ page import="db.DatabaseConnection" %>
<%@ page import="java.security.MessageDigest" %>
<%@ page import="java.math.BigInteger" %>

<%! 
// SAME HASH FUNCTION AS REGISTER
public String hashPassword(String password) {
    try {
        MessageDigest md = MessageDigest.getInstance("SHA-256");
        byte[] bytes = md.digest(password.getBytes("UTF-8"));

        StringBuilder sb = new StringBuilder();
        for (byte b : bytes) {
            sb.append(String.format("%02x", b));
        }
        return sb.toString();
    } catch (Exception e) {
        e.printStackTrace();
        return null;
    }
}
%>

<%
    request.setCharacterEncoding("UTF-8");

    String email = request.getParameter("email");
    String password = request.getParameter("password");

    if (email == null || password == null) {
%>
        <script>
            alert("Invalid login. Try again.");
            window.location.href = "login.jsp";
        </script>
<%
        return;
    }

    String hashedPassword = hashPassword(password);

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        conn = DatabaseConnection.getConnection();
        if (conn == null) {
%>
            <script>
                alert("Database connection failed.");
                window.location.href = "login.jsp";
            </script>
<%
            return;
        }

        ps = conn.prepareStatement(
            "SELECT * FROM users WHERE email = ? AND password = ?"
        );
        ps.setString(1, email);
        ps.setString(2, hashedPassword);

        rs = ps.executeQuery();

        if (rs.next()) {
            // Login success - create session
            session.setAttribute("user_id", rs.getInt("user_id"));
            session.setAttribute("user_name", rs.getString("name"));
            session.setAttribute("user_email", rs.getString("email"));

%>
            <script>
                alert("Login Successful!");
                window.location.href = "../index.jsp";
            </script>
<%
        } else {
%>
            <script>
                alert("Invalid email or password!");
                window.location.href = "login.jsp";
            </script>
<%
        }

    } catch (Exception e) {
        e.printStackTrace();
%>
        <script>
            alert("Unexpected error. Try again.");
            window.location.href = "login.jsp";
        </script>
<%
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (ps != null) ps.close(); } catch (Exception e) {}
        try { if (conn != null) conn.close(); } catch (Exception e) {}
    }
%>
