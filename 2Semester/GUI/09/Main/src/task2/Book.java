package task2;

import javax.swing.*;
import java.awt.*;

public class Book {
    private String author;
    private String title;
    private double price;
    private ImageIcon cover;

    public Book(String line, int rowHeight) {
        String[] tmp = line.split(";");
        this.author = tmp[0];
        this.title = tmp[1];
        this.price = Double.parseDouble(tmp[2]);
        
        ImageIcon originalIcon = new ImageIcon(tmp[3]);
        if (originalIcon.getIconWidth() > 0) {
            double scale = (double) rowHeight / originalIcon.getIconHeight();
            int scaledWidth = (int) (originalIcon.getIconWidth() * scale);
            Image scaledImage = originalIcon.getImage().getScaledInstance(scaledWidth, rowHeight, Image.SCALE_SMOOTH);
            this.cover = new ImageIcon(scaledImage);
        } else {
            // Empty icon if file is missing
            this.cover = new ImageIcon(); 
        }
    }

    public String getTitle() { return title; }
    public String getAuthor() { return author; }
    public double getPrice() { return price; }
    public ImageIcon getCover() { return cover; }

    public void setPrice(double price) { this.price = price; }
}