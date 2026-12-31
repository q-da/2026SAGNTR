function [H,model] = sagntr(X,labels,r,K,lambda,refine,seed,resetStream)
%SAGNTR Fit a third-order nonnegative tensor ring with partially known labels.
% X is height x width x images. Labels use 0 for unknown, 1:c otherwise.
% H is in input order. The first two cores define a shared spatial basis.
% resetStream reproduces a historical difference in benchmark initialization.
if nargin < 8, resetStream = true; end
if nargin < 7, seed = 11; end
if nargin < 6, refine = true; end
validateattributes(X,{'double'},{'real','finite','nonnegative','3d','nonempty'});
[h,w,n] = size(X);
labels = labels(:);
validateattributes(labels,{'numeric'},{'integer','nonnegative','finite','numel',n});
c = double(max(labels));
validateattributes(r,{'double'},{'integer','row','numel',3,'>',1,'finite'});
assert(c >= 2 && c < n && r(1)*r(3)==c,'Require r1*r3 = number of classes.');
validateattributes(K,{'double'},{'scalar','integer','positive','<=',n-2});
validateattributes(lambda,{'double'},{'scalar','finite','nonnegative'});
l = nnz(labels);
assert(l<n && all(ismember(1:c,labels)),'Label each class and leave at least one image unlabeled.');
known = find(labels);
[~,idx] = sort(labels(known));
order = [known(idx); find(labels==0)];
X = X(:,:,order);
pixels = reshape(X,h*w,n);
state = rng;
restore = onCleanup(@()rng(state));
rng(seed,'twister');
% Consume the draws used by the paper's balanced split generator.
if mod(n,c)==0
    for j=1:c, randperm(n/c); end
end
[W,info] = sagfix.neighbors(pixels,c,K);
assert(info.ok,'Initial graph did not reach the required component count and nullity.');
W0 = W;
B = double(labels(order(1:l)) == (1:c));
if refine, W(1:l,1:l) = B*B'; end
P = blkdiag(B,eye(n-l));
cores = {rand(r(1),h,r(2)); rand(r(2),w,r(3)); rand(r(3),n,r(1))};
if resetStream, rng(seed,'twister'); end
[Z,cores,trace] = sagfix.fit(X,cores,P,W,lambda);
H = zeros(n,c);
H(order,:) = Z;
cores{3} = cores{3}(:,orderInverse(order),:);
model = struct('cores',{cores},'objective',trace,'initialGraph',info,...
    'order',order,'map',P,'weights',W,'initialWeights',W0);
end

function inverse = orderInverse(order)
inverse = zeros(size(order));
inverse(order) = 1:numel(order);
end
