package com.example.tpo5;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

public class CarSearchServlet extends HttpServlet {
    private CarsInFile carsInFile;
    @Override
    public void init() throws ServletException {
        super.init();
        carsInFile = new CarsInFile();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String type = (String) request.getAttribute("type");
        List<Car> cars = carsInFile.getCarsByType(type);
        request.setAttribute("cars", cars);
        request.getRequestDispatcher("/carDisplay").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doGet(request, response);
    }
}
