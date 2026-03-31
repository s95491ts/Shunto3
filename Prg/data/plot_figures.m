 % This MATLAB file reads and plots all the graphs for the paper
%% initial settings
clear all

defaultpath=pwd;

cd('Results/') % for results with unemployment as a control
datapath=pwd;

cd(defaultpath)

%%% time setting and index of variables for baseline
TsTe=0:1:15;
index=TsTe+1;

TsTeM=0:1:10;
indexM=TsTeM+1;

irglowi=14;
irghighi=15;
irgi=13;

irylowi=9;
iryhighi=10;
iryi=8;

mlowi=3;
mhighi=4;
mi=2;

face1=0.9*[1 1 1];
color1=0.6*[1 1 1]; % color for normal period
lwidth1=2;
face3=0.3*[1 1 1];

face2=0.7*[1 1 1]; % color for smaller CI when plot difference 

color2=[1 0 0]; % color for ZLB period
lwidth2=3.5;

fsize=20;
fsize1=17;

%%% index for regime cases
muslacki=3;
lowmuslacki=4;
highmuslacki=5;

muexpi=9;
lowmuexpi=10;
highmuexpi=11;

%%% index for p-value of difference
indexp=2; 

%%% index for se of difference

lowdiff68i=12;
highdiff68i=13;
diffi=11;
lowdiff90i=14;
highdiff90i=15;
lowdiff95i=16;
highdiff95i=17;

%% Figure 1: data 
cd('Data/')
[num,txt,raw] = xlsread('Japan_data.xlsx',1);
cd(defaultpath)
syear=[ ...
       1980 1983 ; ...
       1985.25 1986.75 ; ...
       1991 1993.75 ; ...
       1997.25 1999 ; ...
       2000.75 2002 ; ...
       2008 2009 ; ...
       2012.25 2012.75 ; ...
       ];
   close all
   
% calculate annual growth
num(:,7)=((num(:,5)-lagmatrix(num(:,5),4))/4)*4; % annualized cumulative growth data
num(:,8)=((num(:,6)-lagmatrix(num(:,6),4))/4)*4; % annualized cumulative growth data
Ti=121:257;

figure1=figure();

 % interest rate
subplot(3,1,1)
plot(num(Ti,3),num(Ti,4)/100,'k-','LineWidth',3) %,grid on % 1st series
hold on
axis tight
plot([1995.75 1995.75],ylim,'k--','LineWidth',2) % zlb
for i=1:size(syear,1)
ShadePlotForEmpahsis(syear(i,:),'k',0.1);
end
% ylabel('percent')
title('Nominal Interest Rate','FontSize',fsize)
set(gca,'FontSize',fsize);
box off

subplot(3,1,2)
plot(num(Ti,3),num(Ti,7),'k-','LineWidth',3) %,grid on
hold on
axis tight
plot([1995.75 1995.75],ylim,'k--','LineWidth',2) % zlb
for i=1:size(syear,1)
ShadePlotForEmpahsis(syear(i,:),'k',0.1);
end
title('Real GDP Growth Rate','FontSize',fsize)
set(gca,'FontSize',fsize);
box off

%--------------------------------------------------------------------------
% G growth
subplot(3,1,3)
plot(num(Ti,3),num(Ti,8),'-','Color',0.1*[1 1 1],'LineWidth',3) %,grid on
hold on
axis tight
plot([1995.75 1995.75],ylim,'k--','LineWidth',2) % zlb
for i=1:size(syear,1)
ShadePlotForEmpahsis(syear(i,:),'k',0.1);
end
title('Real Government Spending Growth Rate ','FontSize',fsize)
set(gca,'FontSize',20);
box off
      
%% Figure 2: actual vs forecast G 
num(:,9)=num(:,6)-lagmatrix(num(:,6),1);
close all
figure1=figure();
% [Y1,X1]=xlsread('JCER.xlsx',1,'A1:E258'); 
plot(num(Ti,3),num(Ti,9),'-','Color',0.7*[1 1 1],'LineWidth',3) %,grid on
hold on
% plot(num(Ti,1),Y1(Ti,1),'-','Color',1*[1 0 0],'LineWidth',3) %,grid on
axis tight
plot([1995.75 1995.75],ylim,'k--','LineWidth',2) % zlb
hold off
title('One-quarter-ahead forecast of Government Spending ','FontSize',20)
set(gca,'FontSize',20);
legend('Actual','Forecast')
set(legend,'FontSize',20)
box off

