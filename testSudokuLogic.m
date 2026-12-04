function tests = testSudokuLogic
%TESTSUDOKULOGIC Unit tests for logical Sudoku solving techniques.

    tests = functiontests(localfunctions);

end


function testUnits(testCase)
% Verify the representation of all 27 Sudoku units.

    units = sudokuUnits();

    verifySize(testCase, units, [9, 27]);

    % Verify the first row
    verifyEqual(testCase, units(:, 1), (1:9:81).');

    % Verify the first column
    verifyEqual(testCase, units(:, 10), (1:9).');

    % Verify the first subgrid
    expectedBox = [1; 2; 3; 10; 11; 12; 19; 20; 21];

    verifyEqual(testCase, units(:, 19), expectedBox);

    % Verify that each group covers all 81 cells exactly once
    for first = [1, 10, 19]

        group = units(:, first:first+8);

        verifyEqual(testCase, sort(group(:)), (1:81).');

    end

end


function testPointing(testCase)
% Verify pointing pair and triple elimination.

    candidates = true(9, 9, 9);

    % Restrict digit 7 to the first row of the first subgrid
    candidates(2:3, 1:3, 7) = false;

    [result, technique, removed] = ...
        applyLockedCandidates(candidates);

    % Digit 7 must be eliminated from the remaining cells
    % of the first row
    expected = candidates;

    expected(1, 4:9, 7) = false;

    verifyEqual(testCase, result, expected);
    verifyEqual(testCase, technique, 'pointing');
    verifyEqual(testCase, removed, 6);

end


function testClaiming(testCase)
% Verify box-line reduction.

    candidates = true(9, 9, 9);

    % Restrict digit 2 in the first column to the first subgrid
    candidates(4:9, 1, 2) = false;

    [result, technique, removed] = ...
        applyLockedCandidates(candidates);

    % Digit 2 must be eliminated from the other columns
    % of the first subgrid
    expected = candidates;

    expected(1:3, 2:3, 2) = false;

    verifyEqual(testCase, result, expected);
    verifyEqual(testCase, technique, 'claiming');
    verifyEqual(testCase, removed, 6);

end


function testNakedPair(testCase)
% Verify naked pair elimination.

    candidates = true(9, 9, 9);

    % Create a naked pair containing digits 2 and 7
    candidates(1, [1, 5], :) = false;
    candidates(1, [1, 5], [2, 7]) = true;

    [result, removed] = applyNakedPair(candidates);

    % Remove digits 2 and 7 from the other cells in the row
    expected = candidates;

    expected(1, [2, 3, 4, 6, 7, 8, 9], [2, 7]) = false;

    verifyEqual(testCase, result, expected);
    verifyEqual(testCase, removed, 14);

    % Applying the technique again should produce no changes
    [secondResult, secondRemoved] = applyNakedPair(result);

    verifyEqual(testCase, secondResult, result);
    verifyEqual(testCase, secondRemoved, 0);

end


function testInvalidNakedPair(testCase)
% Verify that three identical candidate sets are not treated
% as a valid naked pair.

    candidates = true(9, 9, 9);

    candidates(1, [1, 4, 7], :) = false;
    candidates(1, [1, 4, 7], [2, 7]) = true;

    [result, removed] = applyNakedPair(candidates);

    verifyEqual(testCase, result, candidates);
    verifyEqual(testCase, removed, 0);

end


function testEasyPuzzle(testCase)
% Verify Easy difficulty classification.

    board = solveSudoku(hardExample());

    % Remove exactly one digit
    board(1, 1) = 0;

    [difficulty, stats] = evaluateDifficulty(board);

    verifyEqual(testCase, difficulty, 'Easy');
    verifyEqual(testCase, stats.nakedSingles, 1);
    verifyEqual(testCase, stats.hiddenSingles, 0);
    verifyEqual(testCase, stats.eliminations, 0);

end


function testMediumPuzzle(testCase)
% Verify Medium difficulty classification.

    board = [
        0 0 0 8 4 3 0 0 0;
        2 0 6 0 0 0 4 8 0;
        8 4 0 0 9 0 0 0 0;
        6 8 4 0 0 0 3 0 0;
        0 2 0 1 6 8 0 0 0;
        0 0 9 3 0 4 6 2 8;
        0 0 0 9 0 0 0 0 0;
        5 0 3 0 8 0 7 0 0;
        0 9 0 6 3 7 8 0 4
    ];

    [difficulty, stats] = evaluateDifficulty(board);

    verifyEqual(testCase, difficulty, 'Medium');
    verifyGreaterThan(testCase, stats.hiddenSingles, 0);
    verifyEqual(testCase, stats.eliminations, 0);

end


function testHardPuzzle(testCase)
% Verify Hard difficulty classification and candidate elimination.

    board = hardExample();

    % The singles-only solver should stall
    [partial, solved] = solveWithSingles(board);

    verifyFalse(testCase, solved);
    verifyEqual(testCase, nnz(partial == 0), 43);

    % The advanced logical solver should complete the puzzle
    [result, solved, stats] = solveLogically(board);

    verifyTrue(testCase, solved);
    verifyEqual(testCase, result, solveSudoku(board));

    % Verify the required advanced deduction
    verifyEqual(testCase, stats.pointing, 1);
    verifyEqual(testCase, stats.eliminations, 1);

    % Verify the difficulty classification
    verifyEqual(testCase, evaluateDifficulty(board), 'Hard');

end


function testUnratedPuzzle(testCase)
% Verify the classification of a puzzle requiring techniques
% beyond the current logical solver.

    board = [
        0 0 0 0 0 0 0 0 3;
        7 0 0 0 8 0 4 0 1;
        0 1 3 0 0 0 0 0 6;
        0 0 0 4 5 9 0 0 0;
        0 8 0 1 0 0 5 0 7;
        4 0 0 3 0 0 0 0 0;
        8 7 0 0 4 5 6 0 0;
        0 0 0 0 0 7 0 9 0;
        0 0 0 8 0 0 1 7 0
    ];

    % Confirm that the puzzle has a unique solution
    verifyEqual(testCase, countSolutions(board), 1);

    % Confirm that the current logical solver cannot solve it
    verifyEqual(testCase, evaluateDifficulty(board), 'Unrated');

end


function testAmbiguousPuzzle(testCase)
% Verify that ambiguous puzzles are rejected.

    board = zeros(9, 9);

    verifyError(testCase, ...
        @() evaluateDifficulty(board), ...
        'Sudoku:NotUnique');

end


function testContradiction(testCase)
% Verify contradiction detection.

    board = zeros(9, 9);

    board(1, 1:8) = 1:8;
    board(2, 9) = 9;

    [~, solved, stats] = solveLogically(board);

    verifyFalse(testCase, solved);
    verifyEqual(testCase, stats.status, 'contradiction');

end


function board = hardExample()
% Return a reference puzzle requiring candidate elimination.

    board = [
        0 6 8 2 0 0 0 0 0;
        2 0 0 8 0 7 0 6 0;
        0 7 3 0 0 4 0 9 0;
        0 0 0 4 7 5 3 0 0;
        0 3 0 0 0 0 2 0 0;
        0 0 0 0 0 0 0 4 5;
        8 0 6 0 5 3 0 0 7;
        0 5 0 7 4 0 0 0 0;
        0 0 1 0 0 2 0 0 0
    ];

end

function testHiddenPair(testCase)

    candidates = true(9, 9, 9);

    candidates(2, :, [3, 8]) = false;
    candidates(2, [1, 6], [3, 8]) = true;

    expected = candidates;

    expected(2, [1, 6], [1, 2, 4, 5, 6, 7, 9]) = false;

    [result, removed] = applyHiddenPair(candidates);

    verifyEqual(testCase, removed, 14);
    verifyEqual(testCase, result, expected);

end


function testInvalidHiddenPair(testCase)

    candidates = true(9, 9, 9);

    candidates(2, :, [3, 8]) = false;
    candidates(2, [1, 6], [3, 8]) = true;

    % Introduce an additional position for digit 8
    candidates(2, 7, 8) = true;

    [result, removed] = applyHiddenPair(candidates);

    verifyEqual(testCase, removed, 0);
    verifyEqual(testCase, result, candidates);

end


function testRowXWing(testCase)

    candidates = true(9, 9, 9);

    candidates([2, 7], :, 5) = false;
    candidates([2, 7], [3, 8], 5) = true;

    expected = candidates;

    expected([1, 3, 4, 5, 6, 8, 9], [3, 8], 5) = false;

    [result, removed] = applyXWing(candidates);

    verifyEqual(testCase, removed, 14);
    verifyEqual(testCase, result, expected);

end


function testColumnXWing(testCase)

    candidates = true(9, 9, 9);

    candidates(:, [2, 7], 5) = false;
    candidates([3, 8], [2, 7], 5) = true;

    expected = candidates;

    expected([3, 8], [1, 3, 4, 5, 6, 8, 9], 5) = false;

    [result, removed] = applyXWing(candidates);

    verifyEqual(testCase, removed, 14);
    verifyEqual(testCase, result, expected);

end


function testInvalidXWing(testCase)

    candidates = true(9, 9, 9);

    candidates([2, 7], :, 5) = false;
    candidates([2, 7], [3, 8], 5) = true;

    % Introduce an additional candidate position
    candidates(7, 9, 5) = true;

    [result, removed] = applyXWing(candidates);

    verifyEqual(testCase, removed, 0);
    verifyEqual(testCase, result, candidates);

end


function testExtremePuzzles(testCase)

    puzzles = extremeCandidates();

    for i = 1:numel(puzzles)

        board = decodeBoard(puzzles{i});

        [difficulty, stats] = evaluateDifficulty(board);

        [result, solved] = solveLogically(board);

        verifyTrue(testCase, solved);

        verifyEqual(testCase, difficulty, 'Extreme');

        verifyGreaterThan(testCase, stats.xWings, 0);

        verifyEqual(testCase, result, solveSudoku(board));

    end

end