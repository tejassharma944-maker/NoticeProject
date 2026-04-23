<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%
    // 1. Session check: Kya user login hai?
    boolean isAdmin = (session.getAttribute("isLoggedIn") != null);

    // 2. Login Logic: Agar password submit kiya toh
    String loginPass = request.getParameter("loginPassword");
    if (loginPass != null && loginPass.equals("Root123")) { // Yahan password badal sakte ho
        session.setAttribute("isLoggedIn", "true");
        response.sendRedirect("index.jsp");
        return;
    }

    // 3. Logout Logic
    if (request.getParameter("logout") != null) {
        session.invalidate();
        response.sendRedirect("index.jsp");
        return;
    }

    // 4. Delete Logic: Sirf login ke baad chalega
    String deleteId = request.getParameter("deleteId");
    if (deleteId != null && isAdmin) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/notice_db", "root", "Root");
            PreparedStatement ps = conn.prepareStatement("DELETE FROM notices WHERE id = ?");
            ps.setInt(1, Integer.parseInt(deleteId));
            ps.executeUpdate();
            conn.close();
            response.sendRedirect("index.jsp");
            return;
        } catch (Exception e) { e.printStackTrace(); }
    }
%>
<html>
<head>
    <title>IoT Dept | Smart Notice Board</title>
    <link href="https://fonts.googleapis.com/css2?family=Segoe+UI:wght@400;600&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Segoe UI', sans-serif; background-color: #f4f4f9; margin: 0; padding: 20px; }
        .container { max-width: 700px; margin: auto; }
        .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
        .card { background: white; padding: 25px; border-radius: 12px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); margin-bottom: 20px; }
        input, textarea { width: 100%; padding: 10px; margin: 5px 0; border: 1px solid #ddd; border-radius: 6px; box-sizing: border-box; }
        .btn { padding: 8px 15px; border-radius: 5px; cursor: pointer; border: none; font-weight: bold; text-decoration: none; }
        .btn-green { background: #28a745; color: white; width: 100%; margin-top: 10px; }
        .btn-red { background: #dc3545; color: white; font-size: 11px; }
        .notice-item { background: white; padding: 15px; border-radius: 8px; margin-bottom: 15px; border-left: 5px solid #007bff; display: flex; justify-content: space-between; align-items: center; box-shadow: 0 2px 4px rgba(0,0,0,0.05); }
        .time { font-size: 11px; color: #888; }
    </style>
</head>
<body>

<div class="container">
    <div class="header">
        <h2>📢 IoT Notice Board</h2>
        <% if(!isAdmin) { %>
            <form method="post" style="margin:0; display: flex; gap: 5px;">
                <input type="password" name="loginPassword" placeholder="Admin PIN" style="width: 100px; padding: 5px;">
                <button type="submit" class="btn" style="background:#007bff; color:white;">Go</button>
            </form>
        <% } else { %>
            <div>
                <span style="color:green; font-weight:bold;">Admin On 🔓</span>
                <a href="index.jsp?logout=true" class="btn" style="background:#6c757d; color:white; margin-left:10px;">Logout</a>
            </div>
        <% } %>
    </div>

    <%-- Form: Sirf Admin ko dikhega --%>
    <% if(isAdmin) { %>
    <div class="card">
        <h3>Post New Notice</h3>
        <form action="NoticeServlet" method="post">
            <input type="text" name="title" placeholder="Title" required>
            <textarea name="content" placeholder="Message..." rows="3" required></textarea>
            <button type="submit" class="btn btn-green">Publish</button>
        </form>
    </div>
    <% } %>

    <h3 style="color: #666;">Recent Notices</h3>

    <%
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/notice_db", "root", "Root");
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery("SELECT *, DATE_FORMAT(created_at, '%d %b, %h:%i %p') as t FROM notices ORDER BY id DESC");

            while(rs.next()) {
    %>
    <div class="notice-item">
        <div class="info">
            <h4 style="margin:0; color:#007bff;"><%= rs.getString("title") %></h4>
            <p style="margin:5px 0;"><%= rs.getString("content") %></p>
            <span class="time">🕒 <%= rs.getString("t") %></span>
        </div>
        <% if(isAdmin) { %>
            <a href="index.jsp?deleteId=<%= rs.getInt("id") %>" class="btn btn-red" onclick="return confirm('Sure?')">Del</a>
        <% } %>
    </div>
    <%
            }
            conn.close();
        } catch(Exception e) { out.println("Error: " + e.getMessage()); }
    %>
</div>
</body>
</html>