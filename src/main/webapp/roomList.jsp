<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="db.DatabaseConnection" %>
<%@ include file="includes/header.jsp" %>

<%
    // Auto reset old bookings (rooms whose checkout date has passed)
    try (Connection c2 = DatabaseConnection.getConnection()) {
        PreparedStatement psAuto = c2.prepareStatement(
            "UPDATE rooms r " +
            "JOIN bookings b ON r.room_id = b.room_id " +
            "SET r.availability = 'Available' " +
            "WHERE b.checkout_date < CURDATE() AND b.status='Approved'"
        );
        psAuto.executeUpdate();
    } catch (Exception e) { e.printStackTrace(); }
%>


<%
    request.setCharacterEncoding("UTF-8");

    // Get hotel ID
    String hotelIdStr = request.getParameter("hotel_id");
    if (hotelIdStr == null) {
%>
    <script>
        alert("No hotel selected.");
        window.location.href = "<%= request.getContextPath() %>/index.jsp";
    </script>
<%
        return;
    }

    int hotelId = Integer.parseInt(hotelIdStr);

    // Filters
    String minPriceStr = request.getParameter("min");
    String maxPriceStr = request.getParameter("max");
    String filterType = request.getParameter("room_type");
    String sort = request.getParameter("sort");

    // Features array
    String[] selFeatures = request.getParameterValues("feature");
    int selectedFeatureCount = (selFeatures == null ? 0 : selFeatures.length);

    // Collect params
    List<Object> params = new ArrayList<>();

    // Build main SQL
    StringBuilder sql = new StringBuilder();
    sql.append("SELECT r.* FROM rooms r ");

    // Join if using features
    if (selectedFeatureCount > 0) {
        sql.append("JOIN room_features rf ON r.room_id = rf.room_id ");
        sql.append("JOIN features f ON rf.feature_id = f.feature_id ");
    }

    sql.append("WHERE r.hotel_id = ? ");
    params.add(hotelId);

    // Price filters
    if (minPriceStr != null && !minPriceStr.trim().isEmpty()) {
        sql.append("AND r.price >= ? ");
        params.add(Integer.parseInt(minPriceStr.trim()));
    }
    if (maxPriceStr != null && !maxPriceStr.trim().isEmpty()) {
        sql.append("AND r.price <= ? ");
        params.add(Integer.parseInt(maxPriceStr.trim()));
    }

    // Room type
    if (filterType != null && !filterType.trim().isEmpty()) {
        sql.append("AND r.room_type = ? ");
        params.add(filterType.trim());
    }

    // Features
    if (selectedFeatureCount > 0) {
        sql.append("AND f.feature_name IN (");
        for (int i = 0; i < selectedFeatureCount; i++) {
            if (i > 0) sql.append(",");
            sql.append("?");
        }
        sql.append(") ");
        sql.append("GROUP BY r.room_id HAVING COUNT(DISTINCT f.feature_id) = " + selectedFeatureCount + " ");
    }

    // Sorting
    if ("low".equals(sort)) {
        sql.append("ORDER BY r.price ASC ");
    } else if ("high".equals(sort)) {
        sql.append("ORDER BY r.price DESC ");
    } else {
        sql.append("ORDER BY r.room_id ASC ");
    }

    String finalSql = sql.toString();
%>

