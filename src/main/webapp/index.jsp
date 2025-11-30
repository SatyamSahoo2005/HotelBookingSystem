<%@ page import="java.sql.*" %>
<%@ page import="db.DatabaseConnection" %>
<%@ include file="includes/header.jsp" %>

<div class="container mt-5">

    <h2 class="text-center mb-4">Select a City</h2>

    <div class="row">

        <%
            Connection conn = DatabaseConnection.getConnection();
            PreparedStatement ps = conn.prepareStatement("SELECT * FROM cities ORDER BY city_id");
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                int cityId = rs.getInt("city_id");
                String cityName = rs.getString("city_name");

                // Fixed city images = city_1.jpg, city_2.jpg, city_3.jpg
                String imgFile = "city_" + cityId + ".jpg";
        %>

        <div class="col-md-4 mb-4">
            <div class="card shadow">
                <img src="<%= request.getContextPath() %>/assets/images/<%= imgFile %>" 
                     class="card-img-top" height="200" style="object-fit: cover;">

                <div class="card-body text-center">
                    <h4><%= cityName %></h4>
                    <a href="<%= request.getContextPath() %>/hotelList.jsp?city_id=<%= cityId %>" 
                       class="btn btn-primary mt-2">
                        View Hotels
                    </a>
                </div>
            </div>
        </div>

        <% } %>

    </div>
</div>

<%@ include file="includes/footer.jsp" %>
