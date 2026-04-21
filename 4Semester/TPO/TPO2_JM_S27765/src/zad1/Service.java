/**
 *
 *  @author Jarek Michał S27765
 *
 */

package zad1;


import org.json.JSONArray;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;

public class Service {

    private String countryName;
    private String currencyCode;
    private String countryCode;

    public Service(String countryName) {
        this.countryName = countryName;
        fetchCurrencyAndCountryCode(countryName);
    }

    public Service(String country, String city, String currency) {
        this(country);
        getWeather(city);
    }

    private void fetchCurrencyAndCountryCode(String countryName) {
        HttpURLConnection connection = null;
        try {
            String urlString = "https://restcountries.com/v3.1/name/" + countryName + "?fields=currencies,cca2";
            String newUrlString = urlString.replaceAll(" ", "%20");
            URL url = new URL(newUrlString);
            connection = (HttpURLConnection) url.openConnection();

            BufferedReader reader = new BufferedReader(new InputStreamReader(connection.getInputStream()));
            String line;
            StringBuilder response = new StringBuilder();
            while ((line = reader.readLine()) != null) {
                response.append(line);
            }
            reader.close();

            JSONArray jsonArray = new JSONArray(response.toString());
            JSONObject jsonObject = jsonArray.getJSONObject(0);
            JSONObject currencies = jsonObject.getJSONObject("currencies");

            this.currencyCode = currencies.keys().next();
            this.countryCode = String.valueOf(jsonObject.get("cca2"));

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public String getWeather(String city) {
        HttpURLConnection connection = null;
        String apiKey = "3a8c515b96cfd2b8e7ea626a92913dbb";

        try {
            String urlAddress = "https://api.openweathermap.org/data/2.5/weather?q=" + city + "," + countryCode
                   + "&units=metric" + "&appid=" + apiKey;

            URL url = new URL(urlAddress);
            connection = (HttpURLConnection) url.openConnection();

            BufferedReader reader = new BufferedReader(new InputStreamReader(connection.getInputStream()));
            StringBuilder response = new StringBuilder();
            String line;
            while ((line = reader.readLine()) != null) {
                response.append(line);
            }
            reader.close();

            String responseString = response.toString();
            if (responseString.startsWith("[")) {
                JSONArray jsonArray = new JSONArray(responseString);
                if (jsonArray.length() > 0) {
                    JSONObject weather = jsonArray.getJSONObject(0);
                    return String.valueOf(weather);
                }
            } else {
                JSONObject weather = new JSONObject(responseString);
                return String.valueOf(weather);
            }
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
        return null;
    }

    public String parseWeatherFromString(String weatherString) {
        JSONObject weather = new JSONObject(weatherString);
        JSONObject main = weather.getJSONObject("main");
        String temperature = main.get("temp").toString();
        String feelsLike = main.get("feels_like").toString();
        String humidity = main.get("humidity").toString();
        JSONArray weatherArray = (JSONArray) weather.get("weather");
        Object weatherEntry = weatherArray.get(0);
        String weatherDescription = weatherArray.toString();

        if (weatherEntry instanceof JSONObject) {
            weatherDescription = ((JSONObject) weatherEntry).get("main").toString();
        }

        return "Temperature: " + temperature + " / Description: " + weatherDescription +
                " / Feels like: " + feelsLike + " / Humidity: " + humidity;
    }

    public Double getRateFor(String code) {
        HttpURLConnection connection = null;

        if (code.equals(this.currencyCode)) {
            return 1.0;
        }

        try {
            URL url = new URL("https://v6.exchangerate-api.com/v6/1a31bea74140018df52d00c4/latest/" + code);
            connection = (HttpURLConnection) url.openConnection();

            InputStream is = connection.getInputStream();
            BufferedReader rd = new BufferedReader(new InputStreamReader(is));
            StringBuilder response = new StringBuilder();
            String line;
            while ((line = rd.readLine()) != null) {
                response.append(line);
            }
            rd.close();

            JSONObject jsonObject = new JSONObject(response.toString());
            JSONObject rates = jsonObject.getJSONObject("conversion_rates");
            return rates.getDouble(this.currencyCode);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public Double getNBPRate() {
        String[] tableTypes = {"a", "b", "c"};
        Double rate = null;

        if (this.currencyCode.equalsIgnoreCase("PLN")) {
            return 1.0;
        }

        for (String tableType : tableTypes) {
            HttpURLConnection connection = null;
            try {
                String urlAddress = "http://api.nbp.pl/api/exchangerates/rates/" + tableType + "/" + this.currencyCode + "/?format=json";
                URL url = new URL(urlAddress);
                connection = (HttpURLConnection) url.openConnection();

                int responseCode = connection.getResponseCode();
                if (responseCode == HttpURLConnection.HTTP_OK) {
                    BufferedReader reader = new BufferedReader(new InputStreamReader(connection.getInputStream()));
                    StringBuilder response = new StringBuilder();
                    String line;
                    while ((line = reader.readLine()) != null) {
                        response.append(line);
                    }
                    reader.close();

                    JSONObject jsonObject = new JSONObject(response.toString());
                    rate = jsonObject.getJSONArray("rates").getJSONObject(0).getDouble("mid");
                    break;
                } else if (responseCode == HttpURLConnection.HTTP_NOT_FOUND) {
                    continue;
                } else {
                    throw new IOException("HTTP error code: " + responseCode);
                }
            } catch (IOException e) {
                if (tableType.equals("c")) {
                    e.printStackTrace();
                    rate = null;
                }
            }
        }
        return rate;
    }

    public String getCountryName() {
        return countryName;
    }

    public String getCurrencyCode() {
        return currencyCode;
    }

    public String getCountryCode() {
        return countryCode;
    }

    @Override
    public String toString() {
        return "Service {" +
                " countryName: '" + countryName + '\'' +
                ", countryCode: '" + countryCode + '\'' +
                ", currencyCode: '" + currencyCode + '\'' +
                " }";
    }
}
