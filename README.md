# Hotel Booking System

**Tech stack:** HTML, CSS, Bootstrap, JavaScript, JSP, JDBC, MySQL, Apache Tomcat

## Features
- User registration, login, logout
- Browse cities → hotels → rooms
- Filter by price, room type, features
- Booking request (admin approves/rejects)
- Admin dashboard for managing bookings
- Auto-release room after checkout, server-side date validation

## How to run locally
1. Import project into Eclipse (File → Import → Existing Projects into Workspace).
2. Ensure Tomcat 9 is configured in Eclipse (Server runtime).
3. Configure `db/DatabaseConnection` with your MySQL credentials and DB name.
4. Start MySQL and Tomcat.
5. Run the project on server and open http://localhost:8081/HotelBookingProject/

## DB
Run the SQL in `/db/schema.sql` to create tables and sample data (if included).

## Notes
- Do NOT commit sensitive credentials.
- Use `admin/admin123` for admin login (if created).
