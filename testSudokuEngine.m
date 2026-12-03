function tests = testSudokuEngine
%TESTSUDOKUENGINE Unit tests for the Sudoku engine.

    tests = functiontests(localfunctions);

end


function testEmptyBoard(testCase)

    board = zeros(9, 9);

    verifyTrue(testCase, isValidBoard(board));

end


function testInvalidDimensions(testCase)

    verifyFalse(testCase, isValidBoard(zeros(8, 9)));
    verifyFalse(testCase, isValidBoard(zeros(9, 10)));

end


function testInvalidValues(testCase)

    board = zeros(9, 9);

    invalidValues = [-1, 10, 1.5, NaN, Inf];

    for value = invalidValues

        board(1, 1) = value;

        verifyFalse(testCase, isValidBoard(board));

    end

end


function testDuplicateRow(testCase)

    board = zeros(9, 9);

    board(1, 1) = 5;
    board(1, 9) = 5;

    verifyFalse(testCase, isValidBoard(board));

end


function testDuplicateColumn(testCase)

    board = zeros(9, 9);

    board(1, 1) = 5;
    board(9, 1) = 5;

    verifyFalse(testCase, isValidBoard(board));

end


function testDuplicateSubgrid(testCase)

    board = zeros(9, 9);

    board(1, 1) = 5;
    board(2, 2) = 5;

    verifyFalse(testCase, isValidBoard(board));

end


function testCandidates(testCase)

    board = examplePuzzle();

    verifyEqual(testCase, getCandidates(board, 1, 3), [1 2 4]);
    verifyEqual(testCase, getCandidates(board, 5, 5), 5);
    verifyEmpty(testCase, getCandidates(board, 1, 1));

end


function testSolvePuzzle(testCase)

    board = examplePuzzle();

    [solution, solved] = solveSudoku(board);

    verifyTrue(testCase, solved);
    verifyTrue(testCase, isValidBoard(solution));
    verifyEqual(testCase, nnz(solution), 81);

    verifyEqual(testCase, ...
        solution(board ~= 0), board(board ~= 0));

end


function testUnsolvableBoard(testCase)

    board = zeros(9, 9);

    board(1, 1:8) = 1:8;
    board(2, 9) = 9;

    [solution, solved] = solveSudoku(board);

    verifyTrue(testCase, isValidBoard(board));
    verifyFalse(testCase, solved);
    verifyEmpty(testCase, solution);

end


function testUniqueSolution(testCase)

    board = examplePuzzle();

    verifyEqual(testCase, countSolutions(board), 1);

end


function testMultipleSolutions(testCase)

    board = zeros(9, 9);

    verifyEqual(testCase, countSolutions(board), 2);

end


function testGenerateSolution(testCase)

    previousState = rng;
    cleanup = onCleanup(@() rng(previousState));

    rng(82125, 'twister');

    solution = generateSolution();

    verifyTrue(testCase, isValidBoard(solution));
    verifyEqual(testCase, nnz(solution), 81);

end


function testGeneratePuzzle(testCase)

    previousState = rng;
    cleanup = onCleanup(@() rng(previousState));

    rng(82125, 'twister');

    [puzzle, solution] = generatePuzzle(35);

    verifyTrue(testCase, isValidBoard(puzzle));
    verifyTrue(testCase, isValidBoard(solution));

    verifyEqual(testCase, nnz(solution), 81);
    verifyGreaterThanOrEqual(testCase, nnz(puzzle), 35);
    verifyLessThan(testCase, nnz(puzzle), 81);

    verifyEqual(testCase, countSolutions(puzzle), 1);

    verifyEqual(testCase, ...
        puzzle(puzzle ~= 0), solution(puzzle ~= 0));

end


function testCompleteBoard(testCase)

    [board, solved] = solveSudoku(examplePuzzle());

    verifyTrue(testCase, solved);

    [solution, solved] = solveSudoku(board);

    verifyTrue(testCase, solved);
    verifyEqual(testCase, solution, board);

