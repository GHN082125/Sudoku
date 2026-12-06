function checkCodeQuality()
%CHECKCODEQUALITY Analyse all MATLAB source files in the project.
%
%   Reports MATLAB Code Analyzer issues grouped by file and
%   provides a summary of the overall code quality.

    % Locate the project root
    projectRoot = fileparts(fileparts(mfilename('fullpath')));

    % Collect all MATLAB files recursively
    files = dir(fullfile(projectRoot, '**', '*.m'));

    % Initialise report counters
    totalFiles = numel(files);
    totalIssues = 0;
    affectedFiles = 0;

    fprintf('\nMATLAB Code Quality Report\n');
    fprintf('========================================\n');

    % Analyse each MATLAB file
    for i = 1:totalFiles

        filePath = fullfile(files(i).folder, files(i).name);

        issues = checkcode(filePath, '-id');

        % Skip files without reported issues
        if isempty(issues)
            continue;
        end

        affectedFiles = affectedFiles + 1;
        totalIssues = totalIssues + numel(issues);

        % Display the relative file path
        relativePath = filePath(numel(projectRoot) + 2:end);

        fprintf('\n%s\n', relativePath);

        % Display individual issues
        for j = 1:numel(issues)

            fprintf('  Line %d [%s] %s\n', ...
                issues(j).line, ...
                issues(j).id, ...
                issues(j).message);

        end

    end

    % Display the final report
    fprintf('\n========================================\n');
    fprintf('Files analysed: %d\n', totalFiles);
    fprintf('Files with issues: %d\n', affectedFiles);
    fprintf('Total issues: %d\n', totalIssues);

    if totalIssues == 0

        fprintf('\nAll files passed code analysis.\n');

    else

        fprintf('\nReview the reported issues.\n');

    end

end