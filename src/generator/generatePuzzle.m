function [puzzle, solution] = generatePuzzle(targetClues)
%GENERATEPUZZLE Generate a Sudoku puzzle with a unique solution.
%
%   [puzzle, solution] = generatePuzzle(targetClues)
%
%   Input:
%       targetClues - Desired number of remaining clues
%
%   Outputs:
%       puzzle   - Generated Sudoku puzzle
%       solution - Completed solution
%
%   The actual number of clues may exceed the requested target
%   if further removals would destroy uniqueness.

    % Set the default number of clues
    if nargin < 1
        targetClues = 35;
    end

    % Validate the requested number of clues
    validateattributes(targetClues, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'integer', ...
         '>=', 1, '<=', 81});

    % Generate a randomized completed board
    solution = generateSolution();

    % Initialize the puzzle
    puzzle = solution;

    % Randomize the order of cell removal
    positions = randperm(81);

    % Track the number of remaining clues
    remainingClues = 81;

    % Attempt to remove each digit
    for position = positions

        % Stop when the target is reached
        if remainingClues <= targetClues
            break;
        end

        % Store the original digit
        originalValue = puzzle(position);

        % Temporarily remove the digit
        puzzle(position) = 0;

        % Verify that the puzzle still has a unique solution
        if countSolutions(puzzle, 2) == 1

            remainingClues = remainingClues - 1;

        else

            % Restore the digit if uniqueness is lost
            puzzle(position) = originalValue;

        end

    end

end