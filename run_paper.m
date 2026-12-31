function scores = run_paper(name,seed,dataDir,ablate)
%RUN_PAPER Refit one archived split. No files are overwritten.
home = fileparts(mfilename('fullpath'));
if nargin<1, name="MNIST"; end
if nargin<2, seed=11; end
if nargin<3, dataDir=fullfile(home,'data'); end
if nargin<4, ablate=false; end
name = string(name);
cfg = readtable(fullfile(home,'settings.csv'),'TextType','string');
d = cfg(cfg.dataset==name,:);
assert(height(d)==1,'Use a dataset name from settings.csv.');
assert(ismember(seed,[11 101 202 303 404 505 606 707 808 909]),'Unknown split.');
ids = readmatrix(fullfile(home,'protocol',name+"_source.csv"));
split = readmatrix(fullfile(home,'protocol',name+"_"+seed+"_split.csv"));
n = d.labeled+d.evaluated;
assert(isequal(sort(split(:,1)),(1:n)'));
X = sagfix.load_pool(dataDir,name,ids,split(:,1),split(:,2));
labels = split(:,2);
l = d.labeled;
labels(l+1:end) = 0;
r = [d.r1 d.r2 d.r3];
reset = ~any(name==["Fashion-MNIST","CIFAR10-gray"]);
[H,model] = sagntr(X,labels,r,d.K,d.lambda,logical(d.refine),seed,reset);
assert(isequal(model.order,(1:n)'));
methods = "SAGNTR";
features = {H};
if ablate
    [methods,features] = sagfix.controls(X,d,model,seed,reset);
    features{1} = H;
end
reference = readtable(fullfile(home,'results','runs.csv'),'TextType','string');
values = zeros(numel(methods),4);
for j=1:numel(methods)
    v = sagfix.score(features{j}(l+1:end,:),split(l+1:end,2),l/3,seed);
    row = reference(reference.dataset==name & reference.seed==seed & reference.method==methods(j),:);
    assert(height(row)==1);
    values(j,:) = [v max(abs(v-[row.ACC row.NMI row.PUR]))];
end
scores = array2table(values,'VariableNames',{'ACC','NMI','PUR','maxAbsDiff'},'RowNames',cellstr(methods));
if any(scores.maxAbsDiff>1e-7)
    warning('Scores differ from archived results. Check source ordering and numerical environment.');
end
end
