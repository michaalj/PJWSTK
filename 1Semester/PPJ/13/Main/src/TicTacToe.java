import java.util.Scanner;

public class TicTacToe {
    public static void main(String[] args) {

        byte[] board = new byte[9];
        int move;

        // Randomly assigning Player 1 and Player 2 symbols
        if (Math.random() * 2 > 1) {
            System.out.println("Player 1 : X");
            System.out.println("Player 2 : O");
        } else {
            System.out.println("Player 1 : O");
            System.out.println("Player 2 : X");
        }

        int turn = 0;
        Scanner scan = new Scanner(System.in); 
        
        for (; turn < 9; ) {
            System.out.print("Enter field number (1-9): ");
            move = scan.nextInt();
            move--;
            
            if (board[move] == 1 || board[move] == 2) {
                System.out.println("Field already taken, please enter again");
            } else {
                if (turn % 2 == 0)
                    board[move] = 1;
                if (turn % 2 == 1)
                    board[move] = 2;
                turn++;
            }

            // Check for a win or draw
            // Horizontal checks
            if ((board[0] == board[1]) && (board[0] == board[2]) && board[0] != 0) {
                if (board[0] == 1) System.out.println("Player 1 wins!");
                else System.out.println("Player 2 wins!");
                break;
            }
            if ((board[3] == board[4]) && (board[3] == board[5]) && board[3] != 0) {
                if (board[3] == 1) System.out.println("Player 1 wins!");
                else System.out.println("Player 2 wins!");
                break;
            }
            if ((board[6] == board[7]) && (board[6] == board[8]) && board[6] != 0) {
                if (board[6] == 1) System.out.println("Player 1 wins!");
                else System.out.println("Player 2 wins!");
                break;
            }

            // Vertical checks
            if ((board[0] == board[3]) && (board[0] == board[6]) && board[0] != 0) {
                if (board[0] == 1) System.out.println("Player 1 wins!");
                else System.out.println("Player 2 wins!");
                break;
            }
            if ((board[1] == board[4]) && (board[1] == board[7]) && board[1] != 0) {
                if (board[1] == 1) System.out.println("Player 1 wins!");
                else System.out.println("Player 2 wins!");
                break;
            }
            if ((board[2] == board[5]) && (board[2] == board[8]) && board[2] != 0) {
                if (board[2] == 1) System.out.println("Player 1 wins!");
                else System.out.println("Player 2 wins!");
                break;
            }

            // Diagonal checks
            if ((board[0] == board[4]) && (board[0] == board[8]) && board[0] != 0) {
                if (board[0] == 1) System.out.println("Player 1 wins!");
                else System.out.println("Player 2 wins!");
                break;
            }
            if ((board[2] == board[4]) && (board[2] == board[6]) && board[2] != 0) {
                if (board[2] == 1) System.out.println("Player 1 wins!");
                else System.out.println("Player 2 wins!");
                break;
            }
        }
        
        if (turn == 9) {
            System.out.println("Draw!");
        }

        scan.close();
    }
}