function[xData, yData] = get_XYdata_from_ANN_plot(fig_name)

    % xData and yData are mx3 arrays, where m is the number of epochs and
    % the 3 columns are test, validation and train mean squared error
    % values

    % Load the figure
    hFig = openfig(fig_name);
    
    % Find all line objects in the figure
    hLines = findobj(hFig, 'Type', 'Line');
    
    % Initialize cell arrays to store data
    xData = cell(length(hLines), 1);
    yData = cell(length(hLines), 1);
    
    % Loop through all lines and extract X and Y data
    for i = 1:length(hLines)
        xData{i} = get(hLines(i), 'XData');
        yData{i} = get(hLines(i), 'YData');
    end

    xData = cell2mat(xData(4:6));
    yData = cell2mat(yData(4:6));

end
