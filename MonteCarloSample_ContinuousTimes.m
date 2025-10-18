function [t_failures, MVL] = MonteCarloSample_ContinuousTimes(lambda_t, lambda_mag, magnitudes, components_id, t_interval, t_f)
    
    % n = # of components, m = # of magnitudes of failure
    % lambda_t = 1xn
    % lambda_mag = mxn
    % magnitudes = mxn
    
    [m, n] = size(lambda_mag);
    
    MVL = struct( ...
        'Component', components_id, ...
        'Failure_time', repmat("Safe", 1,n), ...
        'Magnitude', repmat("None", 1,n), ...
        'Tf_max', 0, ...
        'Tc_out_max', 0, ...
        'Color', ["blue", "magenta", "green"], ...
        'Marker', ["*", "o", "square"]);
    

    t_failures = [];
    cum_mag = zeros(m,n);
    mag_index = zeros(1,n);


    % MonteCarlo failure sample
    for comp_i = 1:n
        
        t = -log(1-rand)/lambda_t(comp_i); % s
        
        if t < t_f % Excluding failure times greater than the mission time
            
            % % Discretization of the failure time
            % t = floor(t/t_interval) * t_interval;

            % Assigning the failure time to its corresponding component
            MVL.Failure_time(comp_i) = t;
            t_failures = [t_failures, t];

            cum_mag(:,comp_i) = cumsum(lambda_mag(:,comp_i));
            mag_index(comp_i) = find(cum_mag(:,comp_i) > rand, 1,'first');
            
            % magnitude of failure of each component
            MVL.Magnitude(comp_i) = magnitudes(mag_index(comp_i), comp_i);
            
        end

    end
    
    % If more than 1 failure occurs, I need to sort the failing components
    % and time orders
    if length(t_failures) > 1
        % Ordering the failures in ascending time order
        t_failures = sort(t_failures);
        
    end

end