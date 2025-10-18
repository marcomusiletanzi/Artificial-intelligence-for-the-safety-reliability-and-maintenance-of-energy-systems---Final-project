% Step 0: Plot of the function (hint: Use meshgrid and surf commands)

clear all; close all; clc

load MVLs.mat % loading input and output
% load System_state.mat % loading output

n_sim = length(MVL); % number of simulations/simulated patterns

% % Setting system state to 1 if failed and 0 if safe
% for i=1:n_sim
%     if System_state=="Failed"
%         System_state(i) = 1;
%     else
%         System_state(i) = 0;
%     end
% end

% Setting failure time to 100 s and magnitude to 0 in case of no failure
for i=1:n_sim
    MVL(i).Failure_time(find(MVL(i).Failure_time=="Safe")) = "100";
    MVL(i).Magnitude(find(MVL(i).Magnitude=="None")) = "0";
end

% Changing failure times and magnitudes from string to double
failure_times = zeros(n_sim, length(MVL(1).Failure_time));
magnitudes = zeros(n_sim, length(MVL(1).Magnitude));

for i=1:n_sim
    failure_times(i,:) = str2double(MVL(i).Failure_time);
    magnitudes(i,:) = str2double(MVL(i).Magnitude);
end

% Extracting the output matrix
output = zeros(n_sim,2);

for i=1:n_sim
    output(i,:) = [MVL(i).Tf_final, MVL(i).Tc_out_final];
end

% Input and output matrices
input = [failure_times, magnitudes]; % n_sim x 6 inputs
% output = str2double(System_state');  % n_sim x 2

%% Step 1: create a set of n pattens from the function f. 
% n=n_train+n_test 

input_min = min(input); % Minimum inputs
input_max = max(input); % Maximum outputs

% DA CAMBIARE SE METTIAMO LE TEMPERATURE
output_min = min(output); 
output_max = max(output);

%% Step 2: Split Dataset in Training and Test, and Plot of the training patterns
n_train = round(n_sim*0.7);

data_train = [input(1:n_train,:), output(1:n_train,:)];        % 0.7*n_sim x 7
data_test = [input(n_train+1:end,:), output(n_train+1:end,:)]; % 0.7*n_sim x 7

%% Step 3: data normalization in [0,1]
% Create training sets
input_norm = (input(1:n_train,:)-input_min) ./ (input_max-input_min); 
output_norm = (output(1:n_train,:)-output_min) ./ (output_max-output_min); 

data_train_norm = [input_norm, output_norm]; % n_sim/2 x 7

%%  Step 4: Create a feed-forward backpropagation network (single hidden
% layer of 12 neurons) (hint: use newff and train commands)
N_hidden = 12;
net = feedforwardnet(N_hidden);

%% Step 5: The network is trained for 500 epochs
net.trainParam.epochs = 500; %quantity of times the weight are updated (number of iterations). Too many epochs create overfitting
trained_net = train(net, input_norm', output_norm');

%% Step 6:
% Build the test set
input_norm_test = (input(n_train+1:end,:)-input_min) ./ (input_max-input_min); 
output_norm_test = (output(n_train+1:end,:)-output_min) ./ (output_max-output_min); 

% The network output on the test set is computed (hint: use sim command)
output_ANN = sim(trained_net', input_norm_test')';

% provide a measure of the ANN error on the test set (remember to denormalize the output)
output_ANN_denorm = output_ANN'.*(output_max-output_min) + output_min;

%Compute Mean Square Error
mse = mean((output((n_train+1):end,:) - output_ANN_denorm).^2);
disp(['Mean Squared Error (MSE): ', num2str(mse)]);

% %% Step 7: Plot the results in the denormalized domain
% figure
% plot3(X_values(n_train+1:end),Y_values(n_train+1:end),Z_values(n_train+1:end),'o')
% axis([-2*pi 2*pi -2*pi 2*pi -2 2])
% hold on
% plot3(X_values(n_train+1:end),Y_values(n_train+1:end), output_ANN_denorm,'r*')
% grid on


%% Questions
% What is the minimum number of training patterns necessary to obtain a satisfactory ANN?

% How to set the optimal number of hidden layer neurons?

%% Verification of results
n_test = 10;

% Fuel temperature
figure()
plot(output_ANN_denorm(end-n_test:end,1),color='r', Marker='*')
hold on
plot(output(end-n_test:end,1),color='r', Marker='o')

% Outlet coolant temperature
figure()
plot(output_ANN_denorm(end-n_test:end,2),color='b', Marker='*')
hold on
plot(output(end-n_test:end,2),color='b', Marker='o')

