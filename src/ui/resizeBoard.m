function resizeBoard(view)
%RESIZEBOARD Adjust Sudoku digit sizes to the available board space.

    % Obtain the axes dimensions in pixels
    position = getpixelposition(view.axes);

    % Calculate the actual square board size
    boardSize = min(position(3), position(4));

    % Calculate the size of one cell
    cellSize = boardSize / 9;

    % Scale digit size proportionally
    digitSize = max(1, round(cellSize * 0.55));

    % Update all digit labels
    set(view.digits(:), 'FontSize', digitSize);

end