% processing parameters
reagents={};
% reagents={0,'PBS1X';26,'HA/P 1ug/ml';41,'PBS1X';56,'HA/P 5ug/ml';71,'PBS1X';86,'HA/P 10ug/ml';101,'PBS1X';116,'air';};
% reagents={0,'HA/P 1ug/ml';15,'PBS1X';30,'HA/P 5ug/ml';45,'PBS1X';60,'HA/P 10ug/ml';75,'PBS1X';90,'air';};
%reagents={0,'PBS1X';15,'BSA';45,'PBS1X'};
% reagents={0,'DIW';10,'EtOH10%';20,'DIW'};
%BW_signal=[500,850]; %[550,850];
BW_fitting=[-30,30];
windowing='no window';
shape='maximum';    % maximum or minimum
fitting_function='gaussian';
show_each_step=1;   % 0 or 1
FFT_filtering_BW=[0.02 0.1];    % rejected band
maximum_shift=10;  % this parameter controls when the program exits from the automatic mode
convert_to_linear=0;
convert_to_log=0;
invert_data=0;
absolute_value=0;
n_multiplex=1;

initial_folder=cd;

filename_prefixes={};
filename_folders={};
n_files_folders=[];
file_index_init_folder=[];

ind_folder=1;
while 1     % I will enable the option of sequentially loading the trackings from different consecutive folders
    disp('Select the first file of the set to be processed')
    [FILENAME, PATHNAME, FILTERINDEX] = uigetfile('*.*','Select the first file of the set to be processed','Multiselect','off');

    if FILENAME==0
        break
    else
        filename_folders{ind_folder}=PATHNAME;
        cd(PATHNAME);
        
        % I show a menu to configure the loading of the spectrum in the files (the idea is making something generic for laser and spectrometer sweeps)
        % In order to determine the prefix, I consider that the sequence number is at the end of the file name (before the file extension)
        numbers_in_string=regexp(FILENAME,'\d*','Match');
        pos=strfind(FILENAME,numbers_in_string{end});
        filename_prefix=FILENAME(1:pos(1)-1);
        filename_prefixes{ind_folder}=filename_prefix;
        [~,~,filename_extension]=fileparts(FILENAME);
        
        files_to_be_processed=dir([filename_prefix '*' filename_extension]);
        n_files_folders(ind_folder)=size(files_to_be_processed,1);
        file_index_init_folder(ind_folder)=find(strcmp({files_to_be_processed.name}, FILENAME)==1);
        if ind_folder==1
            time_file_vector1=datevec(files_to_be_processed(1).date);
            time_file1=time_file_vector1(4)*3600+time_file_vector1(5)*60+time_file_vector1(6);
            time_file_vector2=datevec(files_to_be_processed(2).date);
            time_file2=time_file_vector2(4)*3600+time_file_vector2(5)*60+time_file_vector2(6);
            files_time_difference=time_file2-time_file1;    % hago esta comprobación para ver si todos los archivos tienen la misma fecha, lo que da problema al representar (puede pasar al renombrar todos los archivos de una carpeta)
        end
    
        cd(initial_folder);
        ind_folder=ind_folder+1;
    end
end
n_folders=length(n_files_folders);

% To configure the tracking, I will work with the files from the first folder
cd(filename_folders{1});
filename_prefix=filename_prefixes{1}
files_to_be_processed=dir([filename_prefix '*' filename_extension]);

% This simpler block allows importing data from a laser sweep
file_info=importdata(files_to_be_processed(file_index_init_folder(1)).name)
try   % if the file hasn't text, it will provide an error
    spectrum_file=file_info.data;   % in this way, we can ignore the text on the file
catch
    spectrum_file=file_info;
end

% If the loading provides a single column, it's because it's from the spectrometer --> I make the adequate loading
if size(spectrum_file,2)==1
    fileID = fopen(files_to_be_processed(file_index_init_folder(1)).name);
    DATA=textscan(fileID,'%s %s');   % it provides 2 columns corresponding to the wavelength and the value (as well as the headers if present)
    fclose(fileID);
    header_end=find(strcmp([DATA{1}],'Data<<<<<')>0);   % only in spectrometer's files
    lambda=DATA{1}(header_end+1:end);
    values=DATA{2}(header_end+1:end);
    lambda=strrep(lambda,',','.');   % only for spectrometer's files
    values=strrep(values,',','.');   % only for spectrometer's files
    lambda=cellfun(@str2num, lambda);
    values=cellfun(@str2num, values);
    spectrum_file=[lambda values];
end
cd(initial_folder);

[unique_values,pos]=unique(spectrum_file(:,1));
spectrum_file=spectrum_file(pos,:);
% the last 2 points of the spectrum are not valid (NaN and -Inf values)
pos=find(~isnan(spectrum_file(:,2)));
spectrum_file=spectrum_file(pos,:);
pos=find(abs(spectrum_file(:,2))~=Inf);
spectrum_file=spectrum_file(pos,:);
% I only should remove zeros if I'm going to convert to log scale
% pos=find(spectrum_file(:,2)>0);     % I remove 0 values --> to check what happens when you remove a point and the spacing in lambda is not always the same!!
% spectrum_file=spectrum_file(pos,:);

% I show first some options to configure the total bandwidth and the filtering
figure, hold on
set(gcf, 'Position', get(0, 'Screensize'));
size_fig=get(gcf, 'Position');

wait_filtering_selection=1;
recalculate_filtering=1;
BW_signal=[spectrum_file(1,1),spectrum_file(end,1)];

