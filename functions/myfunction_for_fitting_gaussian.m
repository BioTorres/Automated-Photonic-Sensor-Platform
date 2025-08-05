function y=myfunction_for_fitting_gaussian(beta,x)

y=beta(4)+beta(1)*exp(-((x-beta(3))./beta(2)).^2);   % gaussian
