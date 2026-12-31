function [W,info,S]=neighbors(X,c,k)
% Nie adaptive neighbors. Keep directed simplex weights separate from W.
n=size(X,2); assert(k>=1 && k+2<=n && c>=1 && c<n);
q=sum(X.^2,1);D=max(0,q'+q-2*(X'*X));D(1:n+1:end)=Inf;
[di,ix]=sort(D,2);di=di(:,1:k+1);ix=ix(:,1:k);
gap=max(0,di(:,end)-di(:,1:k));r=mean(sum(gap,2))/2;
assert(r>0&&isfinite(r),'Degenerate distance scale');
alpha=r; weights=gap./max(sum(gap,2),eps);
weights(sum(gap,2)==0,:)=1/k;
idx=sub2ind([n n],repmat((1:n)',1,k),ix);
S=zeros(n);S(idx)=weights;W=(S+S')/2;
[F,~]=sagfix.spectrum(diag(sum(W,2))-W,c);
info.support=max(conncomp(graph(sparse(W))));
info.ok=false;
for iter=1:30
 df=zeros(n,k);
 for j=1:k
  df(:,j)=sum((F-F(ix(:,j),:)).^2,2);
 end
 z=-(di(:,1:k)+alpha*df)/(2*r);
 % Row-wise Euclidean projection onto the simplex.
 z=z-max(z,[],2);u=sort(z,2,'descend');
 th=(cumsum(u,2)-1)./(1:k);
 rho=sum(u>th,2);
 theta=th(sub2ind([n k],(1:n)',rho));
 weights=max(z-theta,0);
 assert(max(abs(sum(weights,2)-1))<1e-9);
 S(idx)=weights;W=(S+S')/2;
 [Fnew,e]=sagfix.spectrum(diag(sum(W,2))-W,c);
 cc=max(conncomp(graph(sparse(W))));
 tol=max(1e-11,n*eps(max(abs(e))));
 nz=sum(abs(e)<=tol);
 if cc==c && nz==c
  info.ok=true;break
 elseif cc<c
  alpha=2*alpha;F=Fnew;
 elseif cc>c
  alpha=alpha/2;
 else
  alpha=2*alpha;F=Fnew;
 end
end
info.iter=iter;info.cc=cc;info.zeros=nz;info.ec=e(c);info.ec1=e(c+1);
info.rowerr=max(abs(sum(S,2)-1));
if ~info.ok
 warning('sagfix:RankTarget','Target %d, components %d, numerical nullity %d after %d steps',c,cc,nz,iter)
end
end
