package zad1;

import java.io.*;
import java.net.*;
import java.util.*;

class Client {
    Socket socket;
    String mainServerIp;
    int mainServerPort;

    public Client(String mainServerIp, int mainServerPort) {
        this.mainServerIp = mainServerIp;
        this.mainServerPort = mainServerPort;
    }

    public Client() {
        try {
            this.socket = new Socket("localhost", 1234);
        } catch (IOException e) {
            throw new RuntimeException(e);
        }
    }

    public String sendRequestToMainServer(String line) {
        String result = "";
        try (Socket socket = new Socket(mainServerIp, mainServerPort)) {

            PrintWriter out = new PrintWriter(
                    socket.getOutputStream(), true);

            BufferedReader in
                    = new BufferedReader(new InputStreamReader(
                    socket.getInputStream()));

            String[] params = line.split(";");
            String word = params[0];
            String languageCode = params[1];
            String targetPort = params[2];

            out.println(line);
            out.flush();

            String mainServerResponse = in.readLine();
            if (!mainServerResponse.equals("")) {
                System.out.println(mainServerResponse);
                result = mainServerResponse;
            } else {
                try (ServerSocket server = new ServerSocket(Integer.parseInt(targetPort))) {
                    server.setReuseAddress(true);
                    boolean responseHandled = false;

                    while (!responseHandled) {

                        Socket client = server.accept();
                        try {

                            PrintWriter printWriter = new PrintWriter(
                                    client.getOutputStream(), true);

                            BufferedReader bufferedReader = new BufferedReader(
                                    new InputStreamReader(
                                            client.getInputStream()));

                            String translation;
                            while ((translation = bufferedReader.readLine()) != null) {
                                System.out.println(" : " + translation);
                                result = translation;
                            }
                            responseHandled = true;
                        } catch (IOException ioException) {
                            ioException.printStackTrace();
                        }
                    }
                }
            }
        } catch (IOException ioe) {
            ioe.printStackTrace();
        }
        return result;
    }

    public static void main(String[] args) {
        try (Socket socket = new Socket("localhost", 1234)) {

            PrintWriter out = new PrintWriter(
                    socket.getOutputStream(), true);

            BufferedReader in
                    = new BufferedReader(new InputStreamReader(
                    socket.getInputStream()));

            Scanner sc = new Scanner(System.in);
            String line = null;

            while (!"exit".equalsIgnoreCase(line)) {

                line = sc.nextLine();

                String[] params = line.split(";");
                String word = params[0];
                String languageCode = params[1];
                String targetPort = params[2];

                out.println(line);
                out.flush();

                String mainServerResponse = in.readLine();
                if (!mainServerResponse.equals("")) {
                    System.out.println(mainServerResponse);
                } else {
                    try (ServerSocket server = new ServerSocket(Integer.parseInt(targetPort))) {
                        server.setReuseAddress(true);
                        boolean responseHandled = false;

                        while (!responseHandled) {

                            Socket client = server.accept();
                            try {

                                PrintWriter printWriter = new PrintWriter(
                                        client.getOutputStream(), true);

                                BufferedReader bufferedReader = new BufferedReader(
                                        new InputStreamReader(
                                                client.getInputStream()));

                                String translation;
                                while ((translation = bufferedReader.readLine()) != null) {
                                    System.out.println(" : " + translation);
                                }
                                responseHandled = true;
                            } catch (IOException ioException) {
                                ioException.printStackTrace();
                            }
                        }
                    }
                }
            }
            sc.close();
        } catch (IOException ioe) {
            ioe.printStackTrace();
        }
    }
}
