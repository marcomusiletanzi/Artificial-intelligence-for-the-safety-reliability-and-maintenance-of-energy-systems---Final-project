function[system_state] = Check_system_state(data_to_check)

    Tf = data_to_check(:,1);
    Tc_out = data_to_check(:,2);

    % Checking the system state after the simulation
    system_state = "Safe";
    
    Tf_threshold = 1500; % °C
    flag_fail_Tf = ismember(1, Tf > Tf_threshold); % 1 if Tf > threshold, 0 if not
    
    Tc_out_threshold = 750; % °C
    flag_fail_Tc_out = ismember(1, Tc_out > Tc_out_threshold); % 1 if Tc_out > threshold, 0 if not
    
    if flag_fail_Tf == true || flag_fail_Tc_out == true
        
        system_state = "Failed";
    
    end

end