windowing_options={'no window','Hanning','Hamming','Tukey'};

absolute_value_check=uicontrol(gcf,'style','checkbox','position',[30 size_fig(4)-140 100 40],'String', 'Absolute value');
invert_data_check=uicontrol(gcf,'style','checkbox','position',[30 size_fig(4)-170 100 40],'String', 'Invert data');
convert_to_linear_check=uicontrol(gcf,'style','checkbox','position',[30 size_fig(4)-200 100 40],'String', 'Convert to linear');
convert_to_log_check=uicontrol(gcf,'style','checkbox','position',[30 size_fig(4)-230 100 40],'String', 'Convert to log');
BW_signal_init_text=uicontrol(gcf,'style','edit','position',[30 size_fig(4)-280 40 40],'String', BW_signal(1));
BW_signal_end_text=uicontrol(gcf,'style','edit','position',[80 size_fig(4)-280 40 40],'String', BW_signal(2));
FFT_filtering_BW_init_text=uicontrol(gcf,'style','edit','position',[30 size_fig(4)-330 50 40],'String', FFT_filtering_BW(1));
FFT_filtering_BW_end_text=uicontrol(gcf,'style','edit','position',[80 size_fig(4)-330 50 40],'String', FFT_filtering_BW(2));
windowing_selection=uicontrol(gcf,'style','popupmenu','position',[20 size_fig(4)-380 100 40],'String',windowing_options);
button_recalculate_filtering=uicontrol(gcf,'style','togglebutton','position',[20 size_fig(4)-410 100 40],'string','recalculate filtering','callback','BW_signal(1)=str2num(get(BW_signal_init_text,''String''));BW_signal(2)=str2num(get(BW_signal_end_text,''String''));FFT_filtering_BW(1)=str2num(get(FFT_filtering_BW_init_text,''String''));FFT_filtering_BW(2)=str2num(get(FFT_filtering_BW_end_text,''String''));windowing_selected=get(windowing_selection,''Value'');windowing=windowing_options{windowing_selected};absolute_value=get(absolute_value_check,''Value'');convert_to_linear=get(convert_to_linear_check,''Value'');convert_to_log=get(convert_to_log_check,''Value'');invert_data=get(invert_data_check,''Value'');recalculate_filtering=1;');
button_go_to_fitting=uicontrol(gcf,'style','togglebutton','position',[20 size_fig(4)-460 100 40],'string','go to fitting','callback','wait_filtering_selection=0;');

while(wait_filtering_selection)
    if recalculate_filtering
        pos=find((spectrum_file(:,1)>BW_signal(1))&(spectrum_file(:,1)<BW_signal(2)));
        spectrum=spectrum_file(pos,:);

        if absolute_value
            spectrum(:,2)=abs(spectrum(:,2));
        end
        if invert_data
            spectrum(:,2)=-spectrum(:,2);
        end
        if convert_to_linear
            spectrum(:,2)=10.^(spectrum(:,2)/10);
        end
        if convert_to_log
            spectrum(:,2)=10*log10(spectrum(:,2));
        end

        if strcmp(windowing, 'Hanning')
            spectrum(:,2)=spectrum(:,2).*hann(size(spectrum,1));
        elseif strcmp(windowing, 'Hamming')
            spectrum(:,2)=spectrum(:,2).*hamming(size(spectrum,1));
        elseif strcmp(windowing, 'Tukey')
            spectrum(:,2)=spectrum(:,2).*tukeywin(size(spectrum,1),0.25);
        end

        subplot(2,2,1), cla, hold on, grid on
        plot(spectrum(:,1),spectrum(:,2),'r')
        
        spectrum_filtered=spectrum;
        subplot(2,2,2), cla, hold on, grid on
        spectrum_filtered(:,2)=filter_spectrum_ripple(spectrum_filtered(:,1)',spectrum_filtered(:,2)',FFT_filtering_BW,1);
        subplot(2,2,1)
        plot(spectrum_filtered(:,1),spectrum_filtered(:,2),'b')
        axis_limits=[get(gca,'XLim') get(gca,'YLim')]
        
        recalculate_filtering=0;
    end    
    pause(0.1)
end
spectrum_initial=spectrum;


wait_end_fittings=1;
wait_fitting_selection=1;
recalculate_fitting=1;
BW_fitting=BW_signal;
shape_options={'maximum','minimum'};
fitting_function_options={'gaussian','gaussian+gaussian','lorentzian','lorentzian+gaussian','sine','sine in freq'};

% I'll pass a first estimation of the beta values for the fitting (I will normalize the power for the fitting)
if shape=='maximum'
    beta0_1=1;
elseif shape=='minimum'
    beta0_1=-1;
end
beta0_initial=[beta0_1, BW_fitting(end)-BW_fitting(1), (BW_fitting(1)+BW_fitting(end))/2, 1];        % for lorentzian and gaussian fitting
% beta0=[beta0_1, BW_initial, lambda_center, beta0_1, BW_initial, lambda_center, 1];        % for gaussian+gaussian and lorentzian+gaussian fitting
% beta0=[1, 1, 1, 1, 1, 1];  % for sum of sin functions - order 2
% beta0=[1, 1, 1, 1, 1, 1, 1, 1, 1];  % for sum of sin functions - order 3
% beta0=[1, 1, 1, 1];   % for cubic polynom
% beta0=[1, 1, 1];   % for square polynom
%beta0=[maximum_power, bandwidth, maximum_lambda, 0.5, 0.1];

