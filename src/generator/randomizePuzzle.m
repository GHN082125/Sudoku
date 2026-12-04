function [newPuzzle, newSolution] = randomizePuzzle(puzzle, solution)
%RANDOMIZEPUZZLE Apply Sudoku-preserving random transformations.

    % Validate the supplied boards
    if ~isValidBoard(puzzle) || ~isValidBoard(solution)

        error('Sudoku:InvalidBoard', ...
            'The supplied Sudoku boards are invalid.');

    end

    % Verify that the solution is complete
    if any(solution(:) == 0)

        error('Sudoku:IncompleteSolution', ...
            'The supplied solution is incomplete.');

    end

    % Verify consistency between the puzzle and its solution
    if ~isequal(puzzle(puzzle ~= 0), solution(puzzle ~= 0))

        error('Sudoku:InconsistentPuzzle', ...
            'The puzzle does not match its solution.');

    end

    % Generate row and column permutations
    rowOrder = generatePermutation();

    colOrder = generatePermutation();

    % Apply spatial transformations
    newPuzzle = puzzle(rowOrder, colOrder);

    newSolution = solution(rowOrder, colOrder);

    % Generate a digit permutation
    digitMap = [0, randperm(9)];

    % Apply the digit permutation
    newPuzzle = digitMap(double(newPuzzle) + 1);

    newSolution = digitMap(double(newSolution) + 1);

    % Randomly transpose both boards
    if rand() < 0.5

        newPuzzle = newPuzzle.';

        newSolution = newSolution.';

    end

end


function order = generatePermutation()
%GENERATEPERMUTATION Generate a Sudoku-preserving index permutation.

    % Randomize the order of the three groups
    groups = randperm(3);

    order = zeros(1, 9);

    for i = 1:3

        % Calculate the original group offset
        offset = 3 * (groups(i) - 1);

        % Determine the destination positions
        indices = 3 * (i - 1) + (1:3);

        % Randomize positions within the group
        order(indices) = offset + randperm(3);

    end

end