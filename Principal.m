close all; clear all; clc;

n_sim = 10;

System_state = repmat("Safe",1,n_sim);
Simulation_duration = zeros(1,n_sim);
%MVL = repmat(struct(),1,n_sim);

% Saving each figure in a new folder
present_date = datetime;
date_name = [num2str(present_date.Hour),'h', num2str(present_date.Minute),'m ', num2str(present_date.Day),'d', num2str(present_date.Month),'m'];

foldername = ['Simulations ' date_name];
mkdir(foldername);

% If the running time is greater than the maxruntime, the iteration is
% stopped
maxruntime = hours(2);
starttime = datetime;

for i=1:n_sim

    [System_state(i), Simulation_duration(i), MVL(i)] = Scenario_simulation(i, foldername);

    % if datetime - starttime > maxruntime % The running time has exceeded
    % % the maximum time allowed 
    % % I cut the last elements from the arrays related to the
    % % non-simulated scenarios
          % System_state = System_state(1:i);
          % Simulation_duration = Simulation_duration(1:i);
          % MVL = MVL(1:i);
    %     break
    % end

end

% Saving the new variables
save([foldername '\MVLs.mat'], 'MVL')
save([foldername '\Simulation_duration.mat'], 'Simulation_duration')
save([foldername '\System_state.mat'], 'System_state')



%% Second simulations round
n_sim = 1000;

System_state = repmat("Safe",1,n_sim);
Simulation_duration = zeros(1,n_sim);
%MVL = repmat(struct(),1,n_sim);

% Saving each figure in a new folder
present_date = datetime;
date_name = [num2str(present_date.Hour),'h', num2str(present_date.Minute),'m ', num2str(present_date.Day),'d', num2str(present_date.Month),'m'];

foldername = ['Simulations ' date_name];
mkdir(foldername);

% If the running time is greater than the maxruntime, the iteration is
% stopped
maxruntime = hours(2);
starttime = datetime;

for i=1:n_sim

    [System_state(i), Simulation_duration(i), MVL(i)] = Scenario_simulation(i, foldername);

    if datetime - starttime > maxruntime % The running time has exceeded
    % the maximum time allowed 
    % I cut the last elements from the arrays related to the
    % non-simulated scenarios
          System_state = System_state(1:i);
          Simulation_duration = Simulation_duration(1:i);
          MVL = MVL(1:i);
        break
    end

end

% Saving the new variables
save([foldername '\MVLs.mat'], 'MVL')
save([foldername '\Simulation_duration.mat'], 'Simulation_duration')
save([foldername '\System_state.mat'], 'System_state')

