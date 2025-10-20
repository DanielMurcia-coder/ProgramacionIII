defmodule I do

    # // ----------------- Knight's Tour ----------------- //

    # // Possible moves for a knight in chess

    @dx [ 2 , 1 , -1, -2, -2 , -1 , 1  , 2 ]
    @dy [ 1 , 2 , 2 , 1 , -1 , -2 , -2 , -1]

    # // Check if the move is valid

    def is_valid_move?(x, y, n, board) do # n = number of cells on a row, board_size = n*n
        x >= 0 && y >= 0 && x < n && y < n && Enum.at(Enum.at(board,x),y) == -1
    end
    # // Knight's Tour recursive function

    def knight_tour_util(x, y, step_count, n , board) do
        if(step_count == n * n) do
            {:ok, board}
        else
            # // Try all next moves from the current coordinate x, y
            try_moves(0 , x , y , step_count , n , board)
        end
    end

    defp try_moves(8, x, y, step_count, n, board), do: :error

    defp try_moves(i, x, y, step_count, n, board) do
        nx = x + Enum.at(@dx, i)
        ny = y + Enum.at(@dy, i)

        if is_valid_move?(nx, ny, n, board) do
            new_board = set_cell(board, nx, ny, step_count)

            case knight_tour_util(nx, ny, step_count + 1, n, new_board) do
                {:ok, final_board} -> {:ok, final_board}
                :error -> try_moves(i + 1, x, y, step_count, n, board)
            end
        else
            try_moves(i + 1, x, y, step_count, n, board)
        end
    end

    # // Initialize the board and start the tour

    def knight_tour(n) do

        # // Create an n x n chessboard initialized with -1
        board = for _ <- 0..(n-1), do: for _ <- 0..(n-1), do: -1
        initial_board = set_cell(board, 0, 0, 0) # Starting position

        case knight_tour_util(0, 0, 1, n, initial_board) do
            {:ok, final_board} -> print_board(final_board, n)
            :error -> IO.puts("No solution found")
        end
    end

    # // Print the chessboard

    def print_board(board, n) do
        # // calculate the maximum width needed for formatting
        max_width = (n * n - 1) |> Integer.to_string() |> String.length()
    
        # // Create a cell with borders: "+----"
        cell_border = "+" <> String.duplicate("-", max_width + 2)  # +2 por los espacios laterales
        horizontal_line = String.duplicate(cell_border, n) <> "+"
    
        # // Print the top border
        IO.puts(horizontal_line)
    
        # // Print each row
        for i <- 0..(n - 1) do
        # // Build each cell in the row
        cells = for j <- 0..(n - 1) do
            val = Enum.at(Enum.at(board, i), j)

            # // val_str = if val == -1, do: ".", else: Integer.to_string(val)
            
            val_str = Integer.to_string(val)

            # // Center with spaces: " XX "

            " " <> String.pad_leading(val_str, max_width) <> " "
        end
    
        # // Print the row with vertical borders
        IO.puts("|" <> Enum.join(cells, "|") <> "|")
        # // Print the horizontal border after each row
        IO.puts(horizontal_line)
        end
    end
    # // ----------------- Auxiliars  ----------------- //

    # // Auxiliary function for set a cell  in board

    def set_cell(board, x, y, value) do
        List.update_at(board, x, fn row ->
            List.update_at(row, y, fn _ -> value end)
        end)
    end

    # // ----------------- Main ----------------- //

    def main do
        "Ingrese el tamaño del tablero (n x n): "
        |> Util.ingresar(:entero)
        |> knight_tour()
    end
end


I.main()