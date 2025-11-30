<%@ page import="java.sql.*" %>
<%@ page import="db.DatabaseConnection" %>

<%
    if (session.getAttribute("admin_id") == null) {
%>
        <script>
            alert("Admin login required!");
            window.location.href = "adminLogin.jsp";
        </script>
<%
        return;
    }

    int bookingId = Integer.parseInt(request.getParameter("id"));
    String status = request.getParameter("status");

    Connection conn = DatabaseConnection.getConnection();

    // 1. Update booking status
    PreparedStatement ps1 = conn.prepareStatement(
        "UPDATE bookings SET status=? WHERE booking_id=?"
    );
    ps1.setString(1, status);
    ps1.setInt(2, bookingId);
    ps1.executeUpdate();

    // 2. Fetch room_id for this booking
    PreparedStatement ps2 = conn.prepareStatement(
        "SELECT room_id FROM bookings WHERE booking_id=?"
    );
    ps2.setInt(1, bookingId);
    ResultSet rs = ps2.executeQuery();
    rs.next();
    int roomId = rs.getInt("room_id");

    // 3. Update room availability if approved
    if ("Approved".equals(status)) {
        PreparedStatement ps3 = conn.prepareStatement(
            "UPDATE rooms SET availability='Booked' WHERE room_id=?"
        );
        ps3.setInt(1, roomId);
        ps3.executeUpdate();
    }
%>

<script>
    alert("Booking status updated!");
    window.location.href = "manageBookings.jsp";
</script>
