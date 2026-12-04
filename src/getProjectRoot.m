function projectRoot = getProjectRoot()
%GETPROJECTROOT Return the absolute path to the project root directory.

    % Locate the source directory
    sourceDirectory = fileparts(mfilename('fullpath'));

    % Locate the project root directory
    projectRoot = fileparts(sourceDirectory);

end