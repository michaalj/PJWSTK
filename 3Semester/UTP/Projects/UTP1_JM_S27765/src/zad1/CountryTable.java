package zad1;

import javax.imageio.ImageIO;
import javax.swing.*;
import javax.swing.table.DefaultTableCellRenderer;
import java.awt.*;
import java.awt.image.BufferedImage;
import java.io.*;
import java.util.ArrayList;


public class CountryTable {

    private JTable jTable;
    private String[] coreColumns;

    private String filePath = "";

    public CountryTable(String filePath) {
        this.filePath = filePath;
    }

    public JTable create() {
        ArrayList<String> data = new ArrayList<String>();
        try (BufferedReader bufferedReader = new BufferedReader(new FileReader(filePath))) {
            coreColumns = (bufferedReader.readLine()).split("\t");
            String line;
            int numberOfLines = 0;
            while ((line = bufferedReader.readLine()) != null) {
                data.add(line);
                numberOfLines++;
            }
            Object[][] dataCountries = new Object[numberOfLines][4];
            for (int i = 0; i < data.size(); i++) {
                Object[] rowData = data.get(i).split("\t");
                Integer population = Integer.parseInt((String) rowData[2]);

                BufferedImage countriesFlags = ImageIO.read(new File((String)rowData[3]));
                Image countriesFlagsScaled = countriesFlags.getScaledInstance(30, 10, Image.SCALE_SMOOTH);

                dataCountries[i] = new Object[]{rowData[0], rowData[1], population, countriesFlagsScaled};
            }
            jTable = new JTable(dataCountries, coreColumns);
            jTable.setRowSelectionAllowed(false);
            jTable.setCellSelectionEnabled(false);
            above20Million();
            flagColumn();

        } catch (FileNotFoundException e) {
            throw new RuntimeException(e);
        } catch (IOException e) {
            throw new RuntimeException(e);
        }
        return jTable;
    }

    public void above20Million() {
        DefaultTableCellRenderer cellRenderer = new DefaultTableCellRenderer() {
            @Override
            public void setValue(Object value) {
                if (value instanceof Integer) {
                    Integer population = (Integer) value;
                    if (population > 20000000) {
                        setForeground(Color.red);
                    } else {
                        setForeground(Color.black);
                    }
                    setText(value.toString());
                } else {
                    super.setValue(value);
                }
            }
        };
        cellRenderer.setHorizontalAlignment(SwingConstants.HORIZONTAL);
        jTable.getColumnModel().getColumn(2).setCellRenderer(cellRenderer);
    }

    public void flagColumn(){
        DefaultTableCellRenderer flags = new DefaultTableCellRenderer(){
            @Override
            public Component getTableCellRendererComponent(JTable table,Object value,boolean isSelected, boolean hasFocus, int row, int column){
                JLabel jLabel = new JLabel();
                jLabel.setIcon(new ImageIcon((Image) value));
                jLabel.setHorizontalAlignment(JLabel.HORIZONTAL);
                return jLabel;
            }
        };
        jTable.getColumnModel().getColumn(3).setCellRenderer(flags);
    }
}