end


function testNoClueRemoval(testCase)

    [puzzle, solution] = generatePuzzle(81);

    verifyEqual(testCase, puzzle, solution);

end


function board = examplePuzzle()

    board = [
        5 3 0 0 7 0 0 0 0;
        6 0 0 1 9 5 0 0 0;
        0 9 8 0 0 0 0 6 0;
        8 0 0 0 6 0 0 0 3;
        4 0 0 8 0 3 0 0 1;
        7 0 0 0 2 0 0 0 6;
        0 6 0 0 0 0 2 8 0;
        0 0 0 4 1 9 0 0 5;
        0 0 0 0 8 0 0 7 9
    ];

end

function testCandidateMatrix(testCase)

    board = examplePuzzle();

    candidates = buildCandidateMatrix(board);

    verifySize(testCase, candidates, [9, 9, 9]);

    verifyTrue(testCase, candidates(1, 3, 1));
    verifyTrue(testCase, candidates(1, 3, 2));
    verifyTrue(testCase, candidates(1, 3, 4));

    verifyEqual(testCase, nnz(candidates(1, 3, :)), 3);
    verifyEqual(testCase, nnz(candidates(1, 1, :)), 0);

end


function testNakedSingle(testCase)

    candidates = buildCandidateMatrix(examplePuzzle());

    [row, col, digit] = findNakedSingle(candidates);

    verifyEqual(testCase, row, 5);
    verifyEqual(testCase, col, 5);
    verifyEqual(testCase, digit, 5);

end


function testNoNakedSingle(testCase)

    candidates = true(9, 9, 9);

    [row, col, digit] = findNakedSingle(candidates);

    verifyEqual(testCase, [row, col, digit], [0, 0, 0]);

end


function testHiddenSingleRow(testCase)

    candidates = true(9, 9, 9);

    candidates(1, :, 7) = false;
    candidates(1, 4, 7) = true;

    [row, col, digit, unit] = findHiddenSingle(candidates);

    verifyEqual(testCase, [row, col, digit], [1, 4, 7]);
    verifyEqual(testCase, unit, 'row');

end


function testHiddenSingleColumn(testCase)

    candidates = true(9, 9, 9);

    candidates(:, 5, 3) = false;
    candidates(8, 5, 3) = true;

    [row, col, digit, unit] = findHiddenSingle(candidates);

    verifyEqual(testCase, [row, col, digit], [8, 5, 3]);
    verifyEqual(testCase, unit, 'column');

end


function testHiddenSingleBox(testCase)

    candidates = true(9, 9, 9);

    candidates(4:6, 4:6, 9) = false;
    candidates(5, 6, 9) = true;

    [row, col, digit, unit] = findHiddenSingle(candidates);

    verifyEqual(testCase, [row, col, digit], [5, 6, 9]);
    verifyEqual(testCase, unit, 'box');

end


function testNoHiddenSingle(testCase)

    candidates = true(9, 9, 9);

    [row, col, digit, unit] = findHiddenSingle(candidates);

    verifyEqual(testCase, [row, col, digit], [0, 0, 0]);
    verifyEmpty(testCase, unit);

end


function testSolveWithSingles(testCase)

    board = examplePuzzle();

    [result, solved, stats] = solveWithSingles(board);

    [solution, success] = solveSudoku(board);

    verifyTrue(testCase, success);
    verifyTrue(testCase, solved);
    verifyEqual(testCase, result, solution);

    verifyEqual(testCase, stats.nakedSingles, 51);
    verifyEqual(testCase, stats.hiddenSingles, 0);

end


function testSinglesStalledBoard(testCase)

    board = zeros(9, 9);

    [result, solved, stats] = solveWithSingles(board);

    verifyFalse(testCase, solved);
    verifyEqual(testCase, result, board);
    verifyEqual(testCase, stats.nakedSingles, 0);
    verifyEqual(testCase, stats.hiddenSingles, 0);

end