%% Figure 3: shocks 
close all
% read results data
cd(datapath)
[Y1,X1]=xlsread('results.xlsx','shocks'); % rgvt2_1test.xlsx if run on Mac
cd(defaultpath)

% shaded area for recession dates
syear=[ ...
       1980 1983 ; ...
       1985.25 1986.75 ; ...
       1991 1993.75 ; ...
       1997.25 1999 ; ...
       2000.75 2002 ; ...
       2008 2009 ; ...
       2012.25 2012.75 ; ...
       ];
   figure1=figure();
   plot(Y1(5:end-1,1),Y1(5:end-1,2),'k-','LineWidth',3)
   hold on
   axis tight
   plot([1995.75 1995.75],ylim,'k--','LineWidth',2) % zlb
   for i=1:size(syear,1)
       ShadePlotForEmpahsis(syear(i,:),'k',0.1);
   end
   hold off
   title('Extracted Shocks','FontSize',fsize)
set(gca,'FontSize',fsize);
box off

%% Figure 4: plot weak instrument test
clear Y1 Y2 X1 X2
close all
cd(datapath)
[Y1,X1]=xlsread('results.xlsx','output_norm_ivtest','A1:T17'); % rgvt2_1test.xlsx if run on Mac
[Y2,X2]=xlsread('results.xlsx','output_zlb_ivtest','A1:T17');
cd(defaultpath)
% cap to 50
Y1(Y1(indexM,3)>=50,3)=50;
Y2(Y2(indexM,3)>=50,3)=50;

figure1=figure();
plot(TsTeM,Y1(indexM,3),'Color',color1,'Marker','o','LineWidth',lwidth1)
hold on
plot(TsTeM,Y2(indexM,3),'Color',color2,'Marker','+','LineWidth',lwidth1)
plot(TsTeM,ones(11,1)*23.1,'k--','LineWidth',1)
plot(TsTeM,ones(11,1)*19.7,'b--','LineWidth',1)

hold off
title('F-statistics for Weak IV test','FontSize',fsize)
legend('Normal','ZLB','Critical 5%','Critical 10%')
set(legend,'FontSize',fsize)
set(legend,'Location','northeast')
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)
   
%% Figure 5
% read results data
cd(datapath)
[Y1,X1]=xlsread('results.xlsx','output_norm','A1:T17'); % rgvt2_1test.xlsx if run on Mac
[Y2,X2]=xlsread('results.xlsx','output_zlb','A1:T17');
[Y5,X5]=xlsread('results.xlsx','output_diff','A1:T17');

