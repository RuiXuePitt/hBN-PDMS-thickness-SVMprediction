function sample_z = generator_func(im1, Pic, label, thickness, crop_size, sample_num)

if strcmp(thickness, 'background')
    flag = 0;
elseif strcmp(thickness, '10nm-20nm')
    flag = 1;
elseif strcmp(thickness, '20nm-30nm')
    flag = 2;
elseif strcmp(thickness, '30nm-40nm')
    flag = 3;
elseif strcmp(thickness, 'bulk')
    flag = 4;
end

% crop the image and find the width and height of the cropped image
[x,y] = ginput(1); % return the click position
rect = drawrectangle('Position',[x,y,crop_size, crop_size],'Rotatable',false); % position [x, y, y_length, x_length]
pos = customWait(rect);
mask = uint8(createMask(rect));

im1 = im1+1; % +1 for reshaping, later will -1
HOI = im1.*mask; % crop
row_list = [];
kx = 0;
for row = 1:length(im1(:,1,1))  % just use the R channel is enough to find width and height of the cropped image
    if isempty(nonzeros(HOI(row,:,1))) ~= 1
        kx = kx + 1;
        row_list(kx) = length(nonzeros(HOI(row,:,1)));
    end
end
width = max(row_list);

col_list = [];
ky = 0;
for col = 1:length(im1(1,:,1))  % just use the R channel is enough to find width and height
    if isempty(nonzeros(HOI(:,col,1))) ~= 1
        ky = ky + 1;
        col_list(ky) = length(nonzeros(HOI(:,col,1)));
    end
end
height = max(col_list);

crop = reshape(nonzeros(im1.*mask), [height, width, 3]);
crop = crop-1; % +1 for reshaping, now -1
% imshow(crop);

% get 10 random points from the crop image
sample_x = round(rand(1,sample_num)*height);         % generate random x position
sample_y = round(rand(1,sample_num)*width);          % generate random y position
sample_z = zeros(sample_num, 5);                     % generate zero matrix to hold random samples
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% flag_x = 0;
for i = 1:length(sample_x)
    if sample_x(i) == 0
        while sample_x(i) == 0
            sample_x(i) = round(rand(1,1)*height);   % in MATLAB, positions are nonzero
%             flag_x = flag_x + 1;
        end
    end
end

% flag_y = 0;
for i = 1:length(sample_x)
    if sample_y(i) == 0
        while sample_y(i) == 0
            sample_y(i) = round(rand(1,1)*width);    % in MATLAB, positions are nonzero
%             flag_y = flag_y + 1;
        end
    end
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
for i = 1:length(sample_x)
    sample_z(i, 1:3) = crop(sample_x(i), sample_y(i), :);
    sample_z(i, 4) = Pic;
    sample_z(i, 5) = flag;
end

imwrite(crop,['set_' num2str(label) '_' thickness '.png'])

end