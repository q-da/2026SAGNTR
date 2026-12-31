function scores = run_budget(name,m,seed,dataDir)
%RUN_BUDGET Refit the fixed-evaluation supervision experiment (Tables 15-16).
home = fileparts(mfilename('fullpath'));
if nargin<1, name="YALE"; end
if nargin<2, m=3; end
if nargin<3, seed=33001; end
if nargin<4, dataDir=fullfile(home,'data'); end
state = rng;
restore = onCleanup(@()rng(state));
name = string(name);
cfg = readtable(fullfile(home,'settings.csv'),'TextType','string');
d = cfg(cfg.dataset==name,:);
assert(height(d)==1 && ismember(seed,33001:33010));
read = @(suffix) readmatrix(fullfile(home,'protocol',name+suffix+".csv"));
ids = read("_source");
base = read("_11_split");
truth = zeros(numel(ids),1);
truth(base(:,1)) = base(:,2);
X = sagfix.load_pool(dataDir,name,ids,(1:numel(ids))',truth);
pool = read("_A");
test = read("_B");
assert(ismember(m,[1 2 3 5 10]) && m<size(pool,1),'Unsupported label budget.');
n = numel(ids); c = d.labeled/3; l = m*c;
X = reshape(X,[],n);
[W,info] = sagfix.neighbors(X,c,d.K);
assert(info.ok);
rng(seed,'twister');
for j=1:c, pool(:,j) = pool(randperm(size(pool,1)),j); end
a = pool(1:m,:);
v = pool(m+1:end,:);
order = [a(:);v(:);test(:)];
assert(isequal(sort(order),(1:n)') && isequal(truth(a(:)),repelem((1:c)',m)));
W = W(order,order);
if d.refine, W(1:l,1:l) = kron(eye(c),ones(m)); end
P = blkdiag(kron(speye(c),ones(m,1)),speye(n-l));
Q = P'*(spdiags(sum(W,2),0,n,n)-sparse(W))*P;
X = X(:,order);
s = sqrt(size(X,1));
r = [d.r1 d.r2 d.r3];
% Reproduce the historical initial last core, before the rank update.
old = r;
switch name
    case "GT", old = [5 2 10];
    case "MNIST", old = [2 2 5];
    case "Fashion-MNIST", old = [10 2 1];
    case "CIFAR10-gray", old = [5 2 2];
end
rng(seed,'twister');
for j=1:c, randperm(n/c); end
initial = rng;
rand(old(1),s,old(2)); rand(old(2),s,old(3));
H0 = reshape(permute(rand(old(3),n,old(1)),[2 1 3]),n,c);
if ~any(name==["Fashion-MNIST","CIFAR10-gray"]), rng(seed,'twister'); end
B = rand(s*s,c);
A = abs(randn(n-l+c,c));
rng(initial);
C = {rand(r(1),s,r(2));rand(r(2),s,r(3));permute(reshape(H0,n,r(3),r(1)),[2 1 3])};
H = sagfix.compressed(X,C,P,Q,norm(full(Q),2),m,d.lambda,A);
J = sagfix.matrix_pa(X,P,W,d.lambda,B,A);
ix = numel(pool)+1:n;
values = [sagfix.score(H(ix,:),truth(test(:)),c,seed); sagfix.score(J(ix,:),truth(test(:)),c,seed)];
ref = readtable(fullfile(home,'results','supervision.csv'),'TextType','string');
methods = ["SAGNTR","SAGNMF"];
for j=1:2
    row = ref(ref.dataset==name & ref.m==m & ref.seed==seed & ref.method==methods(j),:);
    values(j,4) = max(abs(values(j,1:3)-[row.ACC row.NMI row.PUR]));
end
scores = array2table(values,'VariableNames',{'ACC','NMI','PUR','maxAbsDiff'},'RowNames',cellstr(methods));
if any(scores.maxAbsDiff>1e-7), warning('Scores differ from the archive.'); end
end
