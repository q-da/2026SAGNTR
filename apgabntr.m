function [U,V,core1,ob,iter]=apgabntr(X,TY,core0,opt,A,W,l,P)
k=opt.k;
alpha0=opt.alpha0;
alpha1=opt.alpha1;
eps=opt.eps;
Maxiter=opt.Maxiter;
lambda=opt.lambda;

%
d=size(X,1);
n=size(X,2);
%通过LS计算LD和L
L=A-W;

%
% init
U=rand(d,k);
%V=rand(k,n);
Z = abs(randn(n+k-l, k));
%S = rand(k, k);
S = eye(k);
V=P*Z;

sizecore0=size(core0,1);%将X分解为三阶张量的个数，这个数等于张量X的阶数
%core1=cell(sizecore0,1);
core1=core0;
sg=cell(sizecore0,1);%用来存储每个因子张量的size
for k1=1:sizecore0
    sg{k1,1}=size(core0{k1,1});
end
G22=cell(sizecore0,1);%用来存储将每个因子张量进行mode-2展开
for k2=1:sizecore0
    G22{k2,1}=classical_mode_unfolding(core1{k2,1}, 2);
end
G20=G22;
U0=U;
S0=S;
Z0=Z;
P0=P;
Xmod=cell(sizecore0,1);%用于存储将张量X进行不同方向展开的结果
for k3=1:sizecore0
    Xmod{k3,1}=mode_unfolding(TY,k3);
end
Y=Xmod{sizecore0,1}';

GK4=cell(sizecore0,1);
GGK=cell(sizecore0,1);
NGGK=zeros(sizecore0,1);
Y1=cell(sizecore0,1);
obj0=0;
ob=zeros(Maxiter+1,1);
ob(1)=objapggntrr(TY,core1,L,lambda);
for t=1:Maxiter
    for k4=1:sizecore0

        GK4{k4,1}=subchain_matrix(core1, k4);
        GGK{k4,1}=GK4{k4,1}'*GK4{k4,1};
        if k4==sizecore0
            U=GK4{k4,1};
            YZ=Z+(alpha0-1)/alpha1*(Z-Z0);

            Z0=Z;

            Lz=norm(P'*P,2)*norm(U'*U,2)+lambda*norm(P'*L*P,2);

            Z=YZ-1/Lz*(P'*P*YZ*U'*U-P'*Xmod{k4,1}*U+lambda*P'*L*P*Z);

            V=P*Z;
            %V1=V*S;
            G22{k4,1}=V;
        else
            Y1{k4,1}=G22{k4,1}+(alpha0-1)/alpha1*(G22{k4,1}-G20{k4,1});
            G20{k4,1}=G22{k4,1};
            NGGK(k4,1)=norm(GGK{k4,1},2);
            G22{k4,1}=Y1{k4,1}-1/NGGK(k4,1)*(Y1{k4,1}*GGK{k4,1}-Xmod{k4,1}*GK4{k4,1});
        end
        G22{k4,1}=max(0,G22{k4,1});
        core1{k4,1}=classical_mode_folding(G22{k4,1},2,sg{k4,1});

    end

    %更新alpha
    alpha0=alpha1;
    alpha1=(1+sqrt(4*alpha0^2+1))/2;


    if mod(t, 300) == 0
        disp(['start',' sv']);
        [~, S, ~] = CAN3(V', k, 3);


        [~, indx]=sort(S,'descend');%每一列欧氏距离从大到小排
        IN=(0:1:n-1)*n;
        MIN=repmat(IN,n,1);
        Ind=indx+MIN;
        IND=Ind(1:1,:);
        % S0(IND(:))=S(IND(:));
        W(IND(:))=max(S(IND(:)),W(IND(:)));

        S0=zeros(size(W));
        [~, indx]=sort(S,'descend');%每一列欧氏距离从大到小排
        IN=(0:1:n-1)*n;
        MIN=repmat(IN,n,1);
        Ind=indx+MIN;
        IND=Ind(1:5,:);
        S0(IND(:))=W(IND(:));
        W=max(S0,S0');




        L=diag(sum(W))-W;
    end

    %停止条件
    obj1=objapggntrr(TY,core1,L,lambda);
    ob(t+1)=obj1;
    err1=abs((obj1-obj0));
    disp(['the ', num2str(t), ' obj is ', num2str(ob(t)) , ' cost is ', num2str(err1)]);
    if err1/obj1<eps
        break;
    else
        obj0=obj1;
    end
end
iter=t;
end