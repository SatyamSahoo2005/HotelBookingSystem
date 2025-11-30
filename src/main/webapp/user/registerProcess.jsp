<%@ page import="java.sql.*" %>
<%@ page import="db.DatabaseConnection" %>
<%@ page import="java.security.MessageDigest" %>
<%@ page import="java.math.BigInteger" %>

<%! 
public String hashPassword(String password) {
    try {
        MessageDigest md = MessageDigest.getInstance("SHA-256");
        byte[] bytes = md.digest(password.getBytes("UTF-8"));

        StringBuilder sb = new StringBuilder();
        for (byte b : bytes) {
            sb.append(String.format("%02x", b));   // Always produces 2 hex digits
        }

        return sb.toString();  // Exactly 64 chars
    } catch (Exception e) {
        e.printStackTrace();
        return null;
    }
}
%>


<%
    request.setCharacterEncoding("UTF-8");
    String name = request.getParameter("name");
    String email = request.getParameter("email");
    String phone = request.getParameter("phone");
    String password = request.getParameter("password");

    if (name == null || email == null || password == null) {
%>
        <script>
            alert("Invalid form submission. Please try again.");
            window.location.href = "register.jsp";
        </script>
<%
        return;
    }

    String hashedPassword = hashPassword(password);
    if (hashedPassword == null) {
%>
        <script>
            alert("Server error while hashing password. Try again later.");
            window.location.href = "register.jsp";
        </script>
<%
        return;
    }

    Connection conn = null;
    PreparedStatement psCheck = null;
    PreparedStatement psInsert = null;
    ResultSet rs = null;

    try {
        conn = DatabaseConnection.getConnection();
        if (conn == null) {
%>
            <script>
                alert("Database connection failed. Check server.");
                window.location.href = "register.jsp";
            </script>
<%
            return;
        }

        // Check if email already exists
        psCheck = conn.prepareStatement("SELECT user_id FROM users WHERE email = ?");
        psCheck.setString(1, email);
        rs = psCheck.executeQuery();

        if (rs.next()) {
%>
            <script>
                alert("Email already registered! Try logging in.");
                window.location.href = "register.jsp";
            </script>
<%
        } else {
            // Insert new user
            psInsert = conn.prepareStatement(
                "INSERT INTO users (name, email, phone, password) VALUES (?, ?, ?, ?)"
            );
            psInsert.setString(1, name);
            psInsert.setString(2, email);
            psInsert.setString(3, phone);
            psInsert.setString(4, hashedPassword);

            int result = psInsert.executeUpdate();

            if (result > 0) {
%>
                <script>
                    alert("Registration Successful! Please log in.");
                    window.location.href = "login.jsp";
                </script>
<%
            } else {
%>
                <script>
                    alert("Registration Failed! Try again.");
                    window.location.href = "register.jsp";
                </script>
<%
            }
        }
    } catch (SQLException sqle) {
        sqle.printStackTrace();
%>
        <script>
            alert("Database error. See server console.");
            window.location.href = "register.jsp";
        </script>
<%
    } catch (Exception e) {
        e.printStackTrace();
%>
        <script>
            alert("Unexpected error. See server console.");
            window.location.href = "register.jsp";
        </script>
<%
    } finally {
        // Close resources in reverse order
        try { if (rs != null) rs.close(); } catch (Exception e) { /*ignore*/ }
        try { if (psCheck != null) psCheck.close(); } catch (Exception e) { /*ignore*/ }
        try { if (psInsert != null) psInsert.close(); } catch (Exception e) { /*ignore*/ }
        try { if (conn != null) conn.close(); } catch (Exception e) { /*ignore*/ }
    }
%>
