<%
    session.invalidate();
%>
<script>
    alert("You have been logged out.");
    window.location.href = "../index.jsp";
</script>
