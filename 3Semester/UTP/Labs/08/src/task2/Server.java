package task2;

import java.io.*;
import java.net.*;
import java.util.concurrent.*;

public class Server {
    public static void main(String[] args) throws IOException {
        ServerSocket serverSocket = new ServerSocket(8080);
        ExecutorService executor = Executors.newFixedThreadPool(10);

        System.out.println("Server started on port 8080");
        try {
            while (true) {
                Socket client = serverSocket.accept();
                System.out.println("New connection from " + client.getInetAddress());

                FutureTask<Void> task = new FutureTask<>(() -> {
                    handleClient(client);
                    return null;
                });
                executor.execute(task);
            }
        } finally {
            serverSocket.close();
            executor.shutdown();
        }
    }

    private static void handleClient(Socket socket) {
        try (
            BufferedReader in = new BufferedReader(new InputStreamReader(socket.getInputStream()));
            PrintWriter out = new PrintWriter(socket.getOutputStream(), true)
        ) {
            String line;
            while ((line = in.readLine()) != null) {
                System.out.println("Received from client: " + line);
                out.println("Received: " + line);
            }
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            try { socket.close(); } catch (IOException e) { e.printStackTrace(); }
        }
    }
}
