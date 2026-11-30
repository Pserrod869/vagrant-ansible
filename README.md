## Desarrollo de la práctica

Para llevar a cabo esta práctica he montado desde cero una infraestructura automatizada con **Vagrant** y **Ansible** bajo el dominio `pserrod869.test`, gestionando todo el progreso mediante un tablero en **GitHub Projects** con sus correspondientes *issues* y *sub-issues*.

### 1. Preparación del entorno e infraestructura
Primero definí en el `Vagrantfile` tres máquinas virtuales basadas en `debian/bookworm64` conectadas en una red privada (`192.168.57.0/24`):
* **`dns` (`192.168.57.5`):** Encargada de la resolución de nombres de toda la red.
* **`negocio` (`192.168.57.7`):** Servidor donde he desplegado tanto la página web como el servidor FTP.
* **`ansible` (`192.168.57.6`):** Nodo controlador desde el que se lanzan todos los *playbooks* de aprovisionamiento.

Para evitar los típicos problemas de permisos en carpetas compartidas entre Windows y Linux, preparé el script `script/ansible.sh`, que instala Ansible y sus dependencias en el nodo controlador, copia las claves privadas de Vagrant y el fichero de contraseña maestra de Vault a rutas locales con permisos `600`, instala las colecciones de `requirements.yml` y ejecuta automáticamente los *playbooks* de cada servicio.

### 2. Despliegue de DNS y Servidor Web
* **DNS (`dns/dns.yml`):** Instalé y configuré **BIND9** definiendo tanto la zona directa (`pserrod869.test`) como la inversa. Añadí los registros `A` para `dns` y `negocio`, además de los alias `CNAME` `www` y `ftp` apuntando a `negocio`. También incluí el script `dns/test_dns.sh` con consultas `dig` para verificar que tanto la resolución directa como la inversa responden bien.
* **Web (`web/web.yml`):** Desplegué **Apache2** en el servidor `negocio` con una página de inicio personalizada y preparé el script `web/test_web.sh` usando `curl` para comprobar que el servidor devuelve el código HTTP correcto.

### 3. Servidor FTP seguro con FTPS y Ansible Vault
En `ftp/ftp.yml` configuré el servicio **vsftpd** en modo *standalone* escuchando únicamente en IPv4 y bloqueando cualquier acceso anónimo. Para gestionar los usuarios y la seguridad:
* Creé los usuarios locales **`juan`** y **`ana`** cifrando sus hashes SHA-512 mediante **Ansible Vault** (`ftp/vars/vault.yml`), dejando fuera del repositorio la clave maestra (`vault_pass.txt`) a través de `.gitignore`.
* Activé el enjaulamiento por defecto (`chroot_local_user=YES`) para que los usuarios queden restringidos a su directorio personal, pero añadí a **`ana`** como excepción en `/etc/vsftpd.chroot_list` y dentro del grupo `webpublish` con permisos sobre `/var/www/html` para que pueda subir y actualizar el contenido de la web.
* Generé una clave privada RSA y un certificado X.509 autofirmado para `pserrod869.test` (incluyendo los SAN `www.pserrod869.test` y `ftp.pserrod869.test`) y forcé el cifrado explícito sobre TLS (`FTPS`) tanto para el inicio de sesión como para la transferencia de datos.

### 4. Comprobaciones finales
Por último, configuré la IP del servidor DNS (`192.168.57.5`) en mi equipo anfitrión y probé el acceso con **FileZilla** por FTPS explícito sobre TLS conectando a `ftp.pserrod869.test`: verifiqué que con `ana` se acepta el certificado autofirmado y se puede subir un nuevo `index.html` visible al instante en `http://www.pserrod869.test/`, mientras que `juan` queda correctamente enjaulado sin acceso al directorio web.