%beta0_raw=beta0;
%beta0_filtered=beta0;



shape_selection=uicontrol(gcf,'style','popupmenu','position',[20 size_fig(4)-600 100 40],'String',shape_options);
fitting_function_selection=uicontrol(gcf,'style','popupmenu','position',[20 size_fig(4)-630 100 40],'String',fitting_function_options);
BW_fitting_init_text=uicontrol(gcf,'style','edit','position',[40 size_fig(4)-670 30 40],'String', BW_fitting(1));
BW_fitting_end_text=uicontrol(gcf,'style','edit','position',[80 size_fig(4)-670 30 40],'String', BW_fitting(2));
button_recalculate_fitting=uicontrol(gcf,'style','togglebutton','position',[20 size_fig(4)-720 100 40],'string','recalculate fitting','callback','BW_fitting(1)=str2num(get(BW_fitting_init_text,''String''));BW_fitting(2)=str2num(get(BW_fitting_end_text,''String''));shape_selected=get(shape_selection,''Value'');shape=shape_options{shape_selected};fitting_function_selected=get(fitting_function_selection,''Value'');fitting_function=fitting_function_options{fitting_function_selected};recalculate_fitting=1;');
n_multiplex_label=uicontrol(gcf,'style','text','position',[40 size_fig(4)-770 30 40],'String', '# chips');
n_multiplex_text=uicontrol(gcf,'style','edit','position',[100 size_fig(4)-770 30 40],'String', n_multiplex);
button_select_fitting=uicontrol(gcf,'style','togglebutton','position',[20 size_fig(4)-820 100 40],'string','select fitting','callback','wait_fitting_selection=0;');
button_end_fittings=uicontrol(gcf,'style','togglebutton','position',[20 size_fig(4)-870 100 40],'string','end fittings','callback','n_multiplex=str2num(get(n_multiplex_text,''String'')); wait_end_fittings=0;');

BW_fitting_vector=[];
shape_vector={};
fitting_function_vector={};
beta0_initial_vector=[];
lambda_prev_vector=[];

while(wait_end_fittings)
    if wait_fitting_selection
        if recalculate_fitting & (BW_fitting(1)<BW_fitting(2))  % I also check that the indicated range is valid
            if shape=='maximum'
                beta0_1=1;
            elseif shape=='minimum'
                beta0_1=-1;
            end

%             pos=find((spectrum_filtered(:,1)>BW_fitting(1))&(spectrum_filtered(:,1)<BW_fitting(2)));
%             spectrum_filtered_fitted=spectrum_filtered(pos,:);
            pos=find((spectrum(:,1)>BW_fitting(1))&(spectrum(:,1)<BW_fitting(2)));
            spectrum_fitted=spectrum(pos,:);

            if strcmp(fitting_function, 'gaussian')
                beta0_initial=[beta0_1, BW_fitting(end)-BW_fitting(1), (BW_fitting(1)+BW_fitting(end))/2, (min(spectrum_fitted(:,2))+max(spectrum_fitted(:,2)))/2/abs(max(spectrum_fitted(:,2))-min(spectrum_fitted(:,2)))];
            elseif strcmp(fitting_function, 'gaussian+gaussian')
                beta0_initial=[beta0_1, BW_fitting(end)-BW_fitting(1), (BW_fitting(1)+BW_fitting(end))/2, beta0_1, BW_fitting(end)-BW_fitting(1), (BW_fitting(1)+BW_fitting(end))/2, 1];
            elseif strcmp(fitting_function, 'lorentzian')
                beta0_initial=[beta0_1, BW_fitting(end)-BW_fitting(1), (BW_fitting(1)+BW_fitting(end))/2, (min(spectrum_fitted(:,2))+max(spectrum_fitted(:,2)))/2/abs(max(spectrum_fitted(:,2))-min(spectrum_fitted(:,2)))];
            elseif strcmp(fitting_function, 'lorentzian+gaussian')
                beta0_initial=[beta0_1, BW_fitting(end)-BW_fitting(1), (BW_fitting(1)+BW_fitting(end))/2, beta0_1, BW_fitting(end)-BW_fitting(1), (BW_fitting(1)+BW_fitting(end))/2, 1];
            elseif strcmp(fitting_function, 'sine')
                beta0_initial=[1, BW_fitting(end)-BW_fitting(1), (BW_fitting(1)+BW_fitting(end))/2, 0.1];
            elseif strcmp(fitting_function, 'sine in freq')
                pos_center=find(spectrum_filtered(:,1)>(BW_fitting(1)+BW_fitting(end))/2);
                %pos_init=find(spectrum_filtered(:,1)>BW_fitting(1));
                beta0_initial=[spectrum_filtered(pos(1),2)/2, BW_fitting(end)-BW_fitting(1), (BW_fitting(1)+BW_fitting(end))/2, spectrum_filtered(pos(1),2)/2];
            end
            
    
            subplot(2,1,2), hold on, grid on, cla
            plot(spectrum_fitted(:,1),spectrum_fitted(:,2))
            [res_position,beta0_initial]=spectrum_fitting_function(spectrum_fitted(:,1),spectrum_fitted(:,2),beta0_initial,shape,fitting_function,1,[0 0 1]);
    
            recalculate_fitting=0;

            if length(lambda_prev_vector)>0
                plot(lambda_prev_vector'.*[1 1]',[axis_limits(3) axis_limits(4)],'b--')
            else
                        axis_limits=[get(gca,'XLim') get(gca,'YLim')];   % to save the axis in the initial representation of the spectrum to fit
            end
        end    
        pause(0.1)
    else
        BW_fitting_vector=[BW_fitting_vector ; BW_fitting];
        shape_vector=[shape_vector ; shape];
        fitting_function_vector=[fitting_function_vector ; fitting_function];
        beta0_initial_vector=[beta0_initial_vector ; beta0_initial];
        lambda_prev_vector=[lambda_prev_vector ; res_position];
        BW_fitting=BW_signal;
        BW_fitting_init_text.String=BW_signal(1);
        BW_fitting_end_text.String=BW_signal(2);
        wait_fitting_selection=1;
        recalculate_fitting=1;
        axis=axis_limits;
    end
