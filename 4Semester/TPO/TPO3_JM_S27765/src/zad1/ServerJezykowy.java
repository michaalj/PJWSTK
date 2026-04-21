package zad1;

import java.io.*;
import java.net.*;
import java.util.HashMap;
import java.util.Map;
import java.util.Scanner;

class ServerJezykowy {

    private final String languageCode;
    private Map<String, String> dictionary = new HashMap<>();
    private final int serverPort;

    public ServerJezykowy() {
        Scanner scanner = new Scanner(System.in);
        System.out.println("Enter dictionary file path: ");
        String path = scanner.nextLine();
        System.out.println("Enter language code: ");
        languageCode = scanner.nextLine();
        System.out.println("Enter port number: ");
        serverPort = scanner.nextInt();
        this.dictionary = readFile(path);
    }

    private Map<String, String> readFile(String path) {
        File file = new File(path);
        Scanner in = null;
        try {
            in = new Scanner(file);
            String line = "";
            Map<String, String> dict = new HashMap<>();
            while (in.hasNextLine()) {
                line = in.nextLine();
                String[] parts = line.split(" ");
                dict.put(parts[0], parts[1]);
            }
            return dict;
        } catch (FileNotFoundException e) {
            throw new RuntimeException(e);
        }
    }

    public void registerWithMainServer() {
        try (Socket socket = new Socket("localhost", 1234)) {

            PrintWriter printWriter = new PrintWriter(
                    socket.getOutputStream(), true);

            printWriter.println(languageCode + ";" + serverPort);
            printWriter.flush();

        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    public static void main(String[] args) {

        ServerSocket server = null;

        ServerJezykowy languageServer = new ServerJezykowy();
        languageServer.registerWithMainServer();

        try {

            server = new ServerSocket(languageServer.serverPort);
            server.setReuseAddress(true);

            while (true) {

                Socket client = server.accept();

                System.out.println("New client connected: "
                        + client.getInetAddress()
                        .getHostAddress());

                ClientHandler clientSock
                        = new ClientHandler(client, languageServer.dictionary);
                new Thread(clientSock).start();
            }
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            if (server != null) {
                try {
                    server.close();
                } catch (IOException e) {
                    e.printStackTrace();
                }
            }
        }
    }

    private static class ClientHandler implements Runnable {
        private final Socket clientSocket;
        Map<String, String> languageDictionary;

        public ClientHandler(Socket clientSocket, Map<String, String> languageDictionary) {
            this.clientSocket = clientSocket;
            this.languageDictionary = languageDictionary;
        }

        public void run() {
            PrintWriter out = null;
            BufferedReader in = null;
            try {

                out = new PrintWriter(
                        clientSocket.getOutputStream(), true);

                in = new BufferedReader(
                        new InputStreamReader(
                                clientSocket.getInputStream()));

                String line;
                while ((line = in.readLine()) != null) {

                    // format: <word>;<client ip>;<target port>
                    String[] params = line.split(";");
                    String word = params[0];
                    String clientAddress = params[1];
                    String targetPort = params[2];
                    String translation = languageDictionary.get(word);
                    if (translation == null) {
                        translation = "Word not found in dictionary.";
                    }
                    System.out.println(word + " - " + translation);
                    try (Socket socket = new Socket(clientAddress, Integer.parseInt(targetPort))) {

                        PrintWriter printWriter = new PrintWriter(
                                socket.getOutputStream(), true);

                        printWriter.println(translation);
                        printWriter.flush();

                    } catch (IOException e) {
                        e.printStackTrace();
                    }
                }
                out.println("");
            } catch (IOException e) {
                e.printStackTrace();
            } finally {
                try {
                    if (out != null) {
                        out.close();
                    }
                    if (in != null) {
                        in.close();
                        clientSocket.close();
                    }
                } catch (IOException e) {
                    e.printStackTrace();
                }
            }
        }
    }
}
