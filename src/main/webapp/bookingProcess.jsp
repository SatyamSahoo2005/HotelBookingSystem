<%@ page import="java.sql.*" %>
<%@ page import="db.DatabaseConnection" %>

<%
    // Must be logged in
    if (session.getAttribute("user_id") == null) {
%>
        <script>
            alert("Please login first.");
            window.location.href = "<%= request.getContextPath() %>/user/login.jsp";
        </script>
<%
        return;
    }

    int userId = (int) session.getAttribute("user_id");
    int roomId = Integer.parseInt(request.getParameter("room_id"));
    String checkin = request.getParameter("checkin");
    String checkout = request.getParameter("checkout");

    // Convert input dates to LocalDate for validation
    java.time.LocalDate today = java.time.LocalDate.now();
    java.time.LocalDate checkinDate = java.time.LocalDate.parse(checkin);
    java.time.LocalDate checkoutDate = java.time.LocalDate.parse(checkout);

    // Validate: Check-in cannot be in the past
    if (checkinDate.isBefore(today)) {
%>
        <script>
            alert("Check-in date cannot be in the past.");
            history.back();
        </script>
<%
        return;
    }

    // Validate: Checkout must be after check-in
    if (!checkoutDate.isAfter(checkinDate)) {
%>
        <script>
            alert("Checkout date must be after check-in date.");
            history.back();
        </script>
<%
        return;
    }

    Connection conn = DatabaseConnection.getConnection();

    // Fetch hotel_id and price
    PreparedStatement ps1 = conn.prepareStatement(
        "SELECT hotel_id, price FROM rooms WHERE room_id=?"
    );
    ps1.setInt(1, roomId);
    ResultSet rs = ps1.executeQuery();
    rs.next();

    int hotelId = rs.getInt("hotel_id");
    int price = rs.getInt("price");

    // Insert booking (status defaults to 'Pending')
    PreparedStatement ps2 = conn.prepareStatement(
        "INSERT INTO bookings (user_id, room_id, hotel_id, checkin_date, checkout_date, price) " +
        "VALUES (?, ?, ?, ?, ?, ?)"
    );

    ps2.setInt(1, userId);
    ps2.setInt(2, roomId);
    ps2.setInt(3, hotelId);
    ps2.setString(4, checkin);
    ps2.setString(5, checkout);
    ps2.setInt(6, price);

    ps2.executeUpdate();
%>

<script>
    alert("Booking request submitted! Waiting for admin approval.");
    window.location.href = "<%= request.getContextPath() %>/user/userBookings.jsp";
</script>
