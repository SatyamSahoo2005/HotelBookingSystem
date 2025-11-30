<%@ include file="../includes/header.jsp" %>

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
%>

<div class="container mt-5">

    <h2>Welcome, Admin</h2>
    <hr>

    <div class="list-group">

        <a href="manageBookings.jsp" class="list-group-item list-group-item-action">
            <i class="bi bi-list-check"></i> Manage Bookings
        </a>

        <a href="logout.jsp" class="list-group-item list-group-item-action text-danger">
            <i class="bi bi-box-arrow-right"></i> Logout
        </a>

    </div>

</div>

<%@ include file="../includes/footer.jsp" %>
