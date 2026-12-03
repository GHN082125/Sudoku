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