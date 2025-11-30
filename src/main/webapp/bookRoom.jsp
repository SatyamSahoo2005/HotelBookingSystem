<%@ page import="java.sql.*" %>
<%@ page import="db.DatabaseConnection" %>
<%@ include file="includes/header.jsp" %>

<%
    // Block if user is not logged in
    if (session.getAttribute("user_id") == null) {
%>
        <script>
            alert("Please login to continue booking.");
            window.location.href = "<%= request.getContextPath() %>/user/login.jsp";
        </script>
<%
        return;
    }

    int roomId = Integer.parseInt(request.getParameter("room_id"));

    // Fetch room details
    Connection conn = DatabaseConnection.getConnection();
    PreparedStatement ps = conn.prepareStatement("SELECT * FROM rooms WHERE room_id=?");
    ps.setInt(1, roomId);
    ResultSet rs = ps.executeQuery();
    rs.next();

    // Today's date for preventing past dates
    java.time.LocalDate today = java.time.LocalDate.now();
%>

<div class="container mt-5">
    <h3>Book Room</h3>
    <hr>

    <h4><%= rs.getString("room_type") %></h4>
    <p><b>Price:</b> Rs.<%= rs.getInt("price") %></p>

    <form action="<%= request.getContextPath() %>/bookingProcess.jsp" method="post" class="mt-4">

        <input type="hidden" name="room_id" value="<%= roomId %>">

        <div class="mb-3">
            <label class="form-label">Check-in Date</label>
            <input type="date" name="checkin" class="form-control"
                   required min="<%= today.toString() %>">
        </div>

        <div class="mb-3">
            <label class="form-label">Check-out Date</label>
            <input type="date" name="checkout" class="form-control"
                   required min="<%= today.toString() %>">
        </div>

        <button type="submit" class="btn btn-primary">Confirm Booking</button>
    </form>

</div>

<%@ include file="includes/footer.jsp" %>
