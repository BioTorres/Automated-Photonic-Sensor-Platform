function [res_position,beta]=spectrum_fitting_function(lambda,power,beta0,shape,fitting_function,show_figure,isNor)

%shape: max or min
%fitting_function: always gaussian
%lambda: range of wavelengths for the fitting
%power: range of spectrum for the fitting

%beta0_initial=[beta0_1, BW_fitting(end)-BW_fitting(1), (BW_fitting(1)+BW_fitting(end))/2, 
% (min(spectrum_fitted(:,2))+max(spectrum_fitted(:,2)))/2/abs(max(spectrum_fitted(:,2))-min(spectrum_fitted(:,2)))];

%beta0_1: max:1 min:-1
%beta0_2: lambda(end)-lambda(1)
%beta0_3: (lambda(end)+lambda(1))/2
%beta0_4: (min(spectrum)+max(spectrum))/2/abs(max(spectrum)-min(spectrum))
% maximum_power=max(power);
% power=power/maximum_power;
% We normalize the amplitude of the feature, mantaining the sign
norm_power=abs(max(power)-min(power));
power=power/norm_power;
% if shape=='maximum'
%     norm_power=abs(max(power));
%     power=power/norm_power;
% elseif shape=='minimum'
%     norm_power=abs(min(power));
%     power=power/norm_power;
% end

% Fitting using Nonlinear least-squares regression
%options=statset('MaxIter',200);

lambda_aux=lambda(1):1e-4:lambda(end);
if strcmp(fitting_function, 'gaussian')
    [beta,R,J,COVB,MSE] = nlinfit(lambda,power,@myfunction_for_fitting_gaussian,beta0);
    fit=myfunction_for_fitting_gaussian(beta,lambda_aux);
elseif strcmp(fitting_function, 'gaussian+gaussian')
    [beta,R,J,COVB,MSE] = nlinfit(lambda,power,@myfunction_for_fitting_gaussian_gaussian,beta0);
    fit=myfunction_for_fitting_gaussian_gaussian(beta,lambda_aux);
elseif strcmp(fitting_function, 'lorentzian')
    [beta,R,J,COVB,MSE] = nlinfit(lambda,power,@myfunction_for_fitting_lorentzian,beta0);
    fit=myfunction_for_fitting_lorentzian(beta,lambda_aux);
elseif strcmp(fitting_function, 'lorentzian+gaussian')
    [beta,R,J,COVB,MSE] = nlinfit(lambda,power,@myfunction_for_fitting_lorentzian_gaussian,beta0);
    fit=myfunction_for_fitting_lorentzian_gaussian(beta,lambda_aux);
elseif strcmp(fitting_function, 'sine')
    [beta,R,J,COVB,MSE] = nlinfit(lambda,power,@myfunction_for_fitting_sine,beta0);
    fit=myfunction_for_fitting_sine(beta,lambda_aux);
elseif strcmp(fitting_function, 'sine in freq')
    [beta,R,J,COVB,MSE] = nlinfit(lambda,power,@myfunction_for_fitting_sine_freq,beta0);
    fit=myfunction_for_fitting_sine_freq(beta,lambda_aux);
end
%beta

% fit=fit*maximum_power;
fit=fit*norm_power;
if shape== 1
    pos=find(fit==max(fit));
elseif shape== 0
    pos=find(fit==min(fit));
end
max_min_power_fit=fit(pos(1));
max_min_lambda_fit=lambda_aux(pos(1));
res_position=max_min_lambda_fit;

if show_figure==1
color = [1 0 0];
%     subplot(2,2,2), hold on, grid
    title('fitting position')
%     plot(lambda,maximum_power*power,'o','Color',0.5*color)
    plot(lambda,norm_power*power,'o','Color',0.5*color)
    v=axis;
    %plot(max_min_lambda_fit*[1 1],[v(3) v(4)],'-.','Color',color,'LineWidth',3)
    xline(res_position,'-.r',['Peak: ',num2str(res_position), ' nm'],'LineWidth',2)
    plot(lambda_aux,fit,'--','Color',color,'LineWidth',2)
%     plot(maximum_lambda_fit,maximum_power_fit,'b*')
    %text(max_min_lambda_fit,max_min_power_fit,{['position = ' num2str(max_min_lambda_fit)]}, 'FontSize',12, 'VerticalAlignment','top');

%     pause
%     close
if isNor == true
    ylabel('Reflectivity')
    ytickformat('percentage')
else
    ylabel('Intensity (Digital counts)')
end
xlabel('Wavelengths (nm)')
grid on
end









