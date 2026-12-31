function [H,it,ob]=compressed(X,cores,P,Q,qnorm,m,lambda,A)
% Three cores. Contract X*H once per sweep for both spatial updates.
[a,s,b]=size(cores{1});z=size(cores{2},3);c=a*z;
F=reshape(cores{1},a*s,b);G=reshape(cores{2},b,s*z);
H=reshape(permute(cores{3},[2 1 3]),size(X,2),[]);
F0=F;G0=G;A0=A;al0=0;al1=1;prev=0;
D=P'*P;X2=sum(X(:).^2);
C=X*H;HH=H'*H;
for it=1:100
 beta=(al0-1)/al1;
 R=reshape(permute(reshape(C,s,s,z,a),[4 1 2 3]),s*a,s*z);
 S=reshape(permute(reshape(HH,z,a,z,a),[2 4 1 3]),a*a,z*z);
 V=reshape(permute(reshape(G,b,s,z),[1 3 2]),b*z,s);
 T=reshape(permute(reshape(V*V',b,z,b,z),[2 4 1 3]),z*z,b*b);
 Gram=reshape(permute(reshape(S*T,a,a,b,b),[1 3 2 4]),a*b,a*b);
 Y=F+beta*(F-F0);F0=F;
 Y1=reshape(permute(reshape(Y,a,s,b),[2 1 3]),s,a*b);
 grad=reshape(permute(reshape(Y1*Gram,s,a,b),[2 1 3]),a*s,b)-R*G';
 F=max(0,Y-grad/max(norm(Gram,2),realmin));
 V=reshape(permute(reshape(F,a,s,b),[1 3 2]),a*b,s);
 T=reshape(permute(reshape(V*V',a,b,a,b),[2 4 1 3]),b*b,a*a);
 Gram=reshape(permute(reshape(T*S,b,b,z,z),[1 3 2 4]),b*z,b*z);
 Y=G+beta*(G-G0);G0=G;
 Y2=reshape(permute(reshape(Y,b,s,z),[2 1 3]),s,b*z);
 grad=reshape(permute(reshape(Y2*Gram,s,b,z),[2 1 3]),b,s*z)-F'*R;
 G=max(0,Y-grad/max(norm(Gram,2),realmin));
 U=reshape(permute(reshape(F*G,a,s,s,z),[2 3 4 1]),s*s,c);
 Y=A+beta*(A-A0);A0=A;
 UU=U'*U;L=m*norm(UU,2)+lambda*qnorm;
 A=sagfix.project(Y,D,Q,U,P,X',lambda,L);
 H=P*A;C=X*H;HH=H'*H;
 obj=(X2-2*sum(U(:).*C(:))+sum(HH(:).*UU(:))+lambda*sum(sum(A.*(Q*A))))/2;
 ob(it)=obj; if it==1 || it==100 || abs(obj-prev)<1e-5*obj, direct=(norm(X-U*H(:,1:c)','fro')^2+lambda*sum(sum(A.*(Q*A))))/2;assert(abs(obj-direct)<1e-7*max(1,direct));end; if abs(obj-prev)<1e-5*obj,break;end
 prev=obj;al0=al1;al1=(1+sqrt(1+4*al0^2))/2;
end
end
