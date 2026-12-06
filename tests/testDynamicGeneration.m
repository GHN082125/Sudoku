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

    % Preserve the original random number generator state
    previousState = rng;
    cleanup = onCleanup(@() rng(previousState));

    % Use a seed that produced a fresh puzzle in the benchmark
    rng(622963037, 'twister');

    [puzzle, solution, difficulty, source] = ...
        generateLevel(1, 3);

    % Verify that fresh generation was successful
    verifyEqual(testCase, source, 'Generated');

    % Verify the requested difficulty
    verifyEqual(testCase, difficulty, 'Easy');

    % Verify board validity
    verifyTrue(testCase, isValidBoard(puzzle));

    verifyTrue(testCase, isValidBoard(solution));

    % Verify solution uniqueness
    verifyEqual(testCase, countSolutions(puzzle), 1);

    % Verify difficulty classification
    verifyEqual(testCase, ...
        evaluateDifficulty(puzzle), difficulty);

    % Verify the generated solution
    verifyEqual(testCase, ...
        solveSudoku(puzzle), solution);

    % Reject cyclic solutions
    verifyFalse(testCase, isCyclicBoard(solution));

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