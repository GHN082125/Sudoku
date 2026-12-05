function [digitColour, backgroundColour, fontWeight] = ...
    getRevealStyle(state, row, col, theme)
%GETREVEALSTYLE Determine the appearance of a revealed Sudoku cell.

    % Default cell appearance
    backgroundColour = theme.surface;
    fontWeight = 'normal';

    % Original Sudoku clues
    if state.fixedCells(row, col)

        digitColour = theme.fixedDigit;
        fontWeight = 'bold';

        return;

    end

    % Previously empty cells
    if state.board(row, col) == 0

        digitColour = theme.revealedDigit;

        return;

    end

    % Correct player entries
    if state.board(row, col) == state.solution(row, col)

        digitColour = theme.playerDigit;

        return;

    end

    % Incorrect player entries
    digitColour = theme.correctedDigit;
    backgroundColour = theme.correctedCell;

end