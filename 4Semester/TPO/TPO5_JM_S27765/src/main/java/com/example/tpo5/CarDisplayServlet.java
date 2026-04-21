package com.example.tpo5;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

public class CarDisplayServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        List<Car> cars = (List<Car>) request.getAttribute("cars");

        response.setContentType("text/html");
        response.getWriter().println("<html><body>");
        response.getWriter().println("<h2>Car List</h2>");
        response.getWriter().println("<table border='1'><tr><th>Type</th><th>Brand</th><th>Year</th><th>Fuel Consumption</th></tr>");

        for (Car car : cars) {
            response.getWriter().println("<tr><td>" + car.getType() + "</td><td>" + car.getBrand() + "</td><td>" + car.getYear() + "</td><td>" + car.getFuelConsumption() + "</td></tr>");
        }

        response.getWriter().println("</table>");
        response.getWriter().println("</body></html>");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doGet(request, response);
    }
}
