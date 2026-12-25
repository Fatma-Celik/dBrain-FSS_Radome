% Adım 1: CST'yi aç, projeyi yükle, bir parametreyi oku
proje = 'C:\projs\CST_Modeling\Singh_Kare_Yarik.cst';

cst = actxserver('CSTStudio.Application');        % CST'ye bağlan
invoke(cst, 'OpenFile', proje);                   % projeyi aç
mws = invoke(cst, 'Active3D');                    % açık projenin kontrol nesnesi

p = invoke(mws, 'RestoreDoubleParameter', 'p');   % 'p' parametresini oku
fprintf('p = %.2f mm\n', p);