<div class="container mt-4">
    <%-- Hotel name --%>
    <%
        try (Connection c = DatabaseConnection.getConnection();
             PreparedStatement ps = c.prepareStatement("SELECT name FROM hotels WHERE hotel_id=?")) {
            ps.setInt(1, hotelId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
    %>
                <h3 class="mb-4">Rooms in <%= rs.getString("name") %></h3>
    <%
            }
        }
    %>

    <div class="row">
        <!-- FILTERS LEFT -->
        <div class="col-md-3">
            <form method="get" action="roomList.jsp">
                <input type="hidden" name="hotel_id" value="<%= hotelId %>">

                <div class="card shadow-sm mb-3">
                    <div class="card-header bg-primary text-white">
                        Filters
                    </div>

                    <div class="card-body">

                        <h6>Price Range</h6>
                        <input type="number" name="min" class="form-control mb-2"
                               value="<%= minPriceStr == null ? "" : minPriceStr %>"
                               placeholder="Min Price">

                        <input type="number" name="max" class="form-control mb-3"
                               value="<%= maxPriceStr == null ? "" : maxPriceStr %>"
                               placeholder="Max Price">

                        <hr>

                        <h6>Room Type</h6>
                        <select name="room_type" class="form-control mb-3">
                            <option value="">Any</option>
                            <option <%= "Standard AC".equals(filterType) ? "selected" : "" %>>Standard AC</option>
                            <option <%= "Standard Non-AC".equals(filterType) ? "selected" : "" %>>Standard Non-AC</option>
                            <option <%= "Deluxe AC".equals(filterType) ? "selected" : "" %>>Deluxe AC</option>
                            <option <%= "Super Deluxe".equals(filterType) ? "selected" : "" %>>Super Deluxe</option>
                            <option <%= "Suite".equals(filterType) ? "selected" : "" %>>Suite</option>
                        </select>

                        <h6>Features</h6>
                        <div class="mb-3" style="max-height:200px; overflow:auto;">
                            <%
                                List<String> chosen = (selFeatures == null) ? new ArrayList<String>() : Arrays.asList(selFeatures);

                                try (Connection fconn = DatabaseConnection.getConnection();
                                     PreparedStatement fps = fconn.prepareStatement("SELECT feature_name FROM features ORDER BY feature_name");
                                     ResultSet frs = fps.executeQuery()) {

                                    while (frs.next()) {
                                        String fname = frs.getString("feature_name");
                            %>
                                <div>
                                    <input type="checkbox" name="feature" value="<%= fname %>"
                                        <%= chosen.contains(fname) ? "checked" : "" %> >
                                    <label><%= fname %></label>
                                </div>
                            <%
                                    }
                                }
                            %>
                        </div>

                        <h6>Sort By</h6>
                        <select name="sort" class="form-control mb-3">
                            <option value="">Default</option>
                            <option value="low" <%= "low".equals(sort) ? "selected" : "" %>>Price: Low -> High</option>
                            <option value="high" <%= "high".equals(sort) ? "selected" : "" %>>Price: High -> Low</option>
                        </select>

                        <button class="btn btn-primary w-100 mb-2">Apply Filters</button>
                        <a href="roomList.jsp?hotel_id=<%= hotelId %>" class="btn btn-secondary w-100">Reset</a>

                    </div>
                </div>

            </form>
        </div>

        <!-- ROOMS RIGHT -->
        <div class="col-md-9">
            <div class="row">

                <%
                    try (Connection conn = DatabaseConnection.getConnection()) {
                        PreparedStatement psRooms = conn.prepareStatement(finalSql);

                        int idx = 1;

                        // parameters before feature names
                        for (Object p : params) {
                            if (p instanceof Integer)
                                psRooms.setInt(idx++, (Integer)p);
                            else
                                psRooms.setString(idx++, p.toString());
                        }
                        // add feature names
                        if (selectedFeatureCount > 0)
                            for (String fname : selFeatures)
                                psRooms.setString(idx++, fname);

                        ResultSet rsRooms = psRooms.executeQuery();

                        boolean found = false;

                        while (rsRooms.next()) {
                            found = true;

                            int roomId = rsRooms.getInt("room_id");
                            String roomType = rsRooms.getString("room_type");
                            int price = rsRooms.getInt("price");
                            int cap = rsRooms.getInt("capacity");
                            String img = rsRooms.getString("image");
                %>

                <div class="col-md-6 mb-4">
                    <div class="card shadow">
                        <img src="<%= request.getContextPath() %>/assets/images/<%= img %>"
                             class="card-img-top" height="200" style="object-fit: cover;">

                        <div class="card-body">
                            <h5><%= roomType %></h5>
                            <p><b>Rs. <%= price %></b> per night</p>
                            <p><i class="bi bi-people"></i> Capacity: <%= cap %></p>

                            <div class="mb-2">
                                <%
                                    try (PreparedStatement pf = conn.prepareStatement(
                                             "SELECT f.feature_name FROM room_features rf JOIN features f ON rf.feature_id=f.feature_id WHERE rf.room_id=?")) {
                                        pf.setInt(1, roomId);
                                        try (ResultSet rfs = pf.executeQuery()) {
                                            while (rfs.next()) {
                                                String fn = rfs.getString("feature_name");
                                %>
                                    <span class="badge bg-light text-dark me-1">
                                        <i class="bi bi-check-circle"></i> <%= fn %>
                                    </span>
                                <%
                                            }
                                        }
                                    }
                                %>
                            </div>

                            <%
    							String availability = rsRooms.getString("availability");
							%>

							<% if ("Available".equalsIgnoreCase(availability)) { %>
							
							    <span class="badge bg-success mb-2">Available</span>
							    <a href="bookRoom.jsp?room_id=<%= roomId %>" class="btn btn-success w-100">Book Now</a>
							
							<% } else { %>
							
							    <span class="badge bg-danger mb-2">Booked</span>
							    <button class="btn btn-secondary w-100" disabled>Not Available</button>
							
							<% } %>

                        </div>
                    </div>
                </div>

                <% } // end while %>

                <% if (!found) { %>
                    <div class="col-12 text-center mt-5">
                        <h4>No rooms match your filters.</h4>
                    </div>
                <% } %>

                <% } catch (Exception e) { e.printStackTrace(); } %>

            </div>
        </div>

    </div>
</div>

<%@ include file="includes/footer.jsp" %>
