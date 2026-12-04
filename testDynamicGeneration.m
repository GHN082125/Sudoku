function tests = testDynamicGeneration
%TESTDYNAMICGENERATION Verify dynamic puzzle generation.

    tests = functiontests(localfunctions);

end


function testLevelDifficulty(testCase)

    difficulties = {'Easy', 'Medium', 'Hard', 'Extreme'};

    for level = 1:20

        expected = difficulties{ceil(level / 5)};

        verifyEqual(testCase, ...
            getLevelDifficulty(level), expected);

    end

end


function testRandomizedPuzzle(testCase)

    previousState = rng;
    cleanup = onCleanup(@() rng(previousState));

    rng(82125, 'twister');

    [puzzle, solution] = loadPuzzle(1);

    [newPuzzle, newSolution] = ...
        randomizePuzzle(puzzle, solution);

    verifyTrue(testCase, isValidBoard(newPuzzle));

    verifyTrue(testCase, isValidBoard(newSolution));

    verifyEqual(testCase, nnz(newPuzzle), nnz(puzzle));

    verifyEqual(testCase, countSolutions(newPuzzle), 1);

    verifyEqual(testCase, ...
        solveSudoku(newPuzzle), newSolution);

end


function testFallbackGeneration(testCase)

    previousState = rng;
    cleanup = onCleanup(@() rng(previousState));

    rng(82125, 'twister');

    for level = [1, 6, 11, 16]

        [puzzle, solution, difficulty, source] = ...
            generateLevel(level, 0);

        verifyTrue(testCase, ...
            any(strcmp(source, {'Randomized', 'Campaign'})));

        verifyEqual(testCase, ...
            difficulty, getLevelDifficulty(level));

        verifyEqual(testCase, ...
            evaluateDifficulty(puzzle), difficulty);

        verifyEqual(testCase, ...
            solveSudoku(puzzle), solution);

        verifyFalse(testCase, isCyclicBoard(solution));

    end

end


function testFreshGeneration(testCase)

    previousState = rng;
    cleanup = onCleanup(@() rng(previousState));

    rng(82125, 'twister');

    [puzzle, solution, difficulty, source] = ...
        generateLevel(1, 3);

    validSources = {'Generated', 'Randomized', 'Campaign'};

    verifyTrue(testCase, ...
        any(strcmp(source, validSources)));

    verifyEqual(testCase, difficulty, 'Easy');

    verifyEqual(testCase, countSolutions(puzzle), 1);

    verifyEqual(testCase, ...
        evaluateDifficulty(puzzle), difficulty);

    verifyEqual(testCase, ...
        solveSudoku(puzzle), solution);

end


function testReproducibility(testCase)

    previousState = rng;
    cleanup = onCleanup(@() rng(previousState));

    [puzzle, solution] = loadPuzzle(1);

    rng(82125, 'twister');

    [puzzleA, solutionA] = ...
        randomizePuzzle(puzzle, solution);

    rng(82125, 'twister');

    [puzzleB, solutionB] = ...
        randomizePuzzle(puzzle, solution);

    verifyEqual(testCase, puzzleA, puzzleB);

    verifyEqual(testCase, solutionA, solutionB);

end