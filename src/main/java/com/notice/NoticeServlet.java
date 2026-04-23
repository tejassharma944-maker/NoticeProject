package com.notice;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

@WebServlet("/com.notice.NoticeServlet")
public class NoticeServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String title = request.getParameter("title");
        String content = request.getParameter("content");

        try (Connection conn = DBConnection.getConnection()) {
            String sql = "INSERT INTO notices (title, content) VALUES (?, ?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, title);
            ps.setString(2, content);
            ps.executeUpdate();
            System.out.println("✅ Notice Saved Successfully!");
        } catch (Exception e) {
            e.printStackTrace();
        }

        // Save karne ke baad wapas home page pe bhej do
        response.sendRedirect("index.jsp");
    }
}