end

n_features=length(lambda_prev_vector);

time_evolution_min_max=[];
time_evolution_min_max_power=[];
time_evolution_raw_fitted_lambda=[];
time_evolution_raw_fitted_power=[];
time_evolution_filtered_fitted_lambda=[];
time_evolution_filtered_fitted_power=[];
spectra_size=[];
spectrum_filtered_previous=spectrum_filtered;

beta0_raw_vector=beta0_initial_vector;
beta0_filtered_vector=beta0_initial_vector;

ind_total=1;
for ind_folder=1:n_folders
    file_index_init=file_index_init_folder(ind_folder);
    ind_file=file_index_init;
    cd(filename_folders{ind_folder});
    filename_prefix=filename_prefixes{ind_folder};
    files_to_be_processed=dir([filename_prefix '*' filename_extension]);
    n_files=n_files_folders(ind_folder);
    
    while(ind_file<=n_files)
        %ind
        disp(filename_folders{ind_folder});
        filename=files_to_be_processed(ind_file).name;
        disp(filename)
        % This simpler block allows importing data from a laser sweep
        file_info=importdata(filename);
        try   % if the file hasn't text, it will provide an error
            spectrum_file=file_info.data;   % in this way, we can ignore the text on the file
        catch
            spectrum_file=file_info;
        end
    
        % If the loading provides a single column, it's because it's from the spectrometer --> I make the adequate loading
        if size(spectrum_file,2)==1
            fileID = fopen(filename);
            DATA=textscan(fileID,'%s %s');   % it provides 2 columns corresponding to the wavelength and the value (as well as the headers if present)
            fclose(fileID);
            header_end=find(strcmp([DATA{1}],'Data<<<<<')>0);   % only in spectrometer's files
            lambda=DATA{1}(header_end+1:end);
            values=DATA{2}(header_end+1:end);
            lambda=strrep(lambda,',','.');   % only for spectrometer's files
            values=strrep(values,',','.');   % only for spectrometer's files
            lambda=cellfun(@str2num, lambda);
            values=cellfun(@str2num, values);
            spectrum_file=[lambda values];
        end
    
        
    %     try   % if the file hasn't text, it will provide an error
    %         spectrum_file=file_info.data;   % in this way, we can ignore the text on the file
    %     catch
    %         spectrum_file=file_info;
    %     end
        [unique_values, pos] = unique(spectrum_file(:,1));
        spectrum_file=spectrum_file(pos,:);
        % pos=find((spectrum_file(:,2)>-100)&(spectrum_file(:,2)<0));
        % spectrum_file=spectrum_file(pos,:);
        pos=find(~isnan(spectrum_file(:,2)));
        spectrum_file=spectrum_file(pos,:);
        pos=find(abs(spectrum_file(:,2))~=Inf);
        spectrum_file=spectrum_file(pos,:);
