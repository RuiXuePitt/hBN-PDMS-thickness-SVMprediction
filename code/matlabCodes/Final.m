clc;
clear;

crop_size = 300; % the default crop size is 300*300 pixel^2
model_path = "C:/Users/Borod/Research/A. Matlab Programs/hBN project/programs3/"; 
%%%%%%%%%%%%% you should change this default path to "location + programs3 (file name)"

[file1,path] = uigetfile({'*.png';'*.jpg'},'File Selector');
image1 = [path, file1];
im1 = imread(image1);
imshow(im1);

disp('Select the background for calculating the contrast');
background = crop_func(im1, crop_size);
[w_b, h_b, c_b] = size(background); % width height color
background = reshape(background, [1, w_b*h_b, 3]);
RGB_back = round([sum(background(1,:,1)), sum(background(1,:,2)), sum(background(1,:,3))]/(w_b*h_b));

disp('Select the area of interest');
im2 = crop_func(im1, crop_size);

imshow(im2);

%%
for i = 1:3
    im2(:,:,i) = medfilt2(im2(:,:,i), [4,4]);
end % newly added medium filter to make data smoother

[w_i, h_i, c_i] = size(im2); % width height color
% generate the contrast list for im2
im2_con = im2;
im2_con = double(reshape(im2_con, [1, w_i*h_i, 3]));

% calculate RGB contrast
for i = 1:3
    im2_con(1,:,i) = (im2_con(1,:,i)-RGB_back(i))/RGB_back(i); %contrast
end

save("im2_con.mat", "im2_con");
py.svm_predict.svm_model(model_path);
load('DrawResult.mat');
DrawResult = reshape(DrawResult, [crop_size,crop_size,3]);
figure;
ax1 = subplot(1,2,1);
imshow(im2);
ax2 = subplot(1,2,2);
imshow(DrawResult);