cd(defaultpath)
close all
figure1=figure();
subplot(1,2,1)
hold on
h=fill([TsTe fliplr(TsTe)],[Y1(index,irghighi)' fliplr(Y1(index,irglowi)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
plot(TsTe,Y1(index,irgi),'Color',color1,'LineWidth',lwidth1)
plot(TsTe,Y2(index,irgi),'Color',color2,'LineWidth',lwidth2)
plot(TsTe,Y2(index,irglowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTe,Y2(index,irghighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title('IR of G to G Shock','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)
ylabel('% response','FontSize',fsize)
subplot(1,2,2)
hold on
h=fill([TsTe fliplr(TsTe)],[Y1(index,iryhighi)' fliplr(Y1(index,irylowi)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
plot(TsTe,Y1(index,iryi),'Color',color1,'LineWidth',lwidth1)
plot(TsTe,Y2(index,iryi),'Color',color2,'LineWidth',lwidth2)
plot(TsTe,Y2(index,irylowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTe,Y2(index,iryhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title('IR of Y to G Shock','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)
ylabel('% response','FontSize',fsize)
% set(subplot(1,2,1),'Position',[0.05 0.07 0.4 0.8])
% set(subplot(1,2,2),'Position',[0.55 0.07 0.4 0.8])

legend('CI Normal period','Normal','ZLB','CI ZLB period')
set(legend,'FontSize',fsize)
set(legend,'Location','southwest')
% cd(graphpath)
% set(gcf, 'PaperPosition', [0 0 18 5]); %Position plot at left hand corner with width 5 and height 5.
% set(gcf, 'PaperSize', [18 5]);         %Set the paper to have width 5 and height 5.
% name1=strcat('baseline_IR_Y.pdf');
% print(figure1, '-dpdf',name1)
% cd(defaultpath)

%% Figure 6
% read results data
cd(datapath)
[Y1,X1]=xlsread('results.xlsx','output_norm','A1:T17'); % rgvt2_1test.xlsx if run on Mac
[Y2,X2]=xlsread('results.xlsx','output_zlb','A1:T17');
[Y5,X5]=xlsread('results.xlsx','output_diff_se','A1:T17');
Y5=Y5*(-1);

cd(defaultpath)
close all

figure2=figure();
subplot(1,2,1)
hold on
h=fill([TsTeM fliplr(TsTeM)],[Y1(indexM,mhighi)' fliplr(Y1(indexM,mlowi)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
plot(TsTeM,Y1(indexM,mi),'Color',color1,'LineWidth',lwidth1)
plot(TsTeM,Y2(indexM,mi),'Color',color2,'LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mlowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title('Cumulative Multiplier of Output','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)
% legend('CI Normal period','Normal','ZLB','CI ZLB period')
% legend('boxoff')
% set(legend,'FontSize',fsize)
% set(legend,'Location','southwest')
subplot(1,2,2)
hold on
h=fill([TsTeM fliplr(TsTeM)],[Y5(indexM,lowdiff95i)' fliplr(Y5(indexM,highdiff95i)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
h2=fill([TsTeM fliplr(TsTeM)],[Y5(indexM,lowdiff90i)' fliplr(Y5(indexM,highdiff90i)')],face2);
set(h2,'EdgeColor',face2)
plot(TsTeM,Y5(indexM,diffi),'k','LineWidth',lwidth2)
plot(TsTeM,zeros(size(TsTeM)),'--k','LineWidth',0.5)
hold off

title('Difference of Multipliers','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)
legend('95% CI','90% CI','Difference')
legend('boxoff')
set(legend,'FontSize',fsize)
set(legend,'Location','northwest')

% 
% cd(graphpath)
% set(gcf, 'PaperPosition', [0 0 18 5]); %Position plot at left hand corner with width 5 and height 5.
% set(gcf, 'PaperSize', [18 5]);         %Set the paper to have width 5 and height 5.
% name1=strcat('baseline_M_Y_se.pdf');
% print(figure2, '-dpdf',name1)
% cd(defaultpath)

%% Figure 7
close all
cd(datapath)
[Y1,X1]=xlsread('results.xlsx','output_norm','A1:T17'); % rgvt2_1test.xlsx if run on Mac
[Y2,X2]=xlsread('results.xlsx','output_zlb','A1:T17');
[Y3,X3]=xlsread('results.xlsx','output_noexp_norm','A1:T17');
[Y4,X4]=xlsread('results.xlsx','output_noexp_zlb','A1:T17');
cd(defaultpath)

figure2=figure();
subplot(1,2,1)
hold on
h=fill([TsTeM fliplr(TsTeM)],[Y3(indexM,mhighi)' fliplr(Y3(indexM,mlowi)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
plot(TsTeM,Y3(indexM,mi),'Color',color1,'LineWidth',lwidth1)
plot(TsTeM,Y1(indexM,mi),'Color',color2,'LineWidth',lwidth2)
plot(TsTeM,Y1(indexM,mlowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTeM,Y1(indexM,mhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title('Cumulative Multiplier of Output: Normal Period','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)

subplot(1,2,2)
hold on
h=fill([TsTeM fliplr(TsTeM)],[Y4(indexM,mhighi)' fliplr(Y4(indexM,mlowi)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
plot(TsTeM,Y4(indexM,mi),'Color',color1,'LineWidth',lwidth1)
plot(TsTeM,Y2(indexM,mi),'Color',color2,'LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mlowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title('Cumulative Multiplier of Output: ZLB Period','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)

legend('CI w/o expect','w/o expect','Baseline','CI Baseline')
set(legend,'FontSize',fsize)
set(legend,'Location','southwest')

%% Figure 8
close all

cd(datapath)
[Y1,X1]=xlsread('results.xlsx','rcons2_norm','A1:T17');
[Y2,X2]=xlsread('results.xlsx','rcons2_zlb','A1:T17');
cd(defaultpath)
figure1=figure();
subplot(1,2,1)
hold on
h=fill([TsTeM fliplr(TsTeM)],[Y1(indexM,mhighi)' fliplr(Y1(indexM,mlowi)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
plot(TsTeM,Y1(indexM,mi),'Color',color1,'LineWidth',lwidth1)
plot(TsTeM,Y2(indexM,mi),'Color',color2,'LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mlowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title('Consumption','FontSize',fsize1)
set(gca,'FontSize',fsize1)
xlabel('quarter','FontSize',fsize1)



cd(datapath)
[Y1,X1]=xlsread('results.xlsx','rinv_norm','A1:T17');
[Y2,X2]=xlsread('results.xlsx','rinv_zlb','A1:T17');
cd(defaultpath)
subplot(1,2,2)
hold on
h=fill([TsTeM fliplr(TsTeM)],[Y1(indexM,mhighi)' fliplr(Y1(indexM,mlowi)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
plot(TsTeM,Y1(indexM,mi),'Color',color1,'LineWidth',lwidth1)
plot(TsTeM,Y2(indexM,mi),'Color',color2,'LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mlowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title('Investment','FontSize',fsize1)
set(gca,'FontSize',fsize1)
xlabel('quarter','FontSize',fsize1)

% 
% cd(graphpath)
% set(gcf, 'PaperPosition', [0 0 18 5]); %Position plot at left hand corner with width 5 and height 5.
% set(gcf, 'PaperSize', [18 5]);         %Set the paper to have width 5 and height 5.
% name1=strcat('baseline_M_C1.pdf');
% print(figure1, '-dpdf',name1)
% cd(defaultpath)

%% Figure 9

cd(datapath)
[Y1,X1]=xlsread('results.xlsx','unemp_norm','A1:T17');
[Y2,X2]=xlsread('results.xlsx','unemp_zlb','A1:T17');
cd(defaultpath)
figure2=figure();
hold on
h=fill([TsTeM fliplr(TsTeM)],[Y1(indexM,mhighi)' fliplr(Y1(indexM,mlowi)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
plot(TsTeM,Y1(indexM,mi),'Color',color1,'LineWidth',lwidth1)
plot(TsTeM,Y2(indexM,mi),'Color',color2,'LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mlowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title('Unemployment Rate','FontSize',fsize1)
set(gca,'FontSize',fsize1)
xlabel('quarter','FontSize',fsize1)

legend('CI Normal period','Normal','ZLB','CI ZLB period')
set(legend,'FontSize',fsize)

%% Figure 10
close all

figure2=figure();
cd(datapath)
[Y1,X1]=xlsread('results.xlsx','dlnpgdp_norm','A1:T17');
[Y2,X2]=xlsread('results.xlsx','dlnpgdp_zlb','A1:T17');
cd(defaultpath)

 subplot(1,2,1)
hold on
h=fill([TsTeM fliplr(TsTeM)],[Y1(indexM,mhighi)' fliplr(Y1(indexM,mlowi)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
plot(TsTeM,Y1(indexM,mi),'Color',color1,'LineWidth',lwidth1)
plot(TsTeM,Y2(indexM,mi),'Color',color2,'LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mlowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title('Cumulative Multiplier of Inflation','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)
 cd(datapath)
[Y1,X1]=xlsread('results.xlsx','dlncpitotal_norm','A1:T17');
[Y2,X2]=xlsread('results.xlsx','dlncpitotal_zlb','A1:T17');
cd(defaultpath)

subplot(1,2,2)
hold on
h=fill([TsTeM fliplr(TsTeM)],[Y1(indexM,mhighi)' fliplr(Y1(indexM,mlowi)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
plot(TsTeM,Y1(indexM,mi),'Color',color1,'LineWidth',lwidth1)
plot(TsTeM,Y2(indexM,mi),'Color',color2,'LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mlowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title('Cumulative Multiplier of CPI Inflation','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)
legend('CI Normal period','Normal','ZLB','CI ZLB period')
set(legend,'FontSize',fsize)
set(legend,'Location','northeast')
legend boxoff

figure1=figure();
cd(datapath)
[Y1,X1]=xlsread('results.xlsx','dlnF04pgdp_fw_norm','A1:T17');
[Y2,X2]=xlsread('results.xlsx','dlnF04pgdp_fw_zlb','A1:T17');
cd(defaultpath)
subplot(1,2,1)
hold on
h=fill([TsTe fliplr(TsTe)],[Y1(index,iryhighi)' fliplr(Y1(index,irylowi)')],face1);
set(h,'EdgeColor',face3,'LineStyle','-.')
plot(TsTe,Y1(index,iryi),'Color',color1,'LineWidth',lwidth1)
plot(TsTe,Y2(index,iryi),'Color',color2,'LineWidth',lwidth2)
plot(TsTe,Y2(index,irylowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTe,Y2(index,iryhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
% plot(TsTe,zeros(size(TsTe)),'--k','LineWidth',0.5)
hold off
axis tight
title('F_{t} \pi_{t,t+4}','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)
ylabel('% response','FontSize',fsize)


cd(datapath)
[Y1,X1]=xlsread('results.xlsx','dlnF04cpi_fw_norm','A1:T17');
[Y2,X2]=xlsread('results.xlsx','dlnF04cpi_fw_zlb','A1:T17');
cd(defaultpath)
subplot(1,2,2)
hold on
h=fill([TsTe fliplr(TsTe)],[Y1(index,iryhighi)' fliplr(Y1(index,irylowi)')],face1);
set(h,'EdgeColor',face3,'LineStyle','-.')
plot(TsTe,Y1(index,iryi),'Color',color1,'LineWidth',lwidth1)
plot(TsTe,Y2(index,iryi),'Color',color2,'LineWidth',lwidth2)
plot(TsTe,Y2(index,irylowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTe,Y2(index,iryhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
% plot(TsTe,zeros(size(TsTe)),'--k','LineWidth',0.5)
hold off
axis tight
title('F_{t} \pi^{CPI}_{t,t+4}','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)
ylabel('% response','FontSize',fsize)

figure4=figure();
cd(datapath)
[Y1,X1]=xlsread('results.xlsx','intrate0_norm','A1:T17');
[Y2,X2]=xlsread('results.xlsx','intrate0_zlb','A1:T17');
cd(defaultpath)
subplot(1,2,1)
hold on
h=fill([TsTe fliplr(TsTe)],[Y1(index,iryhighi)' fliplr(Y1(index,irylowi)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
plot(TsTe,Y1(index,iryi),'Color',color1,'LineWidth',lwidth1)
plot(TsTe,Y2(index,iryi),'Color',color2,'LineWidth',lwidth2)
plot(TsTe,Y2(index,irylowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTe,Y2(index,iryhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title('Short-term nominal rate','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)
ylabel('% response','FontSize',fsize)
 
 
cd(datapath)
[Y1,X1]=xlsread('results.xlsx','yield10_norm','A1:T17');
[Y2,X2]=xlsread('results.xlsx','yield10_zlb','A1:T17');
cd(defaultpath)

subplot(1,2,2)
hold on
h=fill([TsTe fliplr(TsTe)],[Y1(index,iryhighi)' fliplr(Y1(index,irylowi)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
plot(TsTe,Y1(index,iryi),'Color',color1,'LineWidth',lwidth1)
plot(TsTe,Y2(index,iryi),'Color',color2,'LineWidth',lwidth2)
plot(TsTe,Y2(index,irylowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTe,Y2(index,iryhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title('10-year nominal rate','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)
ylabel('% response','FontSize',fsize)
legend('CI Normal period','Normal','ZLB','CI ZLB period')
set(legend,'FontSize',fsize)

%% Figure 11
close all
cd(datapath)
[Y5,X5]=xlsread('results.xlsx','output_recessCAO','A1:T17');
cd(defaultpath)
figure1=figure();

subplot(1,2,1)
hold on
h=fill([TsTeM fliplr(TsTeM)],[Y5(indexM,lowmuslacki)' fliplr(Y5(indexM,highmuslacki)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
plot(TsTeM,Y5(indexM,muslacki),'Color',color1,'LineWidth',lwidth1)
plot(TsTeM,Y5(indexM,muexpi),'Color',color2,'LineWidth',lwidth2)
plot(TsTeM,Y5(indexM,lowmuexpi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTeM,Y5(indexM,highmuexpi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title('Cumulative Multiplier of Output: Expansion vs Recession','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)
legend('CI Recession','Recession','Expansion','CI Expansion')
set(legend,'FontSize',fsize)
set(legend,'Location','northwest')

cd(datapath)
[Y5,X5]=xlsread('results.xlsx','output_recessCAO_se','A1:T17');
Y5=Y5*(-1);
cd(defaultpath)

subplot(1,2,2)
hold on
h=fill([TsTeM fliplr(TsTeM)],[Y5(indexM,lowdiff95i)' fliplr(Y5(indexM,highdiff95i)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
h2=fill([TsTeM fliplr(TsTeM)],[Y5(indexM,lowdiff90i)' fliplr(Y5(indexM,highdiff90i)')],face2);
set(h2,'EdgeColor',face2)
plot(TsTeM,Y5(indexM,diffi),'k','LineWidth',lwidth2)
plot(TsTeM,zeros(size(TsTeM)),'--k','LineWidth',0.5)
hold off
title('Difference of Multiplier','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)
% legend('p-value')
set(legend,'FontSize',fsize)
set(legend,'Location','northwest')

%% Figure 12
close all
cd('Data')
[unemputil,label1] = xlsread('Japan_data.xlsx',2);
cd ..
figure1=figure();
plot(unemputil(3:end,3),unemputil(3:end,4),'-','Color',0.1*[1 1 1],'LineWidth',3) %,grid on
hold on
axis tight
plot([1995.75 1995.75],ylim,'k--','LineWidth',2) % zlb
for i=1:size(syear,1)
ShadePlotForEmpahsis(syear(i,:),'k',0.1);
end
title('Unemployment Rate ','FontSize',20)
set(gca,'FontSize',20);
box off

%% Figure 13
 
figure1=figure();
% subplot(2,1,1)
plot(unemputil(3:end,3),unemputil(3:end,5),'-','Color',0.1*[1 1 1],'LineWidth',3) %,grid on
hold on
axis tight
plot([1995.75 1995.75],ylim,'k--','LineWidth',2) % zlb
for i=1:size(syear,1)
ShadePlotForEmpahsis(syear(i,:),'k',0.1);
end
title('Labor Market Tightness','FontSize',20)
set(gca,'FontSize',20);
box off

%% Figure 14
close all
figure1=figure();
cd(datapath)
[Y1,X1]=xlsread('results.xlsx','taxrate_norm','A1:T17');
[Y2,X2]=xlsread('results.xlsx','taxrate_zlb','A1:T17');
cd(defaultpath)
hold on
h=fill([TsTeM fliplr(TsTeM)],[Y1(indexM,mhighi)' fliplr(Y1(indexM,mlowi)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
plot(TsTeM,Y1(indexM,mi),'Color',color1,'LineWidth',lwidth1)
plot(TsTeM,Y2(indexM,mi),'Color',color2,'LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mlowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title('Tax Rate','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)


%% Figure 15

cd(datapath)
[Y1,X1]=xlsread('results.xlsx','rinvgvt_norm','A1:T17'); % rgvt2_1test.xlsx if run on Mac
[Y2,X2]=xlsread('results.xlsx','rinvgvt_zlb','A1:T17');
[Y3,X3]=xlsread('results.xlsx','rconsgvt2_norm','A1:T17');
[Y4,X4]=xlsread('results.xlsx','rconsgvt2_zlb','A1:T17');

cd(defaultpath)
close all
figure1=figure();
subplot(1,2,1)
hold on
h=fill([TsTe fliplr(TsTe)],[Y1(index,iryhighi)' fliplr(Y1(index,irylowi)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
plot(TsTe,Y1(index,iryi),'Color',color1,'LineWidth',lwidth1)
plot(TsTe,Y2(index,iryi),'Color',color2,'LineWidth',lwidth2)
plot(TsTe,Y2(index,irylowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTe,Y2(index,iryhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title('IR of GI to G Shock','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)
ylabel('% response','FontSize',fsize)
% set(subplot(1,2,1),'Position',[0.05 0.07 0.4 0.8])
% set(subplot(1,2,2),'Position',[0.55 0.07 0.4 0.8])
subplot(1,2,2)
hold on
h=fill([TsTe fliplr(TsTe)],[Y3(index,iryhighi)' fliplr(Y3(index,irylowi)')],face1);
set(h,'EdgeColor',face3)
set(h,'LineStyle','-.')
plot(TsTe,Y3(index,iryi),'Color',color1,'LineWidth',lwidth1)
plot(TsTe,Y4(index,iryi),'Color',color2,'LineWidth',lwidth2)
plot(TsTe,Y4(index,irylowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTe,Y4(index,iryhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title('IR of GC to G Shock','FontSize',fsize)
set(gca,'FontSize',fsize)
xlabel('quarter','FontSize',fsize)
ylabel('% response','FontSize',fsize)

legend('CI Normal period','Normal','ZLB','CI ZLB period')
set(legend,'FontSize',fsize-3)
set(legend,'Location','northwest')


%% Figure A1
cd('Data/')
[num,txt,raw] = xlsread('Japan_data.xlsx',1);
cd(defaultpath)
syear=[ ...
       1980 1983 ; ...
       1985.25 1986.75 ; ...
       1991 1993.75 ; ...
       1997.25 1999 ; ...
       2000.75 2002 ; ...
       2008 2009 ; ...
       2012.25 2012.75 ; ...
       ];
   close all
num1(:,7)=(num(:,7)-lagmatrix(num(:,7),4));
num1(:,8)=num(:,8)-lagmatrix(num(:,8),4);
num1(:,1)=exp(num(:,8))./exp(num(:,5));
num1(:,2)=exp(num(:,7))./exp(num(:,5));

figure()
subplot(2,1,1)
hold on
plot(num(Ti,3),num1(Ti,8),'--r','LineWidth',3.5) %,grid on
plot(num(Ti,3),num1(Ti,7),'-','MarkerSize',5,'Color',0.1*[1 1 1],'LineWidth',3)
axis tight
plot([1995.75 1995.75],ylim,'k--','LineWidth',2) % zlb
for i=1:size(syear,1)
ShadePlotForEmpahsis(syear(i,:),'k',0.1);
end
title('Real public consumption and investment growth rate ','FontSize',20)
set(gca,'FontSize',20);
box off

subplot(2,1,2)
hold on
plot(num(Ti,3),num1(Ti,1),'--r','LineWidth',2.5) %,grid on
plot(num(Ti,3),num1(Ti,2),'-','MarkerSize',5,'Color',0.1*[1 1 1],'LineWidth',3)
axis tight
plot([1995.75 1995.75],ylim,'k--','LineWidth',2) % zlb
for i=1:size(syear,1)
ShadePlotForEmpahsis(syear(i,:),'k',0.1);
end
box off
title('Share of public consumption and investment in output','FontSize',20)
set(gca,'FontSize',20);
legend('Public Investment','Public Consumption') %,'Consumption')
set(legend,'Location','SouthWest')

%% Figure A5
close all
cd(datapath)
[Y1b,X1b]=xlsread('results.xlsx','output_norm','A1:T17'); % rgvt2_1test.xlsx if run on Mac
[Y2b,X2b]=xlsread('results.xlsx','output_zlb','A1:T17');

extravar={'PCO','PWO'};
extravarname={'Add Public Construction Orders','Add Public Work Orders'};
NN=length(extravar);
prename='output_norm';
prename2='output_zlb';
figure2=figure();
for i=1:NN
    cd(datapath)
sheetname1=strcat(prename,extravar(i));
sheetname2=strcat(prename2,extravar(i));
[Y1,X1]=xlsread('results.xlsx',char(sheetname1),'A1:T17'); % rgvt2_1test.xlsx if run on Mac
[Y2,X2]=xlsread('results.xlsx',char(sheetname2),'A1:T17');

cd(defaultpath)
subplot(1,2,i)
hold on
h=fill([TsTeM fliplr(TsTeM)],[Y1(indexM,mhighi)' fliplr(Y1(indexM,mlowi)')],face1);
set(h,'EdgeColor',face3,'LineStyle','-.')
plot(TsTeM,Y1(indexM,mi),'Color',color1,'LineWidth',lwidth1)
plot(TsTeM,Y2(indexM,mi),'Color',color2,'LineWidth',lwidth2)
plot(TsTeM,Y2(indexM,mlowi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
plot(TsTeM,Y1b(indexM,mi),'k-.','LineWidth',lwidth2)
plot(TsTeM,Y2b(indexM,mi),'k+-','LineWidth',lwidth2-0.4)
plot(TsTeM,Y2(indexM,mhighi),'Color',color2,'LineStyle','--','LineWidth',lwidth2)
hold off
axis tight
title( extravarname(i),'FontSize',fsize1)
set(gca,'FontSize',fsize1)
xlabel('quarter','FontSize',fsize1)
end
legend('CI Normal period','Normal','ZLB','CI ZLB period','Baseline normal','Baseline ZLB')
set(legend,'FontSize',fsize1)
set(legend,'Location','northeast')


