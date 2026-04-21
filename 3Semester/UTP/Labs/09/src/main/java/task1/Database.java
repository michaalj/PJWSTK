package task1;

import javax.swing.*;
import javax.swing.table.DefaultTableModel;
import java.awt.*;
import java.sql.*;
import java.time.LocalDate;
import java.util.Locale;

public class Database {
    private final String url;
    private final TravelData travelData;

    public Database(String url, TravelData travelData) {
        this.url = url;
        this.travelData = travelData;
    }

    public void create() {
        try (Connection conn = DriverManager.getConnection(url, "sa", "")) {
            conn.createStatement().execute(
                "CREATE TABLE IF NOT EXISTS offers (" +
                "  id INT AUTO_INCREMENT PRIMARY KEY," +
                "  source_locale VARCHAR(10)," +
                "  country VARCHAR(100)," +
                "  departure VARCHAR(10)," +
                "  return_date VARCHAR(10)," +
                "  place_key VARCHAR(50)," +
                "  price DOUBLE," +
                "  currency VARCHAR(10)" +
                ")"
            );
            conn.createStatement().execute("DELETE FROM offers");

            PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO offers (source_locale, country, departure, return_date, place_key, price, currency)" +
                " VALUES (?, ?, ?, ?, ?, ?, ?)"
            );
            for (TravelOffer offer : travelData.getOffers()) {
                ps.setString(1, offer.sourceLocale.toString());
                ps.setString(2, offer.country);
                ps.setString(3, offer.departure.toString());
                ps.setString(4, offer.returnDate.toString());
                ps.setString(5, offer.placeKey);
                ps.setDouble(6, offer.price);
                ps.setString(7, offer.currency);
                ps.executeUpdate();
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    public void showGui() {
        SwingUtilities.invokeLater(() -> {
            JFrame frame = new JFrame("Travel Offers");
            frame.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
            frame.setSize(900, 400);
            frame.setLocationRelativeTo(null);

            String[] columns = {"Country", "Departure", "Return", "Place", "Price", "Currency"};
            DefaultTableModel tableModel = new DefaultTableModel(columns, 0) {
                @Override public boolean isCellEditable(int r, int c) { return false; }
            };
            JTable table = new JTable(tableModel);

            String[] localeOptions = {"pl_PL", "en_GB"};
            JComboBox<String> localeCombo = new JComboBox<>(localeOptions);
            localeCombo.addActionListener(e ->
                refreshTable(tableModel, (String) localeCombo.getSelectedItem()));
            refreshTable(tableModel, "pl_PL");

            JPanel top = new JPanel(new FlowLayout(FlowLayout.LEFT));
            top.add(new JLabel("Display language:"));
            top.add(localeCombo);

            frame.add(top, BorderLayout.NORTH);
            frame.add(new JScrollPane(table), BorderLayout.CENTER);
            frame.setVisible(true);
        });
    }

    private void refreshTable(DefaultTableModel model, String localeTag) {
        model.setRowCount(0);
        try (Connection conn = DriverManager.getConnection(url, "sa", "")) {
            ResultSet rs = conn.createStatement().executeQuery(
                "SELECT source_locale, country, departure, return_date, place_key, price, currency FROM offers"
            );
            Locale targetLocale = parseLocale(localeTag);
            while (rs.next()) {
                Locale srcLocale = parseLocale(rs.getString("source_locale"));
                String country   = TravelData.translateCountry(rs.getString("country"), srcLocale, targetLocale);
                String dep       = rs.getString("departure");
                String ret       = rs.getString("return_date");
                String place     = translatePlace(rs.getString("place_key"), targetLocale);
                double price     = rs.getDouble("price");
                String formattedPrice = formatPrice(price, targetLocale);
                String currency  = rs.getString("currency");
                model.addRow(new Object[]{country, dep, ret, place, formattedPrice, currency});
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    private static Locale parseLocale(String tag) {
        String[] parts = tag.split("[_\\-]");
        if (parts.length >= 2) return new Locale(parts[0], parts[1]);
        return new Locale(parts[0]);
    }

    private static String translatePlace(String placeKey, Locale target) {
        String lang = target.getLanguage();
        return switch (lang) {
            case "pl" -> switch (placeKey) {
                case "sea"       -> "morze";
                case "lake"      -> "jezioro";
                case "mountains" -> "góry";
                default          -> placeKey;
            };
            default -> placeKey;
        };
    }

    private static String formatPrice(double price, Locale locale) {
        java.text.NumberFormat nf = java.text.NumberFormat.getNumberInstance(locale);
        nf.setMinimumFractionDigits(1);
        nf.setMaximumFractionDigits(1);
        return nf.format(price);
    }
}
