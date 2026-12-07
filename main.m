clc; clear;

fBW = 8e9;
fc = 79.6e9;
c = 3e8;
theta_b = 60;
fs = 50e6;
T = 48e-6;

N = round(fs*T);
wc = 2*pi*fc;
gamma = 2*pi*fBW/T;
t = ((0:N-1)-(N-1)/2)/fs;

xp = -0.2:1.6e-3:0.2;
yp = xp;

Mx = numel(xp);
My = numel(yp);
M = Mx*My;

folder = 'Imaging_raw_data/';

fid = fopen([folder 'SiemensStencil_Measurement_1.ch0'],'rb');
data = fread(fid,'double');
fclose(fid);

fid = fopen([folder 'Bkg_SiemensStencil_Measurement_1.ch0'],'rb');
bkg = fread(fid,'double');
fclose(fid);

data = reshape(data,N,M) - bkg;

del_lt = 0.191;
data = data .* exp(-2i*del_lt/c*(wc+gamma*t.'));

F1 = permute(reshape(data,N,Mx,My),[2 3 1]);
clear data bkg

F1 = flip(F1,2);
F1(:,1:2:end,:) = flip(F1(:,1:2:end,:),1);

Kr = 2*(wc-gamma*t)/c;
k_limit = 2*wc/c*sind(theta_b/2);

kx = pi/max(xp)*(-(Mx-1)/2:(Mx-1)/2);
ky = pi/max(yp)*(-(My-1)/2:(My-1)/2);

ix = abs(kx)<=k_limit;
iy = abs(ky)<=k_limit;

kx = kx(ix);
ky = ky(iy);

Mxn = numel(kx);
Myn = numel(ky);

tic

F2 = fty(ftx(F1));
clear F1

F2 = F2(ix,iy,:);

fhat = zeros(Mxn,Myn,N,'like',F2);

for i = 1:Mxn
    for j = 1:Myn
        kz = sqrt(Kr.^2-kx(i)^2-ky(j)^2);
        fhat(i,j,:) = interp1(kz,squeeze(F2(i,j,:)), ...
                              Kr,'linear',0);
    end
end

clear F2

f = fft(fhat,[],3);
f = f(:,:,20);
clear fhat

pad = floor((2^nextpow2(Mxn)-Mxn)/2);
f = padarray(f,[pad pad],0,'both');
f = abs(ifty(iftx(f)));

fprintf('Computation time: %.2f seconds\n',toc);

[nx,ny] = size(f);

dx = pi/max(kx);
dy = pi/max(ky);

[X,Y] = ndgrid(dx*(-(nx-1)/2:(nx-1)/2), ...
              dy*(-(ny-1)/2:(ny-1)/2));

figure(1); clf
surf(X*100,Y*100,f/max(f(:)));

shading interp
axis equal tight
view(0,90)
colormap gray
colorbar

xlabel('X (cm)')
ylabel('Y (cm)')

xlim([-15 15])
ylim([-15 15])
clim([0 0.9])

set(gca,'FontSize',20,'FontName','Arial', ...
        'GridAlpha',1,'GridLineStyle','--');

set(gcf,'Position',[550 50 800 800],'Color','w');