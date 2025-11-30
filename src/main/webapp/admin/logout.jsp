<%
    session.invalidate();
%>
<script>
    alert("Logged out successfully.");
    window.location.href = "adminLogin.jsp";
</script>
