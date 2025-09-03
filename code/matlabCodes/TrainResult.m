clc;
clear;

penalty_term = 1;
gamma = 5;
train_size = 0.7;
test_size = 0.3;
path = "C:/Users/Borod/Research/A. Matlab Programs/hBN project/programs3/";
%%%%%%%%%%%%% you should change this default path to "location + programs3 (file name)"

py.svm_train.TrainSVM(path, penalty_term, gamma, train_size, test_size);
load("Score.mat");
disp(["TestScore = ", TestScore(1), "TrainScore = ", TrainScore(1)]);
%%
load('SVM_results.mat');

scatter3(Rs(:),Gs(:),Bs(:), 2,  'filled', 'MarkerFaceAlpha',0.5, 'CData',grid_hat(:))
hold on;
scatter3(RGB_data(:, 1), RGB_data(:, 2), RGB_data(:, 3), 20, 'filled', 'MarkerEdgeColor',[0 0 0], 'CData',label_data)

color1 = [0 0 0];
color2 = [0, 255, 0];
color3 = [0 0 255];
color4 = [255 255 0];
color5 = [255 0 0];
cmap = [color1/256; color2/256; color3/256; color4/256; color5/256];
colormap(cmap);

xlabel('Red');
ylabel('Green');
zlabel('Blue');
title('{\bf Thickness Regions}');