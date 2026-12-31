function results = run_suite(names,seeds,dataDir,ablate)
%RUN_SUITE Run a set of main comparisons and save a new CSV per invocation.
home = fileparts(mfilename('fullpath'));
cfg = readtable(fullfile(home,'settings.csv'),'TextType','string');
if nargin<1 || isempty(names), names=cfg.dataset; end
if nargin<2 || isempty(seeds), seeds=[11 101 202 303 404 505 606 707 808 909]; end
if nargin<3, dataDir=fullfile(home,'data'); end
if nargin<4, ablate=false; end
folder = fullfile(home,'output');
if ~isfolder(folder), mkdir(folder); end
dest = [tempname(folder) '.csv'];
fprintf('Writing scores to %s\n',dest);
results = table;
for name = reshape(string(names),1,[])
    for seed = reshape(seeds,1,[])
        t = run_paper(name,seed,dataDir,ablate);
        t.method = string(t.Properties.RowNames);
        t.Properties.RowNames = {};
        t.dataset = repmat(name,height(t),1);
        t.seed = repmat(seed,height(t),1);
        results = [results;t]; %#ok<AGROW>
        writetable(results,dest);
    end
end
end
