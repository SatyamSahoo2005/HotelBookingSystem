<%@ page import="java.sql.*" %>
<%@ page import="db.DatabaseConnection" %>
<%@ include file="includes/header.jsp" %>

<%
    int cityId = Integer.parseInt(request.getParameter("city_id"));
%>

<div class="container mt-4">
    <h3 class="mb-4">Hotels in 
        <%
            PreparedStatement cityPS = DatabaseConnection.getConnection()
                .prepareStatement("SELECT city_name FROM cities WHERE city_id=?");
            cityPS.setInt(1, cityId);
            ResultSet cityRS = cityPS.executeQuery();
            if (cityRS.next()) out.print(cityRS.getString(1));
        %>
    </h3>

    <div class="row">

        <%
            Connection conn2 = DatabaseConnection.getConnection();
            PreparedStatement psHotels = conn2.prepareStatement(
                "SELECT * FROM hotels WHERE city_id=?"
            );
            psHotels.setInt(1, cityId);
            ResultSet rsHotels = psHotels.executeQuery();

            while (rsHotels.next()) {
                int hotelId = rsHotels.getInt("hotel_id");
                String hotelName = rsHotels.getString("name");
                String img = rsHotels.getString("image");
                String address = rsHotels.getString("address");
        %>

        <div class="col-md-4 mb-4">
            <div class="card shadow">
                <img src="<%= request.getContextPath() %>/assets/images/<%= img %>" class="card-img-top" height="210" style="object-fit: cover;">
                <div class="card-body">
                    <h5><%= hotelName %></h5>
                    <p><i class="bi bi-geo-alt-fill"></i> <%= address %></p>

                    <a href="roomList.jsp?hotel_id=<%= hotelId %>" class="btn btn-primary w-100">
                        View Rooms
                    </a>
                </div>
            </div>
        </div>

        <% } %>

    </div>
</div>

<%@ include file="includes/footer.jsp" %>
