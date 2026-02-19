% Code for making some basic numebrs/figuresd for 
% 'Lack of reviewers is threatening the robustness of the neuroscience
% literature', essay for the transmitter, ~3/2026
%
% jakob voigts

Npapers=10000;

baseline_grid=linspace(0,100,100);
biased_grid=linspace(1,100,100);
p_2of3_grid=zeros(numel(baseline_grid),numel(biased_grid));

% for flexibility, lets just explicitly write out the whole review process here
for i_base=1:numel(baseline_grid)
    for i_biased=1:numel(biased_grid)
        P_baseline=baseline_grid(i_base)./100;
        P_biased=biased_grid(i_biased)./100;
        prop_twobiased=zeros(1,Npapers);
        for i=1:Npapers
            biased_reviewer=zeros(1,3);
            for j=1:3

                has_reviewer=0;
                while has_reviewer==0

                    if rand<P_biased  % does biased person see it?
                        has_reviewer=1;
                        biased_reviewer(j)=1;

                    else  % does non-biased person see it?
                        if rand<=P_baseline
                            biased_reviewer(j)=0;
                            has_reviewer=1;
                        end
                    end
                end

                %  biased_reviewer(j)=rand<0.5;
            end
            prop_twobiased(i)=sum(biased_reviewer)>=2; % for this paper
        end
        mean(prop_twobiased);
        p_2of3_grid(i_base,i_biased)=mean(prop_twobiased);
    end
    imagesc(biased_grid,baseline_grid,p_2of3_grid);
    drawnow;
end

%% make figure
figure(2);
clf;
subplot(211);
imagesc(biased_grid,baseline_grid,p_2of3_grid); hold on;

level_lines=[];
for i=1:numel(baseline_grid)
    level_lines(i)=min(find(p_2of3_grid(i,:)>0.5));
end
plot(level_lines,baseline_grid,'r');
daspect([1 1 1]);

%imcontour(p_screwed_grid,10)

ylabel('baseline review prob');
xlabel('proportion biased reviewers')

subplot(212); hold on;
%plot(mean(p_screwed_grid(:,4:6)'),'k');
%plot(mean(p_screwed_grid(:,5:10)'),'g');

plot((p_2of3_grid(:,15)),'b'); % simulation result

%plot(mean(p_screwed_grid(:,20:30)'),'r');

% also do analytical result, should be about the same here
x=0.15;
b=([1:100]-1)./100;
p_b= x./(x+((1-x)*b));
plot([1:100], 1-binocdf(1, 3, p_b) ,'r','LineWidth',2);

plot([1:100], p_b  ,'k','LineWidth',2);
yline(0.5)

legend('If 15% of reviewers are biased','Via formula','P(biased|reviews)')
xlabel('baseline review probability');
ylabel('proportion of reviews with 2/3 biased');
grid on;
set(gcf,'Color','white')


%% simulate feedback effect?
% here we can play around with what happens when unbiased reviewers are
% influenced by existing literature. this requires many assumptions, and is
% probably unrealistic except in cases of e.g. technical procedures that
% dont get much thought


figure(1);

p_screwed_grid_all=[];
for repeat=1
    clf;

    p_2of3_grid=[]


    Npapers_existing=50;
    Npapers_new=100;

    for i_base=1:numel(baseline_grid)
        for i_biased=1:numel(biased_grid)

            %%
            P_baseline=baseline_grid(i_base)./100;
            P_biased=biased_grid(i_biased)./100;
            %%
            paper_wrong=zeros(1,Npapers_new);
            prop_twobiased=zeros(1,Npapers_new);
            for i=1:Npapers_new
                biased_reviewer=zeros(1,3);
                for j=1:3

                    has_reviewer=0;
                    while has_reviewer==0

                        if rand<P_biased  % does biased person see it?
                            has_reviewer=1;
                            biased_reviewer(j)=1;

                        else  % does normal person see it?
                            if rand<=P_baseline

                                % now theres a chance that the unbiased
                                % reviewer is affected by existing literature
                                if rand < (sum(paper_wrong)./ (i + Npapers_existing));
                                    biased_reviewer(j)=1;
                                else
                                    biased_reviewer(j)=0;
                                end
                                has_reviewer=1;
                            end
                        end
                    end

                    %  biased_reviewer(j)=rand<0.5;
                end
                prop_twobiased(i)=sum(biased_reviewer)>=2; % for this paper

                paper_wrong(i)=sum(biased_reviewer)>=2;

            end
            mean(prop_twobiased);
            p_2of3_grid(i_base,i_biased)=mean(prop_twobiased);
            % plot(paper_wrong)
        end
        imagesc(biased_grid,baseline_grid,p_2of3_grid);
        drawnow;
    end
    if repeat==1
        p_screwed_grid_all=p_2of3_grid;
    else
        p_screwed_grid_all=p_screwed_grid_all+p_2of3_grid;
    end
end
p_screwed_grid_all=p_screwed_grid_all./repeat;
%%
figure(3);
clf;
subplot(211);
imagesc(biased_grid,baseline_grid,p_screwed_grid_all); hold on;

level_lines=[];
for i=1:numel(baseline_grid)
    level_lines(i)=min(find(p_screwed_grid_all(i,:)>0.5));
end
plot(level_lines,baseline_grid,'r');
daspect([1 1 1]);

%imcontour(p_screwed_grid,10)

ylabel('baseline review prob');
xlabel('proportion biased reviewers')

subplot(212); hold on;
%plot(mean(p_screwed_grid_all(:,11:12)'),'k');
plot(mean(p_screwed_grid_all(:,14:16)'),'g');
%plot(mean(p_screwed_grid_all(:,10:20)'),'b');
plot(mean(p_screwed_grid_all(:,20:30)'),'r');
legend('1-5%','If 5-10% of reviewers are biased','If 10-20% of reviewers are biased','If 20-30% of reviewers are biased')
xlabel('baseline review probability');
ylabel('Proportion affected papers at N=1000');
grid on;

