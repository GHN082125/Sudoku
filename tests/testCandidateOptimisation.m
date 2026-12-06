function tests = testCandidateOptimisation
%TESTCANDIDATEOPTIMISATION Verify optimised candidate calculations.

    tests = functiontests(localfunctions);

end


function testEmptyBoardCandidates(testCase)

    board = zeros(9, 9);

    candidates = buildCandidateMatrix(board);

    verifySize(testCase, candidates, [9 9 9]);

    verifyTrue(testCase, all(candidates(:)));

end


function testCompletedBoardCandidates(testCase)

    [~, solution] = loadPuzzle(1);

    candidates = buildCandidateMatrix(solution);

    verifyFalse(testCase, any(candidates(:)));

end


function testCampaignCandidateEquivalence(testCase)

    config = getGameConfig();

    for level = 1:config.totalLevels

        puzzle = loadPuzzle(level);

        actual = buildCandidateMatrix(puzzle);

        expected = false(9, 9, 9);

        for row = 1:9

            for col = 1:9

                digits = getCandidates(puzzle, row, col);

                expected(row, col, digits) = true;

            end

        end

        verifyEqual(testCase, actual, expected);

    end

end


function testRandomPartialBoards(testCase)

    previousState = rng;

    cleanup = onCleanup(@() rng(previousState));

    rng(82125, 'twister');

    [~, solution] = loadPuzzle(1);

    for iteration = 1:50

        board = solution;

        positions = randperm(81, randi([1 80]));

        board(positions) = 0;

        actual = buildCandidateMatrix(board);

        expected = false(9, 9, 9);

        for row = 1:9

            for col = 1:9

                digits = getCandidates(board, row, col);

                expected(row, col, digits) = true;

            end

        end

        verifyEqual(testCase, actual, expected);

    end

end


function testCompletedBoardSelection(testCase)

    [~, solution] = loadPuzzle(1);

    [row, col, candidates] = findBestCell(solution);

    verifyEqual(testCase, row, 0);
    verifyEqual(testCase, col, 0);

    verifyEmpty(testCase, candidates);

end


function testMinimumRemainingValues(testCase)

    config = getGameConfig();

    for level = 1:config.totalLevels

        board = loadPuzzle(level);

        [row, col, candidates] = findBestCell(board);

        matrix = buildCandidateMatrix(board);

        counts = sum(matrix, 3);

        minimumCount = min(counts(board == 0));

        verifyEqual(testCase, board(row, col), 0);

        verifyEqual(testCase, ...
            numel(candidates), minimumCount);

        expected = getCandidates(board, row, col);

        verifyEqual(testCase, candidates(:), expected(:));

    end

end


function testDeterministicTieBreaking(testCase)

    board = zeros(9, 9);

    [row, col, candidates] = findBestCell(board, false);

    verifyEqual(testCase, row, 1);
    verifyEqual(testCase, col, 1);

    verifyEqual(testCase, candidates, 1:9);

end


function testContradictionDetection(testCase)

    board = zeros(9, 9);

    board(1, 1:8) = 1:8;

    board(2, 9) = 9;

    [row, col, candidates] = findBestCell(board);

    verifyEqual(testCase, row, 1);
    verifyEqual(testCase, col, 9);

    verifyEmpty(testCase, candidates);

end


function testRandomisedSelectionReproducibility(testCase)

    previousState = rng;

    cleanup = onCleanup(@() rng(previousState));

    board = zeros(9, 9);

    rng(82125, 'twister');

    [rowA, colA, candidatesA] = findBestCell(board, true);

    rng(82125, 'twister');

    [rowB, colB, candidatesB] = findBestCell(board, true);

    verifyEqual(testCase, rowA, rowB);
    verifyEqual(testCase, colA, colB);
    verifyEqual(testCase, candidatesA, candidatesB);

end


function testIncrementalCandidateUpdate(testCase)

    board = zeros(9, 9);

    candidates = buildCandidateMatrix(board);

    board(5, 5) = 7;

    updated = updateCandidates(candidates, 5, 5, 7);

    expected = buildCandidateMatrix(board);

    verifyEqual(testCase, updated, expected);

end


function testIncrementalUpdatePreservesEliminations(testCase)

    board = zeros(9, 9);

    candidates = buildCandidateMatrix(board);

    % Simulate previous logical eliminations
    candidates(1, 1, 3) = false;
    candidates(5, 2, 4) = false;
    candidates(6, 6, 8) = false;

    board(5, 5) = 7;

    updated = updateCandidates(candidates, 5, 5, 7);

    expected = candidates & buildCandidateMatrix(board);

    verifyEqual(testCase, updated, expected);

end


function testIncrementalUpdateAllPositions(testCase)

    board = zeros(9, 9);

    candidates = buildCandidateMatrix(board);

    for row = 1:9

        for col = 1:9

            digit = mod(row + col - 2, 9) + 1;

            updatedBoard = board;
            updatedBoard(row, col) = digit;

            updated = updateCandidates( ...
                candidates, row, col, digit);

            expected = buildCandidateMatrix(updatedBoard);

            verifyEqual(testCase, updated, expected);

        end

    end

end


function testIncrementalUpdateCampaign(testCase)

    for level = 1:20

        [board, solution] = loadPuzzle(level);

        candidates = buildCandidateMatrix(board);

        emptyCells = find(board == 0);

        for i = 1:numel(emptyCells)

            [row, col] = ind2sub([9, 9], emptyCells(i));

            digit = solution(row, col);

            board(row, col) = digit;

            candidates = updateCandidates( ...
                candidates, row, col, digit);

            expected = buildCandidateMatrix(board);

            verifyEqual(testCase, candidates, expected);

        end

        verifyEqual(testCase, board, solution);
        verifyFalse(testCase, any(candidates(:)));

    end

end