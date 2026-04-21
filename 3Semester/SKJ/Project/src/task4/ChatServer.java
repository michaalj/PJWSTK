package task4;

import javax.net.ssl.*;
import java.io.*;
import java.util.Collections;
import java.util.HashSet;
import java.util.Set;

public class ChatServer {

    private static final Set<ClientHandler> clients =
            Collections.synchronizedSet(new HashSet<>());

    public static void main(String[] args) throws Exception {
        if (args.length < 1) {
            System.err.println("Usage: java -Djavax.net.ssl.keyStore=keystore.jks " +
                               "-Djavax.net.ssl.keyStorePassword=<pass> task4.ChatServer <port>");
            System.exit(1);
        }

        int port = Integer.parseInt(args[0]);

        SSLServerSocketFactory factory =
                (SSLServerSocketFactory) SSLServerSocketFactory.getDefault();

        try (SSLServerSocket serverSocket =
                     (SSLServerSocket) factory.createServerSocket(port)) {

            serverSocket.setEnabledCipherSuites(serverSocket.getSupportedCipherSuites());
            System.out.println("[Task4] SSL chat server listening on port " + port);

            while (true) {
                SSLSocket clientSocket = (SSLSocket) serverSocket.accept();
                try {
                    ClientHandler handler = new ClientHandler(clientSocket);
                    clients.add(handler);
                    handler.start();
                } catch (IOException e) {
                    System.err.println("[Task4] Failed to create client handler: " + e.getMessage());
                    clientSocket.close();
                }
            }
        }
    }

    private static void broadcastMessage(String senderId, String message) {

        synchronized (clients) {
            for (ClientHandler client : clients) {
                if (!client.getClientId().equals(senderId)) {
                    client.sendMessage(message);
                }
            }
        }
    }

    private static class ClientHandler extends Thread {

        private final SSLSocket clientSocket;
        private final PrintWriter out;
        private final String clientId;

        private static int clientCount = 0;

        public ClientHandler(SSLSocket socket) throws IOException {
            this.clientSocket = socket;
            this.out = new PrintWriter(
                    new BufferedWriter(new OutputStreamWriter(socket.getOutputStream())), true);
            synchronized (ClientHandler.class) {
                clientId = "client" + ++clientCount;
            }
            setName("ClientHandler-" + clientId);
            setDaemon(true);
            System.out.println("[Task4] " + clientId + " connected ("
                    + socket.getRemoteSocketAddress() + ")");
        }

        @Override
        public void run() {
            try (BufferedReader in = new BufferedReader(
                    new InputStreamReader(clientSocket.getInputStream()))) {

                String line;
                while ((line = in.readLine()) != null) {
                    String formatted = clientId + ": " + line;
                    System.out.println(formatted);
                    broadcastMessage(clientId, formatted);
                }

            } catch (IOException e) {
                System.err.println("[Task4] " + clientId + " I/O error: " + e.getMessage());
            } finally {
                clients.remove(this);
                try {
                    clientSocket.close();
                } catch (IOException ignored) {}
                System.out.println("[Task4] " + clientId + " disconnected.");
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