%         pos=find(spectrum_file(:,2)>0);     % I remove 0 values
%         spectrum_file=spectrum_file(pos,:);

    
    %     % I convert to dB and turn into positive values
    %     spectrum_file(:,2)=10*log10(spectrum_file(:,2));
    %     spectrum_file(:,2)=spectrum_file(:,2)-min(spectrum_file(:,2));
    
        pos=find((spectrum_file(:,1)>BW_signal(1))&(spectrum_file(:,1)<BW_signal(2)));
        spectrum_raw=spectrum_file(pos,:);
        
        if absolute_value
            spectrum_raw(:,2)=abs(spectrum_raw(:,2));
        end
        if invert_data
            spectrum_raw(:,2)=-spectrum_raw(:,2);
        end
        if convert_to_linear
            spectrum_raw(:,2)=10.^(spectrum_raw(:,2)/10);
        end
        if convert_to_log
            spectrum_raw(:,2)=10*log10(spectrum_raw(:,2));
        end
    
            
        if strcmp(windowing, 'Hanning')
            spectrum_raw(:,2)=spectrum_raw(:,2).*hann(size(spectrum_raw,1));
        elseif strcmp(windowing, 'Hamming')
            spectrum_raw(:,2)=spectrum_raw(:,2).*hamming(size(spectrum_raw,1));
        elseif strcmp(windowing, 'Tukey')
            spectrum_raw(:,2)=spectrum_raw(:,2).*tukeywin(size(spectrum_raw,1),0.25);
        end
            
        spectrum_filtered=spectrum_raw;
        spectrum_filtered(:,2)=filter_spectrum_ripple(spectrum_filtered(:,1)',spectrum_filtered(:,2)',FFT_filtering_BW);

        if files_time_difference==0
            time=ind_total;  % use when the files are renamed with powershell
        else
            time_vector=datevec(files_to_be_processed(ind_file).date);
            time=time_vector(4)*3600+time_vector(5)*60+time_vector(6);
        end

        time_evolution_min_max_raw_current=zeros(1,n_features+1);
        time_evolution_min_max_raw_current(1)=time;
        time_evolution_min_max_raw_power_current=time_evolution_min_max_raw_current;
        time_evolution_raw_fitted_lambda_current=time_evolution_min_max_raw_current;
        time_evolution_raw_fitted_power_current=time_evolution_min_max_raw_current;
        time_evolution_filtered_fitted_lambda_current=time_evolution_min_max_raw_current;
        time_evolution_filtered_fitted_power_current=time_evolution_min_max_raw_current;

        for ind_feature=1:n_features
            BW_fitting=BW_fitting_vector(ind_feature,:);
            shape=shape_vector{ind_feature};
            fitting_function=fitting_function_vector{ind_feature};
            beta0_raw=beta0_raw_vector(ind_feature,:);
            beta0_filtered=beta0_filtered_vector(ind_feature,:);

	        pos=find((spectrum_filtered(:,1)>=BW_fitting(1))&(spectrum_filtered(:,1)<=BW_fitting(2)));
            spectrum_filtered_feature=spectrum_filtered(pos,:);
            spectrum_raw_feature=spectrum_raw(pos,:);
    
            % To obtain the position of the maximum of the raw spectrum, I interpolate with more points
            lambda_interp=spectrum_raw_feature(1,1):1e-4:spectrum_raw_feature(end,1);
            spectrum_raw_feature_interp=interp1(spectrum_raw_feature(:,1),spectrum_raw_feature(:,2),lambda_interp,'cubic');
            if shape=='maximum'
                pos=find(spectrum_raw_feature_interp==max(spectrum_raw_feature_interp));
            elseif shape=='minimum'
                pos=find(spectrum_raw_feature_interp==min(spectrum_raw_feature_interp));
            end
            lambda_min_max=lambda_interp(pos(1));
            value_min_max=spectrum_raw_feature_interp(pos(1));
            time_evolution_min_max_raw_current(ind_feature+1)=lambda_min_max;
            time_evolution_min_max_raw_power_current(ind_feature+1)=value_min_max;

            % I plot in the same figure the whole spectrum with the position of the maximum/minimum, the fitted spectrum
            % with its maximum/minimum and the temporal evolution
            figure
            set(gcf, 'Position', get(0, 'Screensize'));
            subplot(2,2,[3,4]), hold on, grid
            title([filename ' (' int2str(ind_file) ' from ' int2str(n_files) ') - feature ' int2str(ind_feature) ' from ' int2str(n_features)])
            if ind_file>file_index_init
                plot((time_evolution_min_max(:,1)-time_evolution_min_max(1,1))/60,time_evolution_min_max(:,ind_feature+1),'r.-')    
                plot((time_evolution_raw_fitted_lambda(:,1)-time_evolution_raw_fitted_lambda(1,1))/60,time_evolution_raw_fitted_lambda(:,ind_feature+1),'g.-')
                plot((time_evolution_filtered_fitted_lambda(:,1)-time_evolution_filtered_fitted_lambda(1,1))/60,time_evolution_filtered_fitted_lambda(:,ind_feature+1),'b.-')
                legend('maximum/minimum','fitting raw','fitting filtered','Location','NorthWest')
            end
    
            subplot(2,2,1), hold on, grid
            title([shape ' position'])
            plot(spectrum_initial(:,1),spectrum_initial(:,2),'k--','LineWidth',2)
            plot(spectrum_raw(:,1),spectrum_raw(:,2),'r')
            plot(spectrum_filtered(:,1),spectrum_filtered(:,2),'b','LineWidth',2)
            %axis([min(sweep_log(:,1)),max(sweep_log(:,1)),min(sweep_log(:,2))-1,max(sweep_log(:,2))+1])
            v=axis;
            plot(lambda_min_max*[1 1],[v(3) v(4)],'r--')
            text(lambda_min_max,value_min_max,{['position = ' num2str(lambda_min_max)]}, 'FontSize',12, 'VerticalAlignment','top');
           
            % I make the fitting, both for the raw and the filtered data
            subplot(2,2,2), hold on, grid
        
            spectrum_raw_fitted=spectrum_raw_feature;
            [res_position,beta0_raw]=spectrum_fitting_function(spectrum_raw_fitted(:,1),spectrum_raw_fitted(:,2),beta0_raw,shape,fitting_function,1,[0 1 0]);
            time_evolution_raw_fitted_lambda_current(ind_feature+1)=res_position;
        
            spectrum_raw_fitted_interp=interp1(spectrum_raw_fitted(:,1),spectrum_raw_fitted(:,2),lambda_interp,'spline');
            pos=find(lambda_interp>=res_position);
            value_raw_fitted=spectrum_raw_fitted_interp(pos(1));
            time_evolution_raw_fitted_power_current(ind_feature+1)=value_raw_fitted;
        
        
            spectrum_filtered_fitted=real(spectrum_filtered_feature);
            [res_position,beta0_filtered]=spectrum_fitting_function(spectrum_filtered_fitted(:,1),spectrum_filtered_fitted(:,2),beta0_filtered,shape,fitting_function,1,[0 0 1]);
