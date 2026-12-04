function colour = getCellColour(state, row, col, theme)
%GETCELLCOLOUR Determine the background colour of a Sudoku cell.

    selectedRow = state.selectedRow;
    selectedCol = state.selectedCol;

    selectedDigit = state.board(selectedRow, selectedCol);

    % Highest priority: selected cell
    if row == selectedRow && col == selectedCol

        colour = theme.selectedCell;
        return;

    end

    % Highlight matching non-zero digits
    if selectedDigit ~= 0 && ...
            state.board(row, col) == selectedDigit

        colour = theme.matchingCell;
        return;

    end

    % Determine whether the cells share a row or column
    sameRow = row == selectedRow;
    sameCol = col == selectedCol;

    % Determine whether the cells share a subgrid
    sameBox = ...
        floor((row - 1) / 3) == ...
        floor((selectedRow - 1) / 3) && ...
        floor((col - 1) / 3) == ...
        floor((selectedCol - 1) / 3);

    % Highlight related cells
    if sameRow || sameCol || sameBox

        colour = theme.relatedCell;
        return;

    end

    % Default background
    colour = theme.surface;

end