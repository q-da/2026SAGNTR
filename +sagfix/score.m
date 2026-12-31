function scores = score(H,y,c,seed)
% Rows are evaluated images only. Return ACC, NMI and purity in percent.
state = rng;
restore = onCleanup(@()rng(state));
rng(seed,'twister');
pred = kmeans(H,c,'Replicates',1,'MaxIter',20,'Options',statset('UseParallel',false));
counts = accumarray([y(:),pred(:)],1,[c c]);
pairs = matchpairs(-counts,1);
acc = sum(counts(sub2ind([c c],pairs(:,1),pairs(:,2))))/numel(y);
purity = sum(max(counts,[],1))/numel(y);
p = counts/numel(y);
rows = sum(p,2); cols = sum(p,1);
independent = rows*cols;
positive = p>0;
mi = sum(p(positive).*log2(p(positive)./independent(positive)));
entropyOf = @(x) -sum(x(x>0).*log2(x(x>0)));
scores = 100*[acc,mi/max(entropyOf(rows),entropyOf(cols)),purity];
end
