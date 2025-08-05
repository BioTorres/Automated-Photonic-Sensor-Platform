function [filtered_y]=filter_spectrum_ripple(x,y,band_freqs,plot_FFT)

if nargin<=3
  plot_FFT=0;
end

x=x(:);
y=y(:);

if length(band_freqs)==1 % FFT freqs to remove
    band_freqs=[band_freqs 0.5];
end
%band_freqs=[0.15 0.25];     % FFT freqs to remove
ramp=15; % number of FFT samples for the transition of the band

FFT_in_freq=0;  % to make the FFT in frequency
%plot_FFT=0; % to plot the obtained FFT

n_points=length(x);

% I calculate the FFT of the measured spectrum, where we'll find 2
% significant peaks at each side of the low frequency components 
% xx=x;
% x_aux=x(2:end-1);
% y_aux=y(2:end-1);
% pos=find(y_aux>0);
% y=[y(1) y_aux(pos) y(end)];
% x=[x(1) x_aux(pos) x(end)];
% y=interp1(x,y,xx,'linear');

% to work with the spectrum in frequency
if FFT_in_freq
    x_freq=linspace(1/x(end),1/x(1),length(x));
    y_freq=interp1(1./x,y,x_freq,'linear');
    x=x_freq;
    y=y_freq;
end

y_spec=fftshift(fft(y));
x_spec=(-length(y_spec)/2:length(y_spec)/2-1)/length(y_spec);

if plot_FFT
%     figure, hold on
    plot(x_spec,abs(y_spec),'r')
end

% I determine the vector of the filter
pos_band_positive=find(x_spec>=band_freqs(1) & x_spec<=band_freqs(2));
pos_band_negative=find(x_spec>=-band_freqs(2) & x_spec<=-band_freqs(1));
if band_freqs(end)==0.5
    pos_ramp=[pos_band_negative(end):pos_band_negative(end)+5 pos_band_positive(1)-5:pos_band_positive(1)];
else
    pos_ramp=[pos_band_negative(1)-5:pos_band_negative(1) pos_band_negative(end):pos_band_negative(end)+5 pos_band_positive(1)-5:pos_band_positive(1) pos_band_positive(end):pos_band_positive(end)+5];
end
x_filter_aux=x_spec;
y_filter_aux=ones(1,n_points);
y_filter_aux(pos_band_positive)=0;
y_filter_aux(pos_band_negative)=0;
x_filter_aux(pos_ramp)=[];
y_filter_aux(pos_ramp)=[];
y_filter_vector=interp1(x_filter_aux,y_filter_aux,x_spec,'spline');
y_spec2=y_spec.*y_filter_vector';

if plot_FFT
    hold on, plot(x_spec,abs(y_spec2),'b')
end
% pause
%filtered_y=abs(ifft(fftshift(y_spec2)));
filtered_y=ifft(fftshift(y_spec2));

% to work with the spectrum in frequency
if FFT_in_freq
    filtered_y=interp1(1./x_freq,filtered_y,xx,'linear');
end

% figure, hold on
% plot(x,y,'r')
% plot(x,filtered_y,'b')
% figure, hold on
% plot(x,10*log10(y),'r')
% plot(x,10*log10(filtered_y),'b')



