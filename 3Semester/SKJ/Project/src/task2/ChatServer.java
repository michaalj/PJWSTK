package task2;

import java.io.*;
import java.net.*;
import java.util.concurrent.CopyOnWriteArrayList;

public class ChatServer {

    private static final CopyOnWriteArrayList<ClientHandler> clients = new CopyOnWriteArrayList<>();

    public static void main(String[] args) throws IOException {
        if (args.length < 1) {
            System.err.println("Usage: java task2.ChatServer <port>");
            System.exit(1);
        }

        int port = Integer.parseInt(args[0]);

        try (ServerSocket serverSocket = new ServerSocket(port)) {
            System.out.println("[Task2] Chat server listening on port " + port);
            while (true) {
                Socket clientSocket = serverSocket.accept();
                try {
                    ClientHandler handler = new ClientHandler(clientSocket);
                    clients.add(handler);
                    handler.start();
                } catch (IOException e) {
                    System.err.println("[Task2] Failed to create client handler: " + e.getMessage());
                    clientSocket.close();
                }
            }
        }
    }

    private static void broadcastMessage(ClientHandler sender, String message) {
        for (ClientHandler client : clients) {
            if (client != sender) {
                client.sendMessage(message);
            }
        }
    }

    private static class ClientHandler extends Thread {

        private final Socket clientSocket;
        private final PrintWriter out;
        private final String clientId;
        private static int clientCount = 0;

        public ClientHandler(Socket socket) throws IOException {
            this.clientSocket = socket;
            this.out = new PrintWriter(new BufferedWriter(
                    new OutputStreamWriter(socket.getOutputStream())), true);
            synchronized (ClientHandler.class) {
                clientId = "client" + ++clientCount;
            }
            setName("ClientHandler-" + clientId);
            setDaemon(true);
            System.out.println("[Task2] " + clientId + " connected ("
                    + socket.getRemoteSocketAddress() + ")");
        }

        @Override
        public void run() {
            try (BufferedReader in = new BufferedReader(
                    new InputStreamReader(clientSocket.getInputStream()))) {

                String message;
                while ((message = in.readLine()) != null) {
                    String formatted = clientId + ": " + message;
                    System.out.println(formatted);
                    broadcastMessage(this, formatted);
                }

            } catch (IOException e) {
                System.err.println("[Task2] " + clientId + " I/O error: " + e.getMessage());
            } finally {
                clients.remove(this);
                try {
                    clientSocket.close();
                } catch (IOException ignored) {}
                System.out.println("[Task2] " + clientId + " disconnected.");
            }
        }

        public void sendMessage(String message) {
            out.println(message);
        }

        public String getClientId() {
            return clientId;
        }
    }
}