%             [res_position,beta0_filtered]=spectrum_fitting_function(spectrum_filtered_fitted(:,1),spectrum_filtered_fitted(:,2),beta0_raw,shape,fitting_function,1,[0 0 1]);
            time_evolution_filtered_fitted_lambda_current(ind_feature+1)=res_position;
        
            spectrum_filtered_fitted_interp=interp1(spectrum_filtered_fitted(:,1),spectrum_filtered_fitted(:,2),lambda_interp,'spline');
            pos=find(lambda_interp>=res_position);
            value_filtered_fitted=spectrum_filtered_fitted_interp(pos(1));
            time_evolution_filtered_fitted_power_current(ind_feature+1)=value_filtered_fitted;
        
    
    %     time_evolution_fitting_beta3=[time_evolution_fitting_beta3; time beta0(3)];
    %     lambda_prev=res_position;
    
            x=[];
            go_back=0;
            
            if size(spectrum_filtered,1)==size(spectrum_filtered_previous,1)    % in case there's some problem with the points in the sweep
                spectra_difference=sum(abs(spectrum_filtered_previous(:,2)-spectrum_filtered(:,2)));
            else
                spectra_difference=1000;
            end
            
            if (show_each_step==0)&&((abs(time_evolution_filtered_fitted_lambda_current(ind_feature+1)-time_evolution_filtered_fitted_lambda(end,ind_feature+1))>maximum_shift)||(spectra_difference>=sum(abs(spectrum_filtered_previous(:,2)))*0.1))
        %         abs(time_evolution_filtered_fitted_lambda(end,2)-time_evolution_filtered_fitted_lambda(end-1,2))
        %         spectra_difference
                show_each_step=1;
            end
        
            
            if show_each_step==1
        %         x=ginput(1);    % comment for non user assisted operation
                esperar=1;
                size_fig=get(gcf, 'Position');
                boton1=uicontrol(gcf,'style','togglebutton','position',[size_fig(3)-120 size_fig(4)-150 100 40],'string','next step','callback','esperar=0');
                boton2=uicontrol(gcf,'style','togglebutton','position',[size_fig(3)-120 size_fig(4)-200 100 40],'string','change position','callback','x=ginput(1);esperar=0');
                boton3=uicontrol(gcf,'style','togglebutton','position',[size_fig(3)-120 size_fig(4)-250 100 40],'string','go back # iterations','callback','go_back=get(go_back_text,''Value'')-1;esperar=0');
                go_back_text=uicontrol(gcf,'style','popupmenu','position',[size_fig(3)-120 size_fig(4)-300 100 40],'String', {'0','1','2','3','4','5','6','7','8','9'});
                boton4=uicontrol(gcf,'style','togglebutton','position',[size_fig(3)-120 size_fig(4)-350 100 40],'string','go to automatic','callback','show_each_step=0;esperar=0');
                BW_init_text=uicontrol(gcf,'style','edit','position',[size_fig(3)-120 size_fig(4)-400 100 40],'String', BW_fitting_vector(ind_feature,1));
                BW_end_text=uicontrol(gcf,'style','edit','position',[size_fig(3)-120 size_fig(4)-450 100 40],'String', BW_fitting_vector(ind_feature,2));
                boton5=uicontrol(gcf,'style','togglebutton','position',[size_fig(3)-120 size_fig(4)-500 100 40],'string','repeat fitting','callback','go_back=1;BW_fitting_vector(ind_feature,1)=str2num(get(BW_init_text,''String''));BW_fitting_vector(ind_feature,2)=str2num(get(BW_end_text,''String''));esperar=0');
        %         pause
                while(esperar)
                    pause(0.1)
                end        
            end

            if isempty(x)
                x=lambda_min_max;
            else
                go_back=1;
            end
        
            if go_back==0
        %         beta0_raw=beta0;
        %         beta0_filtered=beta0;
                BW_fitting_vector(ind_feature,:)=BW_fitting_vector(ind_feature,:)+x(1,1)-lambda_prev_vector(ind_feature,:);
                beta0_raw_vector(ind_feature,3)=x(1,1);
                beta0_filtered_vector(ind_feature,3)=x(1,1);
                lambda_prev_vector(ind_feature)=x(1,1);
                if ind_feature==n_features
                    ind_file=ind_file+n_multiplex;
                end
            else
                ind_file=ind_file-go_back*n_multiplex+1;
                time_evolution_min_max=time_evolution_min_max(1:end-go_back+1,:);
                time_evolution_min_max_power=time_evolution_min_max_power(1:end-go_back+1,:);
                time_evolution_raw_fitted_lambda=time_evolution_raw_fitted_lambda(1:end-go_back+1,:);
                time_evolution_raw_fitted_power=time_evolution_raw_fitted_power(1:end-go_back+1,:);
                time_evolution_filtered_fitted_lambda=time_evolution_filtered_fitted_lambda(1:end-go_back+1,:);
                time_evolution_filtered_fitted_power=time_evolution_filtered_fitted_power(1:end-go_back+1,:);
                beta0_raw_vector(ind_feature,:)=beta0_initial_vector(ind_feature,:);
                beta0_filtered_vector(ind_feature,:)=beta0_initial_vector(ind_feature,:);
                if isempty(x)
                    beta0_raw_vector(ind_feature,3)=time_evolution_min_max(end,ind_feature+1);
                    beta0_filtered_vector(ind_feature,3)=time_evolution_min_max(end,ind_feature+1);
                    if size(beta0_initial,2)>=6
                        beta0_raw_vector(ind_feature,6)=time_evolution_min_max(end,ind_feature+1);
                        beta0_filtered_vector(ind_feature,6)=time_evolution_min_max(end,ind_feature+1);
                    end
                    lambda_prev_vector(ind_feature)=time_evolution_min_max(end,ind_feature+1);
                else
                    BW_fitting_vector(ind_feature,:)=BW_fitting_vector(ind_feature,:)+x(1,1)-lambda_prev_vector(ind_feature);
                    beta0_raw_vector(ind_feature,3)=x(1,1);
                    beta0_filtered_vector(ind_feature,3)=x(1,1);
                    if size(beta0_initial,2)>=6
                        beta0_raw_vector(ind_feature,6)=time_evolution_min_max(end,ind_feature+1);
                        beta0_filtered_vector(ind_feature,6)=time_evolution_min_max(end,ind_feature+1);
                    end
                    lambda_prev_vector(ind_feature)=time_evolution_min_max(end,ind_feature+1);
                end
            end
        
            if strcmp(fitting_function, 'sine in freq') | strcmp(fitting_function, 'sine')
                beta0_raw_vector(ind_feature,:)=beta0_initial_vector(ind_feature,:);
                beta0_filtered_vector(ind_feature,:)=beta0_initial_vector(ind_feature,:);
            end
        
            spectrum_filtered_previous=spectrum_filtered;
            close all
        end

        time_evolution_min_max=[time_evolution_min_max ; time_evolution_min_max_raw_current];
        time_evolution_min_max_power=[time_evolution_min_max_power ; time_evolution_min_max_raw_power_current];
        time_evolution_raw_fitted_lambda=[time_evolution_raw_fitted_lambda ; time_evolution_raw_fitted_lambda_current];
        time_evolution_raw_fitted_power=[time_evolution_raw_fitted_power ; time_evolution_raw_fitted_power_current];
        time_evolution_filtered_fitted_lambda=[time_evolution_filtered_fitted_lambda ; time_evolution_filtered_fitted_lambda_current];
        time_evolution_filtered_fitted_power=[time_evolution_filtered_fitted_power ; time_evolution_filtered_fitted_power_current];
    end

    cd(initial_folder);
