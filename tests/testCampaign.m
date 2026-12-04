function tests = testCampaign
%TESTCAMPAIGN Unit tests for campaign storage and integrity.

    tests = functiontests(localfunctions);

end


function testBoardSerialization(testCase)

    board = zeros(9, 9);

    board(1, 3) = 5;
    board(8, 7) = 9;

    encoded = encodeBoard(board);

    verifyEqual(testCase, numel(encoded), 81);

    decoded = decodeBoard(encoded);

    verifyEqual(testCase, decoded, board);

end


function testInvalidEncoding(testCase)

    verifyError(testCase, ...
        @() decodeBoard('12345'), ...
        'Sudoku:InvalidEncoding');

    verifyError(testCase, ...
        @() decodeBoard(repmat('A', 1, 81)), ...
        'Sudoku:InvalidEncoding');

end


function testCyclicBoard(testCase)

    board = [
        1 2 3 4 5 6 7 8 9;
        4 5 6 7 8 9 1 2 3;
        7 8 9 1 2 3 4 5 6;
        2 3 4 5 6 7 8 9 1;
        5 6 7 8 9 1 2 3 4;
        8 9 1 2 3 4 5 6 7;
        3 4 5 6 7 8 9 1 2;
        6 7 8 9 1 2 3 4 5;
        9 1 2 3 4 5 6 7 8
    ];

    verifyTrue(testCase, isCyclicBoard(board));

end


function testCampaignLevels(testCase)

    difficulties = {'Easy', 'Medium', 'Hard', 'Extreme'};

    for level = 1:20

        [puzzle, solution, difficulty] = loadPuzzle(level);

        expectedDifficulty = difficulties{ceil(level / 5)};

        verifyEqual(testCase, difficulty, expectedDifficulty);

        verifyTrue(testCase, isValidBoard(puzzle));

        verifyTrue(testCase, isValidBoard(solution));

        verifyEqual(testCase, nnz(solution), 81);

        verifyFalse(testCase, isCyclicBoard(solution));

        verifyEqual(testCase, countSolutions(puzzle), 1);

        verifyEqual(testCase, solveSudoku(puzzle), solution);

        verifyEqual(testCase, ...
            evaluateDifficulty(puzzle), expectedDifficulty);

    end

end


function testDistinctCampaignBoards(testCase)

    puzzles = strings(20, 1);

    solutions = strings(20, 1);

    for level = 1:20

        [puzzle, solution] = loadPuzzle(level);

        puzzles(level) = string(encodeBoard(puzzle));

        solutions(level) = string(encodeBoard(solution));

    end

    verifyEqual(testCase, numel(unique(puzzles)), 20);

    verifyEqual(testCase, numel(unique(solutions)), 20);

end


function testCampaignSize(testCase)

    % Locate the project root directory
    projectFolder = getProjectRoot();

    % Locate the campaign database
    filePath = fullfile(projectFolder, 'data', 'puzzles.csv');

    options = detectImportOptions(filePath);

    options = setvartype(options, ...
        {'Difficulty', 'Puzzle', 'Solution'}, 'string');

    campaign = readtable(filePath, options);

    verifyEqual(testCase, height(campaign), 20);

    verifyEqual(testCase, campaign.Level, (1:20).');

end