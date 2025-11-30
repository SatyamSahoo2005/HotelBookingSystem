<%@ page import="java.sql.*" %>
<%@ page import="db.DatabaseConnection" %>
<%@ include file="../includes/header.jsp" %>

<%
    // Admin session check
    if (session.getAttribute("admin_id") == null) {
%>
        <script>
            alert("Admin login required!");
            window.location.href = "adminLogin.jsp";
        </script>
<%
        return;
    }
%>

<div class="container mt-5">
    <h2>Manage Bookings</h2>
    <hr>
	<div class="table-responsive">
    <table class="table table-bordered table-striped">
        <thead class="table-dark">
            <tr>
                <th>ID</th>
                <th>User</th>
                <th>Hotel</th>
                <th>Room</th>
                <th>Check-in</th>
                <th>Check-out</th>
                <th>Price (Rs.)</th>
                <th>Status</th>
                <th>Action</th>
            </tr>
        </thead>
        <tbody>

        <%
            Connection conn = DatabaseConnection.getConnection();

            String sql = 
            "SELECT b.booking_id, b.checkin_date, b.checkout_date, b.price, b.status, " +
            "u.name AS user_name, h.name AS hotel_name, r.room_type " +
            "FROM bookings b " +
            "JOIN users u ON b.user_id = u.user_id " +
            "JOIN hotels h ON b.hotel_id = h.hotel_id " +
            "JOIN rooms r ON b.room_id = r.room_id " +
            "ORDER BY b.booking_id DESC";

            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                String status = rs.getString("status");
        %>

            <tr>
                <td><%= rs.getInt("booking_id") %></td>
                <td><%= rs.getString("user_name") %></td>
                <td><%= rs.getString("hotel_name") %></td>
                <td><%= rs.getString("room_type") %></td>
                <td><%= rs.getString("checkin_date") %></td>
                <td><%= rs.getString("checkout_date") %></td>
                <td>Rs. <%= rs.getInt("price") %></td>

                <td>
                    <% if ("Approved".equals(status)) { %>
                        <span class="badge bg-success">Approved</span>
                    <% } else if ("Rejected".equals(status)) { %>
                        <span class="badge bg-danger">Rejected</span>
                    <% } else { %>
                        <span class="badge bg-warning text-dark">Pending</span>
                    <% } %>
                </td>

                <td>
                    <div class="d-flex gap-2">

                        <a href="updateBookingStatus.jsp?id=<%= rs.getInt("booking_id") %>&status=Approved"
                           class="btn btn-success btn-sm"
                           onclick="return confirm('Approve this booking?');">
                           Approve
                        </a>

                        <a href="updateBookingStatus.jsp?id=<%= rs.getInt("booking_id") %>&status=Rejected"
                           class="btn btn-danger btn-sm"
                           onclick="return confirm('Reject this booking?');">
                           Reject
                        </a>

                    </div>
                </td>
            </tr>

        <% } %>

        </tbody>
    </table>
    </div>

</div>

<%@ include file="../includes/footer.jsp" %>
