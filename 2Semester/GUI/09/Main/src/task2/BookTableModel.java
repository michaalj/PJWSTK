package task2;

import javax.swing.table.AbstractTableModel;
import javax.swing.*;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;

public class BookTableModel extends AbstractTableModel {
    private List<Book> bookList;
    private static final String[] columnNames = {"Author", "Title", "Price", "Cover"};

    public BookTableModel(String path, int rowHeight) {
        bookList = new ArrayList<>();
        try {
            Files.readAllLines(Path.of(path)).forEach(line -> bookList.add(new Book(line, rowHeight)));
        } catch (IOException e) {
            System.err.println("File " + path + " not found. Starting with empty list.");
        }
    }

    @Override
    public int getRowCount() { return bookList.size(); }

    @Override
    public int getColumnCount() { return columnNames.length; }

    @Override
    public String getColumnName(int column) { return columnNames[column]; }

    @Override
    public Class<?> getColumnClass(int columnIndex) {
        switch (columnIndex) {
            case 2: return Double.class;
            case 3: return ImageIcon.class;
            default: return String.class;
        }
    }

    @Override
    public Object getValueAt(int rowIndex, int columnIndex) {
        Book book = bookList.get(rowIndex);
        switch (columnIndex) {
            case 0: return book.getAuthor();
            case 1: return book.getTitle();
            case 2: return book.getPrice();
            case 3: return book.getCover();
            default: return "N/D";
        }
    }

    // --- METHODS FOR EDITING AND MODIFYING ROWS ---

    @Override
    public boolean isCellEditable(int rowIndex, int columnIndex) {
        // Price column 
        return columnIndex == 2;
    }

    @Override
    public void setValueAt(Object aValue, int rowIndex, int columnIndex) {
        if (columnIndex == 2) {
            bookList.get(rowIndex).setPrice((Double) aValue);
            fireTableCellUpdated(rowIndex, columnIndex);
        }
    }

    public void removeRow(int rowIndex) {
        if (rowIndex >= 0 && rowIndex < bookList.size()) {
            bookList.remove(rowIndex);
            fireTableRowsDeleted(rowIndex, rowIndex);
        }
    }

    public void addDummyRow(int rowHeight) {
        String dummyLine = "New Author;New Title;99.99;missing.jpg";
        bookList.add(new Book(dummyLine, rowHeight));
        fireTableRowsInserted(bookList.size() - 1, bookList.size() - 1);
    }
}