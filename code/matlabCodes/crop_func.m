function crop = crop_func(im1, crop_size)

% click, then double click to get a mask
[x,y] = ginput(1);
rect = drawrectangle('Position',[x,y,crop_size, crop_size],'Rotatable',false); % position [x, y, y_length, x_length]
pos = customWait(rect);
mask = uint8(createMask(rect));

% find the height and width of HOI
im1 = im1+1; % +1 to make HOI nonzero
HOI = im1.*mask;
row_list = [];
kx = 0;
for row = 1:length(im1(:,1,1))  % just use the R channel is enough to find width and height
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
% get the croped HOI and save
crop = reshape(nonzeros(im1.*mask), [height, width, 3]);
crop = crop-1;

end