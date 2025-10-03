# Lista todos as maquinas virtuais
wsl --list --verbose

# Remover a instância antiga
wsl --unregister [nome-da-instância]

# Acessar a unidade interna do wsl. 
\\wsl$\[nome-da-instância]

# Fazer backup da instancia
wsl --export [nome-da-instância] C:\wsl\backup_instancia.tar

# Importar um backup
wsl --import [nome-da-instância] C:\wsl\[pasta-da-instancia] C:\wsl\backup_instancia.tar --version 2

# Dentro do próprio WSL
O filesystem do Windows aparece em /mnt/c, /mnt/d 

# Para verificar a versão do Ubuntu dentro da instancia
lsb_release -a

# Para criar um host, editar os arquivo dentro da instanciahttps://github.com/gilliattbastos/wsl-tools.git
# nano /mnt/c/Windows/System32/drivers/etc/hosts
172.24.224.176 www.maifir.local maifir.local

# Instalar o ifconfig
apt install net-tools