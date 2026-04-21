package task4;

import javax.swing.*;
import javax.swing.border.LineBorder;
import java.awt.*;
import java.io.File;
import java.util.ArrayList;
import java.util.List;

public class SlideShowApp extends JFrame {
    private List<Image> images = new ArrayList<>();
    private List<JLabel> thumbnails = new ArrayList<>();
    private int currentIndex = 0;
    
    private JPanel mainImagePanel;
    private JPanel thumbnailPanel;
    private Timer slideTimer;

    public SlideShowApp() {
        setTitle("Slide show");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setSize(800, 600);
        setLayout(new BorderLayout());

        // 1. Choose Directory
        JFileChooser chooser = new JFileChooser();
        chooser.setFileSelectionMode(JFileChooser.DIRECTORIES_ONLY);
        int result = chooser.showOpenDialog(null);
        
        if (result == JFileChooser.APPROVE_OPTION) {
            loadImagesFromDirectory(chooser.getSelectedFile());
        } else {
            System.exit(0);
        }

        if (images.isEmpty()) {
            JOptionPane.showMessageDialog(null, "There are no images (.jpg, .png) in the directory!");
            System.exit(0);
        }

        // 2. Setup Thumbnails Panel (Task V)
        thumbnailPanel = new JPanel(new FlowLayout(FlowLayout.LEFT));
        JScrollPane scrollPane = new JScrollPane(thumbnailPanel);
        scrollPane.setPreferredSize(new Dimension(800, 100));
        scrollPane.setHorizontalScrollBarPolicy(ScrollPaneConstants.HORIZONTAL_SCROLLBAR_ALWAYS);
        
        for (Image img : images) {
            Image scaledThumb = img.getScaledInstance(80, 60, Image.SCALE_SMOOTH);
            JLabel thumbLabel = new JLabel(new ImageIcon(scaledThumb));
            thumbLabel.setBorder(new LineBorder(Color.GRAY, 2));
            thumbnails.add(thumbLabel);
            thumbnailPanel.add(thumbLabel);
        }
        add(scrollPane, BorderLayout.NORTH);

        // 3. Setup Main Image Panel (Task IV)
        mainImagePanel = new JPanel() {
            @Override
            protected void paintComponent(Graphics g) {
                super.paintComponent(g);
                if (!images.isEmpty()) {
                    Image currentImage = images.get(currentIndex);
                    
                    // Calculate Aspect Ratio Scaling
                    int panelW = getWidth();
                    int panelH = getHeight();
                    int imgW = currentImage.getWidth(null);
                    int imgH = currentImage.getHeight(null);
                    
                    double scale = Math.min((double) panelW / imgW, (double) panelH / imgH);
                    int drawW = (int) (imgW * scale);
                    int drawH = (int) (imgH * scale);
                    int drawX = (panelW - drawW) / 2;
                    int drawY = (panelH - drawH) / 2;
                    
                    g.drawImage(currentImage, drawX, drawY, drawW, drawH, null);
                }
            }
        };
        add(mainImagePanel, BorderLayout.CENTER);

        // 4. Setup Timer
        updateThumbnailBorders();
        slideTimer = new Timer(5000, e -> {
            currentIndex = (currentIndex + 1) % images.size();
            updateThumbnailBorders();
            // Triggers the scaling and redrawing
            mainImagePanel.repaint(); 
        });
        slideTimer.start();

        setLocationRelativeTo(null);
    }

    private void loadImagesFromDirectory(File dir) {
        File[] files = dir.listFiles((d, name) -> {
            String lower = name.toLowerCase();
            return lower.endsWith(".jpg") || lower.endsWith(".jpeg") || lower.endsWith(".png");
        });

        if (files != null) {
            for (File file : files) {
                ImageIcon icon = new ImageIcon(file.getAbsolutePath());
                images.add(icon.getImage());
            }
        }
    }

    private void updateThumbnailBorders() {
        for (int i = 0; i < thumbnails.size(); i++) {
            if (i == currentIndex) {
                // Active
                thumbnails.get(i).setBorder(new LineBorder(Color.BLUE, 3)); 
            } else {
                // Inactive
                thumbnails.get(i).setBorder(new LineBorder(Color.GRAY, 1)); 
            }
        }

        thumbnailPanel.scrollRectToVisible(thumbnails.get(currentIndex).getBounds());
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new SlideShowApp().setVisible(true));
    }
}