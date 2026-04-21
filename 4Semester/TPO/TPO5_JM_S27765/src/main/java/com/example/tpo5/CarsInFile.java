package com.example.tpo5;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

public class CarsInFile {
    private List<Car> cars;

    public CarsInFile() {
        cars = new ArrayList<>();
        loadCars();
    }

    private void loadCars() {
        try (InputStream inputStream = getClass().getClassLoader().getResourceAsStream("Cars.txt");
             BufferedReader br = new BufferedReader(new InputStreamReader(inputStream))) {
            if (inputStream == null) {
                throw new IOException("Resource not found: Cars.txt");
            }
            String line;
            while ((line = br.readLine()) != null) {
                String[] values = line.split(",");
                Car car = new Car();
                car.setType(values[0]);
                car.setBrand(values[1]);
                car.setYear(Integer.parseInt(values[2]));
                car.setFuelConsumption(Double.parseDouble(values[3]));
                cars.add(car);
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    public List<Car> getCarsByType(String type) {
        return cars.stream()
                .filter(car -> car.getType().equalsIgnoreCase(type))
                .collect(Collectors.toList());
    }
}