end

output_file_sufix=[];
if absolute_value
    output_file_sufix=[output_file_sufix '_abs'];
end
if invert_data
    output_file_sufix=[output_file_sufix '_inv'];
end
if convert_to_linear
    output_file_sufix=[output_file_sufix '_tolin'];
end
if convert_to_log
    output_file_sufix=[output_file_sufix '_tolog'];
end
ahora=datevec(now);
fecha=['v' num2str(ahora(1)) num2str(ahora(2),'%02d') num2str(ahora(3),'%02d') '_' num2str(ahora(4),'%02d') num2str(ahora(5),'%02d')];
output_file_sufix=[output_file_sufix '_' fecha];

% plot the initial spectrum with the selected features
figure
hold on, grid
plot(spectrum_initial(:,1),spectrum_initial(:,2),'r')
plot(time_evolution_min_max(1,2:end).*[1 1]',[axis_limits(3) axis_limits(4)],'k--')
xlabel('wavelength (nm)')
ylabel('amplitude')
saveas(gcf,[filename_prefixes{1} '_initial_spectrum' output_file_sufix '.fig'])

% plot in different figures the position evolution for each feature
% for ind_feature=1:n_features
%     figure
%     hold on, grid
%     title(['feature at ' num2str(time_evolution_min_max(1,ind_feature+1))])
%     plot((time_evolution_min_max(:,1)-time_evolution_min_max(1,1))/60,time_evolution_min_max(:,ind_feature+1),'r.-')    
%     plot((time_evolution_raw_fitted_lambda(:,1)-time_evolution_raw_fitted_lambda(1,1))/60,time_evolution_raw_fitted_lambda(:,ind_feature+1),'g.-')
%     plot((time_evolution_filtered_fitted_lambda(:,1)-time_evolution_filtered_fitted_lambda(1,1))/60,time_evolution_filtered_fitted_lambda(:,ind_feature+1),'b.-')
%     legend('maximum/minimum','fitting raw','fitting filtered','Location','NorthWest')
%     if files_time_difference==0
%         xlabel('iteration (/60)')
%     else
%         xlabel('time (min)')
%     end
%     ylabel('resonance position (nm)')
% %     saveas(gcf,['position_' filename_prefix '_filter_' num2str(BW_signal(1)) '_' num2str(BW_signal(2)) '_' num2str(FFT_BW) '_' windowing '_fitting_' fitting_function '_' num2str(BW_fitting_initial(1)) '_' num2str(BW_fitting_initial(2)) '.fig'])
% end


reagents_number=size(reagents,1);
reagents_times=zeros(1,reagents_number);
for ind=1:reagents_number
    reagents_times(ind)=reagents{ind,1};
end

% plot in different figures the shift evolution for each type of tracking
legendCell=strcat(strtrim(cellstr(num2str(time_evolution_min_max(1,2:end)'))),{' - '},shape_vector,{' - '},fitting_function_vector)
figure
hold on, grid
title('maximum/minimum shift')
plot((time_evolution_min_max(:,1)-time_evolution_min_max(1,1))/60,time_evolution_min_max(:,2:end)-time_evolution_min_max(1,2:end),'.-')
legend(legendCell,'Location','southeast')
if files_time_difference==0
    xlabel('iteration (/60)')
else
    xlabel('time (min)')
end
ylabel('resonance shift (nm)')
axis_limits=[get(gca,'XLim') get(gca,'YLim')]
if reagents_number>0
    plot(reagents_times.*[1 1]',[axis_limits(3) axis_limits(4)],'k--','HandleVisibility','off')
end
saveas(gcf,[filename_prefixes{1} '_shift_maxmin' output_file_sufix '.fig'])

figure
hold on, grid
title('fitting raw shift')
plot((time_evolution_raw_fitted_lambda(:,1)-time_evolution_raw_fitted_lambda(1,1))/60,time_evolution_raw_fitted_lambda(:,2:end)-time_evolution_raw_fitted_lambda(1,2:end),'.-')
legend(legendCell,'Location','southeast')
if files_time_difference==0
    xlabel('iteration (/60)')
else
    xlabel('time (min)')
end
ylabel('resonance shift (nm)')
axis_limits=[get(gca,'XLim') get(gca,'YLim')]
if reagents_number>0
    plot(reagents_times.*[1 1]',[axis_limits(3) axis_limits(4)],'k--','HandleVisibility','off')
end
saveas(gcf,[filename_prefixes{1} '_shift_raw_fitted' output_file_sufix '.fig'])

figure
hold on, grid
title('fitting filtered shift')
plot((time_evolution_filtered_fitted_lambda(:,1)-time_evolution_filtered_fitted_lambda(1,1))/60,time_evolution_filtered_fitted_lambda(:,2:end)-time_evolution_filtered_fitted_lambda(1,2:end),'.-')
legend(legendCell,'Location','southeast')
if files_time_difference==0
    xlabel('iteration (/60)')
else
    xlabel('time (min)')
end
ylabel('resonance shift (nm)')
axis_limits=[get(gca,'XLim') get(gca,'YLim')]
if reagents_number>0
    plot(reagents_times.*[1 1]',[axis_limits(3) axis_limits(4)],'k--','HandleVisibility','off')
end
saveas(gcf,[filename_prefixes{1} '_shift_filtered_fitted' output_file_sufix '.fig'])

% v=axis;
% axPos = get(gca,'Position');
% reagents(end+1,:)={v(2),'END'};
% for ind=1:size(reagents,1)-1
%     if mod(ind,2)==0
%         patch('vertices',[reagents{ind,1} v(3); reagents{ind+1,1} v(3); reagents{ind+1,1} v(4); reagents{ind,1} v(4)],'faces',[1 2 3 4],'FaceColor',[1 1 0],'FaceAlpha',0.1,'HandleVisibility','off')
%     end
%     annotation('textbox', [axPos(1)+(reagents{ind,1}+reagents{ind+1,1})/2/v(2)*axPos(3), axPos(2)+axPos(4)+0.05, 0, 0], 'HorizontalAlignment','center', 'string', reagents{ind,2})
% end

% saveas(gcf,['shift_' filename_prefix '_filter_' num2str(BW_signal(1)) '_' num2str(BW_signal(2)) '_' num2str(FFT_BW) '_' windowing '_fitting_' fitting_function '_' num2str(BW_fitting_initial(1)) '_' num2str(BW_fitting_initial(2)) '.fig'])


% for the moment, I comment the evolution of the signal amplitude and the estimation of the noise
% 
% figure
% hold on, grid
% plot((time_evolution_min_max_power(:,1)-time_evolution_min_max_power(1,1))/60,time_evolution_min_max_power(:,2),'r.-')    
% plot((time_evolution_raw_fitted_power(:,1)-time_evolution_raw_fitted_power(1,1))/60,time_evolution_raw_fitted_power(:,2),'g.-')
% plot((time_evolution_filtered_fitted_power(:,1)-time_evolution_filtered_fitted_power(1,1))/60,time_evolution_filtered_fitted_power(:,2),'b.-')
% legend('maximum','fitting raw','fitting filtered','Location','NorthWest')
% % legend('fitting raw','fitting filtered','Location','NorthWest')
% % plot((1:length(time_evolution_fitting_beta3))*60/60,time_evolution_fitting_beta3(:,2),'g.-')
% % xlabel('time')
% if files_time_difference==0
%     xlabel('iteration (/60)')
% else
%     xlabel('time (min)')
% end
% ylabel('feature power')
% 
% saveas(gcf,['power_' filename_prefix '_filter_' num2str(BW_signal(1)) '_' num2str(BW_signal(2)) '_' num2str(FFT_BW) '_' windowing '_fitting_' fitting_function '_' num2str(BW_fitting_initial(1)) '_' num2str(BW_fitting_initial(2)) '.fig'])
% 
% 
% disp(['sensing_response_' filename_prefix '_filter_' num2str(BW_signal(1)) '_' num2str(BW_signal(2)) '_' num2str(FFT_BW) '_' windowing '_fitting_' fitting_function '_' num2str(BW_fitting_initial(1)) '_' num2str(BW_fitting_initial(2)) '.fig'])
% 
% 
% % I calculate the noise for the whole signal (it might be better making it only for part of the sensorgram, but it's easier making it this way)
% time_evolution_raw_fitted_lambda_smoothed=smooth(time_evolution_raw_fitted_lambda(:,2));
% noise_signal_raw_fitted=time_evolution_raw_fitted_lambda(:,2)-time_evolution_raw_fitted_lambda_smoothed;
% noise_estimation_raw_fitted=std(noise_signal_raw_fitted)
% 
% time_evolution_filtered_fitted_lambda_smoothed=smooth(time_evolution_filtered_fitted_lambda(:,2));
% noise_signal_filtered_fitted=time_evolution_filtered_fitted_lambda(:,2)-time_evolution_filtered_fitted_lambda_smoothed;
% noise_estimation_filtered_fitted=std(noise_signal_filtered_fitted)
% 
% 
