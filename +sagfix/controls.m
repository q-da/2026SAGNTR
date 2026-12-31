function [names,features] = controls(images,d,model,seed,reset)
% Reuse the same initial cores, graph and random stream for each control.
state = rng;
restore = onCleanup(@()rng(state));
s = size(images,1);
n = size(images,3);
X = reshape(images,[],n);
c = d.labeled/3;
rng(seed,'twister');
for j=1:c, randperm(n/c); end
C = {rand(d.r1,s,d.r2);rand(d.r2,s,d.r3);rand(d.r3,n,d.r1)};
if reset, rng(seed,'twister'); end
initial = rng;
names = ["SAGNTR","NoGraph","NoLabel","Fixed","SAGNMF"];
if d.refine, names = [names,"NoRefine","NoMap"]; end
features = cell(size(names));
for j=2:numel(names)
    rng(initial);
    W = model.weights;
    P = sparse(model.map);
    lambda = d.lambda;
    m = 3;
    switch names(j)
        case "NoGraph"
            W = zeros(n);
            lambda = 0;
        case "NoLabel"
            W = model.initialWeights;
            P = speye(n);
            m = 1;
        case "Fixed"
            q = sum(X.^2,1);
            dist = q'+q-2*(X'*X);
            dist(1:n+1:end) = Inf;
            [~,idx] = sort(dist,2);
            W = zeros(n);
            W(sub2ind([n n],repmat((1:n)',1,d.K),idx(:,1:d.K))) = 1;
            W = max(W,W');
            if d.refine
                l = d.labeled;
                W(1:l,1:l) = model.weights(1:l,1:l);
            end
        case "NoRefine"
            W = model.initialWeights;
        case "NoMap"
            P = speye(n);
            m = 1;
    end
    B = rand(s*s,c);
    A = abs(randn(size(P,2),c));
    if names(j)=="SAGNMF"
        features{j} = sagfix.matrix_pa(X,P,W,lambda,B,A);
    else
        Q = P'*(spdiags(sum(W,2),0,n,n)-sparse(W))*P;
        features{j} = sagfix.compressed(X,C,P,Q,norm(full(Q),2),m,lambda,A);
    end
end
end
