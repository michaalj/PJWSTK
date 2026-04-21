package task3;

import java.io.*;
import java.net.*;
import java.nio.file.*;
import javax.net.ssl.*;

public class Server {

    private static final String DIRECTORY = "files";
    private static final String NO_SUCH_FILE    = "NO SUCH FILE\n";
    private static final String NO_SUCH_COMMAND = "NO SUCH COMMAND\n";

    public static void main(String[] args) throws Exception {
        if (args.length < 1) {
            System.err.println("Usage: java -Djavax.net.ssl.keyStore=keystore.jks " +
                               "-Djavax.net.ssl.keyStorePassword=<pass> task3.Server <port>");
            System.exit(1);
        }

        int port = Integer.parseInt(args[0]);

        SSLServerSocketFactory factory =
                (SSLServerSocketFactory) SSLServerSocketFactory.getDefault();

        try (SSLServerSocket serverSocket =
                     (SSLServerSocket) factory.createServerSocket(port)) {

            serverSocket.setEnabledCipherSuites(serverSocket.getSupportedCipherSuites());
            System.out.println("[Task3] SSL file server listening on port " + port);

            while (true) {
                SSLSocket clientSocket = (SSLSocket) serverSocket.accept();
                Thread t = new Thread(() -> handleClient(clientSocket));
                t.setDaemon(true);
                t.start();
            }
        }
    }

    private static void handleClient(SSLSocket sslSocket) {
        try (sslSocket;
             BufferedReader in  = new BufferedReader(new InputStreamReader(sslSocket.getInputStream()));
             BufferedWriter out = new BufferedWriter(new OutputStreamWriter(sslSocket.getOutputStream()))) {

            String command = in.readLine();
            if (command == null) return;

            if ("FILE LIST".equals(command)) {
                handleFileList(out);
            } else if (command.startsWith("GET ")) {
                handleGetFile(command.substring(4), out);
            } else {
                out.write(NO_SUCH_COMMAND);
            }
            out.flush();

        } catch (IOException e) {
            System.err.println("[Task3] Client error: " + e.getMessage());
        }
    }

    private static void handleFileList(BufferedWriter out) throws IOException {
        Path dir = Paths.get(DIRECTORY);

        if (!Files.isDirectory(dir)) {
            System.err.println("[Task3] Directory '" + DIRECTORY + "' not found.");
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