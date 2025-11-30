<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hotel Booking</title>

    <!-- Bootstrap CSS -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">

    <!-- Custom CSS (use context path so it works everywhere) -->
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
</head>
<body>
<%
    String loggedUser = (String) session.getAttribute("user_name");
    String ctx = request.getContextPath();
%>

<nav class="navbar navbar-expand-lg navbar-dark bg-dark">
    <div class="container">

        <a class="navbar-brand" href="<%= ctx %>/index.jsp">Hotel Booking</a>

        <!-- Mobile toggle button -->
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNavbar">
            <span class="navbar-toggler-icon"></span>
        </button>

        <!-- Collapsible menu -->
        <div class="collapse navbar-collapse" id="mainNavbar">
            <ul class="navbar-nav ms-auto">

                <% if (loggedUser == null) { %>

                    <li class="nav-item">
                        <a class="nav-link" href="<%= ctx %>/user/login.jsp">Login</a>
                    </li>

                    <li class="nav-item">
                        <a class="nav-link" href="<%= ctx %>/user/register.jsp">Register</a>
                    </li>

                    <li class="nav-item">
                        <a class="nav-link text-warning fw-bold" 
                           href="<%= ctx %>/admin/adminLogin.jsp">
                           Admin Login
                        </a>
                    </li>

                <% } else { %>

                    <li class="nav-item">
                        <a class="nav-link" href="<%= ctx %>/user/userBookings.jsp">My Bookings</a>
                    </li>

                    <li class="nav-item">
                        <span class="nav-link">Hello, <%= loggedUser %></span>
                    </li>

                    <li class="nav-item">
                        <a class="nav-link" href="<%= ctx %>/user/logout.jsp">Logout</a>
                    </li>

                <% } %>

            </ul>
        </div>

    </div>
</nav>
