package task1;

import java.io.*;
import java.net.*;
import java.nio.file.*;
import java.util.*;

public class Server {

    private static final String DIRECTORY = "files";
    private static final String NO_SUCH_FILE = "NO SUCH FILE\n";
    private static final String NO_SUCH_COMMAND = "NO SUCH COMMAND\n";

    public static void main(String[] args) throws IOException {
        if (args.length < 1) {
            System.err.println("Usage: java task1.Server <port>");
            System.exit(1);
        }

        int port = Integer.parseInt(args[0]);

        try (ServerSocket serverSocket = new ServerSocket(port)) {
            System.out.println("[Task1] File server listening on port " + port);
            while (true) {
                Socket clientSocket = serverSocket.accept();
                Thread clientThread = new Thread(() -> handleClient(clientSocket));
                clientThread.setDaemon(true);
                clientThread.start();
            }
        }
    }

    private static void handleClient(Socket clientSocket) {
        try (clientSocket;
             BufferedReader in  = new BufferedReader(new InputStreamReader(clientSocket.getInputStream()));
             BufferedWriter out = new BufferedWriter(new OutputStreamWriter(clientSocket.getOutputStream()))) {

            String line = in.readLine();
            if (line == null) return;

            if ("FILE LIST".equals(line)) {
                handleFileList(out);
            } else if (line.startsWith("GET ")) {
                handleGetFile(line.substring(4), out);
            } else {
                out.write(NO_SUCH_COMMAND);
            }
            out.flush();

        } catch (IOException e) {
            System.err.println("[Task1] Client error: " + e.getMessage());
        }
    }

    private static void handleFileList(BufferedWriter out) throws IOException {
        Path dir = Paths.get(DIRECTORY);
        if (!Files.isDirectory(dir)) {
            System.err.println("[Task1] Directory '" + DIRECTORY + "' not found.");
            return;
        }
        try (DirectoryStream<Path> stream = Files.newDirectoryStream(dir, "*.txt")) {
            for (Path file : stream) {
                out.write(file.getFileName().toString() + "\n");
            }
        }
    }

    private static void handleGetFile(String fileName, BufferedWriter out) throws IOException {
        
        Path base = Paths.get(DIRECTORY).toAbsolutePath().normalize();
        Path file = base.resolve(fileName).normalize();

        if (!file.startsWith(base)) {
            out.write(NO_SUCH_FILE);
            return;
        }

        if (Files.exists(file) && !Files.isDirectory(file)) {
            for (String line : Files.readAllLines(file)) {
                out.write(line + "\n");
            }
        } else {
            out.write(NO_SUCH_FILE);
        }
    }
}