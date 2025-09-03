clc;
clear;

crop_size = 80;  % size of croption
sample_num = 300; % number of random sample points
image_num = 1; % number of training image

label = 0;
test_case = [];

AreaType = 0;
for i = 1:image_num
    [file1,path] = uigetfile({'*.png';'*.jpg'},'File Selector');
    image1 = [path, file1];
    im1 = imread(image1);

    while true      
        
        imshow(im1);
        AreaType = input('Plz enter [background:0, 10nm-20nm:1, 20nm-30nm:2, 30nm-40nm:3, bulk:4, exit:10]:');
        % thicker than 40nm is the bulk, smaller than 10nm is the
        % background (for now)

        if AreaType == 10
            break
        else
            label = label + 1;
            if AreaType == 0
                disp(['Plz select a Back Area ' num2str(label) ' for Pic_' num2str(i)]);
                sample_z = generator_func(im1, i, label, 'background', crop_size, sample_num);
            elseif AreaType == 1
                disp(['Plz select a 10-20nm Area ' num2str(label) ' for Pic_' num2str(i)]);
                sample_z = generator_func(im1, i, label, '10nm-20nm', crop_size, sample_num);
            elseif AreaType == 2
                disp(['Plz select a 20-30nm Area ' num2str(label) ' for Pic_' num2str(i)]);
                sample_z = generator_func(im1, i, label, '20nm-30nm', crop_size, sample_num);
            elseif AreaType == 3
                disp(['Plz select a 30-40nm Area ' num2str(label) ' for Pic_' num2str(i)]);
                sample_z = generator_func(im1, i, label, '30nm-40nm', crop_size, sample_num);
            elseif AreaType == 4
                disp(['Plz select a bulk Area ' num2str(label) ' for Pic_' num2str(i)]);
                sample_z = generator_func(im1, i, label, 'bulk', crop_size, sample_num);
            end
        end
        test_case = [test_case, transpose(sample_z)];
    end

end

%%
%Draw the raw data
Pic_num = max(test_case(4,:));

%find if there are any channel in any pixel is 0

error_list = ["R channel"; "G channel"; "B channel"];

for i = 1:Pic_num
    Pic_case = test_case(:, test_case(4, :) == i);
    for j = 1:3
        if length(nonzeros(Pic_case(j, :))) ~= length(Pic_case(j, :))
            disp(["There are 0s in Pic" num2str(i), error_list(j), "0#: ", length(Pic_case(j, :)) - length(nonzeros(Pic_case(j, :)))])

            Pic_back = Pic_case(:, Pic_case(4,:)==i & Pic_case(5,:)==0);
            average_back = round(sum(Pic_back(j, :))/length(Pic_back(j, :))); %if there is 0, replace 0 by average background
            test_list = Pic_case(j, :);
            test_list(test_list==0) = average_back;
            Pic_case(j, :) = test_list;
        end
    end
    test_case(:, test_case(4, :) == i) = Pic_case;
end

% seperate the test_case by thickness and pictures
for i = 1:Pic_num
    eval(['back_list',num2str(i),'=','test_case(:, test_case(4,:)==i & test_case(5,:)==0)',';']);
    eval(['hBN_list',num2str(i),'=','test_case(:, test_case(4,:)==i & test_case(5,:)~=0)',';']);
end

%%
% the pictures can have different background light intensity,
% so calculate the Contrast seperately

% and combine all these contrast
AllBackCon = [];
AllhBNCon = [];

for i = 1:Pic_num
    x1 = eval(strcat('back_list',num2str(i)));  % the background
    x2 = eval(strcat('hBN_list',num2str(i)));   % the hBN area

    back_R = sum(x1(1,:))/length(x1(1,:));
    back_G = sum(x1(2,:))/length(x1(1,:));
    back_B = sum(x1(3,:))/length(x1(1,:));
    
    con_1 = con_func(x1, back_R, back_G, back_B);
    con_2 = con_func(x2, back_R, back_G, back_B);

    AllBackCon = [AllBackCon, con_1];
    AllhBNCon = [AllhBNCon, con_2];
end


AllCon = [AllBackCon, AllhBNCon];
% % regularization
% for i = 1:3
%     AllCon(i,:) = (AllCon(i,:) - min(AllCon(i,:)))/(max(AllCon(i,:)) - min(AllCon(i,:)));
% end
% seperate and plot
ConBack = AllCon(:, AllCon(5,:)==0);
Con1020 = AllCon(:, AllCon(5,:)==1);
Con2030 = AllCon(:, AllCon(5,:)==2);
Con3040 = AllCon(:, AllCon(5,:)==3);
ConBulk = AllCon(:, AllCon(5,:)==4);

save("Contrast2.mat", "AllCon");
save("test_case.mat", "test_case");

scatter3(ConBack(1,:), ConBack(2,:), ConBack(3,:), 'black');
hold on;
scatter3(Con1020(1,:), Con1020(2,:), Con1020(3,:), 'green');
hold on;
scatter3(Con2030(1,:), Con2030(2,:), Con2030(3,:), 'blue');
hold on;
scatter3(Con3040(1,:), Con3040(2,:), Con3040(3,:), 'yellow');
hold on;
scatter3(ConBulk(1,:), ConBulk(2,:), ConBulk(3,:), 'red');

% function
function contrast_list = con_func(xn, back_R, back_G, back_B)
xn(1,:) = (xn(1,:)-back_R)/back_R;
xn(2,:) = (xn(2,:)-back_G)/back_G;
xn(3,:) = (xn(3,:)-back_B)/back_B;
contrast_list = xn;
end
