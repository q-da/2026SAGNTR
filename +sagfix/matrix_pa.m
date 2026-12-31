function [H,it,first,last]=matrix_pa(X,P,W,lambda,B,A)
% X pixels by images. Min 0.5||X-B(PA)'||^2 + lambda/2 tr(A'P'LP A).
assert(norm(W-W','fro')<1e-9*max(1,norm(W,'fro')));
G=P'*P; Q=P'*(diag(sum(W,2))-W)*P;
qnorm=norm(full(Q),2); Q=sparse(Q); gnorm=max(diag(G));
F=X*P; A0=A; B0=B; a0=0;a1=1;prev=0;
for it=1:100
 beta=(a0-1)/a1;
 Y=B+beta*(B-B0); B0=B;
 C=A'*(G*A);
 B=max(0,Y-(Y*C-F*A)/max(norm(C,2),eps));
 Y=A+beta*(A-A0); A0=A;
 D=B'*B;
 A=max(0,Y-(G*Y*D-F'*B+lambda*(Q*Y))/max(gnorm*norm(D,2)+lambda*qnorm,eps));
 H=P*A;
 last=(norm(X-B*H','fro')^2+lambda*sum(sum(A.*(Q*A))))/2;
 if it==1,first=last;end
 if abs(last-prev)<1e-5*last,break;end
 prev=last;a0=a1;a1=(1+sqrt(4*a0^2+1))/2;
end
assert(all(isfinite(H(:)))&&min(H(:))>=0);
end
