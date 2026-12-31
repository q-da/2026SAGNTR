function X = load_pool(dataDir,name,ids,permutation,truth)
% Match the original source-file orientation and normalization.
names = ["COIL20","ORL","PIE","GT","JAFFE","UMIST","YALE","MNIST"];
files = ["COIL20","ORL_32x32","PIE_pose27","GT","JAFFE","UMIST","Yale_32x32","mnist"];
if ismember(name,names)
    raw = load(fullfile(dataDir,'old8',files(names==name)+".mat"),'fea','gnd');
    labels = raw.gnd;
else
    folder = "fashion_mnist";
    if name=="CIFAR10-gray", folder = "cifar10_gray"; end
    raw = load(fullfile(dataDir,'new',folder,'data.mat'),'fea');
    y = load(fullfile(dataDir,'new',folder,'labels.mat'),'gnd');
    labels = y.gnd;
end
F = double(raw.fea);
if name=="JAFFE", F = unitRows(F); end
if any(name==["JAFFE","UMIST"]), F = F'; end
assert(size(F,1)==numel(labels),'Unexpected source orientation.');
F = F(ids,:);
if ~any(name==["JAFFE","MNIST"]), F = unitRows(F); end
[~,~,y] = unique(reshape(labels(ids),[],1));
assert(isequal(y(permutation),truth),'Source labels differ from the paper split.');
s = sqrt(size(F,2));
X = reshape(full(F(permutation,:)'),s,s,[]);
end

function X = unitRows(X)
d = max(1e-14,full(sum(X.^2,2))).^(-0.5);
X = spdiags(d,0,numel(d),numel(d))*X;
end
