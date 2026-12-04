function results = runTests()
%RUNTESTS Run the complete Sudoku automated test suite.

    % Locate the project root directory
    projectRoot = fileparts(mfilename('fullpath'));

    % Configure project directories
    sourceFolder = fullfile(projectRoot, 'src');
    testFolder = fullfile(projectRoot, 'tests');

    % Add source directories to the MATLAB search path
    addpath(genpath(sourceFolder));

    % Discover all available tests
    suite = testsuite(testFolder, ...
        'IncludeSubfolders', true);

    % Ensure that tests were discovered
    if isempty(suite)

        error('Sudoku:NoTestsFound', ...
            'No automated tests were found.');

    end

    % Execute the test suite
    results = run(suite);

    % Display detailed results
    disp(table(results));

    % Display the test summary
    fprintf('\nTest Summary\n');
    fprintf('Total:      %d\n', numel(results));
    fprintf('Passed:     %d\n', sum([results.Passed]));
    fprintf('Failed:     %d\n', sum([results.Failed]));
    fprintf('Incomplete: %d\n', sum([results.Incomplete]));

    % Ensure that all tests passed
    assertSuccess(results);

end