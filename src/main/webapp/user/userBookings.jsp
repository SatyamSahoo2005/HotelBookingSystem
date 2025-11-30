<%@ page import="java.sql.*" %>
<%@ page import="db.DatabaseConnection" %>
<%@ include file="../includes/header.jsp" %>

<%
    // Ensure user logged in
    Integer userId = (Integer) session.getAttribute("user_id");

    if (userId == null) {
%>
        <script>
            alert("Please login first.");
            window.location.href = "login.jsp";
        </script>
<%
        return;
    }
%>

<div class="container mt-5">
    <h2>Your Bookings</h2>
    <hr>
	
	<div class="table-responsive">
    <table class="table table-bordered table-striped mt-4">
        <thead class="table-dark">
            <tr>
                <th>Booking ID</th>
                <th>Hotel</th>
                <th>Room</th>
                <th>Checkin</th>
                <th>Checkout</th>
                <th>Price (Rs.)</th>
                <th>Status</th>
            </tr>
        </thead>
        <tbody>

        <%
            Connection conn = DatabaseConnection.getConnection();

            String query = 
            "SELECT b.booking_id, b.checkin_date, b.checkout_date, b.price, b.status, " +
            "r.room_type, h.name AS hotel_name " +
            "FROM bookings b " +
            "JOIN rooms r ON b.room_id = r.room_id " +
            "JOIN hotels h ON b.hotel_id = h.hotel_id " +
            "WHERE b.user_id = ? ORDER BY b.booking_id DESC";

            PreparedStatement ps = conn.prepareStatement(query);
            ps.setInt(1, userId);

            ResultSet rs = ps.executeQuery();

            boolean hasData = false;

            while (rs.next()) {
                hasData = true;
        %>

            <tr>
                <td><%= rs.getInt("booking_id") %></td>
                <td><%= rs.getString("hotel_name") %></td>
                <td><%= rs.getString("room_type") %></td>
                <td><%= rs.getString("checkin_date") %></td>
                <td><%= rs.getString("checkout_date") %></td>
                <td>Rs. <%= rs.getInt("price") %></td>

                <td>
                    <% String status = rs.getString("status"); %>

                    <% if ("Approved".equals(status)) { %>
                        <span class="badge bg-success">Approved</span>
                    <% } else if ("Rejected".equals(status)) { %>
                        <span class="badge bg-danger">Rejected</span>
                    <% } else { %>
                        <span class="badge bg-warning text-dark">Pending</span>
                    <% } %>
                </td>
            </tr>

        <% } %>

        <% if (!hasData) { %>
            <tr>
                <td colspan="7" class="text-center">No bookings yet.</td>
            </tr>
        <% } %>

        </tbody>
    </table>
	</div>
</div>

<%@ include file="../includes/footer.jsp" %>
