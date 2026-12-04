# Desafío CiberFP · Fundamentos de Linux, Ficheros, usuarios, redes y procesos

Durante el turno de tarde, el archivo del aula registró dos incidencias con identificadores parecidos. Tu misión es localizar el parte definitivo de **INC-204**, identificar el equipo que lo emitió y comprobar si la copia que distribuye el servidor coincide con la conservada en archivo.

## Antes de investigar

**Atención**: debes tener descargada e importada la box bento/ubuntu24.04

1. Descomprime todo el proyecto. Desde el anfitrión, abre un terminal en la carpeta que contiene el Vagrantfile y ejecuta `vagrant up --provider=virtualbox`. El primer arranque descarga la máquina y los paquetes. Los ejercicios utilizan servicios de la propia VM.
2. Entra con `vagrant ssh`.
    - En esa sesión ejecuta `who` y guarda la salida.
    - Después ejecuta `sudo -iu alumno`. Trabaja desde esta cuenta durante toda la práctica.
    - La cuenta **vagrant** se reserva para entrar y administrar la VM.
    - Para practicar un cambio de identidad dispones de la cuenta local **revisor**, contraseña de aula **Revision-Aula-24**.
3. Los originales están en `/srv/ciberfp/evidencias`. Guarda tus copias y notas en `~/trabajo`. Puedes salir con `exit` y retomar el trabajo después de `vagrant halt` y `vagrant up`.

## Sesión 1 · El archivo

### 1. Rutas, directorios y ficheros

1. Entra en la carpeta de *evidencias*.
    - Muestra la ruta absoluta y representa su árbol incluyendo directorios y ficheros ocultos.
    - Lista los contenidos del directorio `/srv/ciberfp/evidencias/partes`, incluídos los ficheros y directorios ocultos.
    - **Comandos:** `cd`, `pwd`, `tree -a`, `ls -lha`, `ls -lhd`.
2. El directorio `muestras` contiene ficheros con nombres poco fiables.
    - Identifica el formato de cada uno.
    - Examina los primeros 32 bytes de la muestra que sea una imagen e indica qué firma observas.
    - En la muestra binaria *recupera la referencia legible del lote* buscando cadenas de al menos seis caracteres.
    - Anota tamaño en bytes y fecha de modificación de la imagen.
    - **Comandos:** `file`, `xxd`, `strings`, `stat`.

### 2. Permisos de ficheros

1. Averigua mediante comandos con qué usuario estás trabajando, a qué grupos pertenece y qué otros usuarios están logeados.
    - **Comandos:** `id`, `who`, `whoami`.
2. Examina el directorio  `/srv/ciberfp/archivo`, el directorio `/srv/ciberfp/intercambio` y el fichero `/srv/ciberfp/archivo/acta.txt`.
    - Visualiza a quién pertenece, usuario y grupo, cada uno.
    - Visualiza sus permisos.
    - Comprueba que puedes leer el fichero `acta.txt` (haz pruebas con `cat` por ejemplo).
    - Comprueba si un fichero nuevo que crees en `/srv/ciberfp/intercambio` hereda el grupo. ¿Qué diferencias en cuanto a permisos tiene con respecto al directorio?
    - Explica las letras especiales que ves en el directorio `/srv/ciberfp/intercambio` y en `/tmp`. En el primero vas a ver una "s" y en el segundo una "t".
        - La `s` en los permisos del grupo indica que está activo ***SGID***. Cuando alumno crea un fichero ahí, el fichero hereda el grupo del directorio (analistas). Su propietario sigue siendo alumno.
        - La `t` al final indica que está activo el ***sticky bit***. Aunque varios usuarios pueden crear ficheros en /tmp, un usuario corriente solo puede borrar o renombrar los suyos. El propietario del directorio y root también pueden hacerlo.
    - **Comandos:** `sudo -l`,`ls -ld`, `ls -l`, `touch`, `stat`.
3. En tu directorio de trabajo crea un fichero vacío llamado `marcador` y un directorio llamado `ensayo`.
    - Aplica al fichero el *modo 640* y luego el *bit SUID* con `chmod u+s`.
    - Explica la *S* mayúscula que aparece y quita ese bit.
        - La `s` en los permisos del propietario indica que está activo ***SUID***. Permite que el resto de usuarios puedan ejecutar el archivo con los permisos del propietario.
    - En el directorio ensaya `chmod 2770` y después `chmod +t`; anota su modo octal final.
    - Añade al fichero `marcador` el atributo extendido `user.equipo` con valor `muralla` y recupéralo.
    - **Comandos:** `chmod`, `mkdir`, `setfattr`, `getfattr`. Para los atributos de la familia user, usa nombres que empiecen por `user.`.

### 3. Búsqueda de directorios y ficheros

1. Desde `/srv/ciberfp/evidencias`, realiza cuatro búsquedas independientes con `find`. Muestra rutas relativas.:
    - ficheros de texto bajo `partes`.
    - un PDF llamado informe.pdf con cualquier combinación de mayúsculas.
    - ficheros cuyo propio nombre empiece por punto.
    - ficheros regulares vacíos.
    - **Comandos:** `find . -type f -name '*.txt'`, `find . -type f -iname 'nombrefichero.extension'`, `find . -type f -name '.*'`, `find . -type f -empty` .

### 4. Búsqueda de patrones de texto

1. Localiza con `grep` todas las menciones a *equipo-07* en los `/srv/ciberfp/evidencias/partes`, sin distinguir mayúsculas y mostrando ruta y número de línea.
    - Identifica el parte que reúne *equipo-07*, *INC-204* y estado *definitivo*. Recuerda que puede haber ficheros ocultos, y puede estar en uno de ellos.
    - Cita las tres líneas.
    - Explica qué condición descarta cada uno de los otros dos partes.
    - Lee el parte completo y conserva su ruta para la sesión 3.
    - **Comandos**: `grep -i 'equipo-07' *`, `grep -irnF -e 'equipo-07' -e 'INC-204' -e 'definitivo'`, otros.
2. El registro `actividad.log` usa una línea por evento.
    - Consulta principio y final con `head` y `tail`, y búscalo de forma interactiva con `less`.
    - En `dominios.txt`, calcula la frecuencia de cada nombre usando una tubería `|` para concatenar los siguientes comandos `sort`, `uniq -c` y `sort -nr` e identifica el más frecuente.

## Sesión 2 · Identidades y comunicaciones

### 5. Usuarios, historial y sesiones

1. Compara `who`, `whoami`, `id` y `groups`. Ejecuta `su - revisor` (contraseña: Revision-Aula-24), identifica de nuevo el usuario y regresa con `exit`.
2. ¿Qué cuenta abrió la conexión SSH y qué cuenta ejecuta ahora los comandos?. Utiliza `who` y `tty`. El usuario que tenga el valor mostrado por `tty`es el que inició la conexión SSH.
3. Consulta `history` en la shell interactiva y recupera una orden de búsqueda de esta sesión. Ejemplo: `history | grep "find"`
4. Lee `sudo -l` como alumno.
    - Usa una regla para ejecutar `/bin/sh -c 'id -u'` mediante `sudo` y visualiza con qué UID se ejecutó esa orden.
    - Usa la otra regla con `sudo -u` para calcular como **custodio** la huella de `/srv/ciberfp/archivo/acta.txt`.

### 6. Red

El servidor de prácticas está en **198.18.42.2**. Su dominio de laboratorio es **archivo.aula.test**. Para las preguntas DNS usa explícitamente ese servidor. Los registros DNS y WHOIS de este ejercicio son datos ficticios del aula.

 1. Obtén la siguiente información:
    - el nombre del equipo.
    - IPv4, máscara o prefijo y MAC del enlace `aula0`.
    - Identifica la puerta de enlace predeterminada y compara su ruta con la elegida para llegar al servidor.
        - Pasa una captura de la tabla que aparece a ChatGPT u otro LLM para que te la explique.
    - **Comandos:** `hostname`, `ifconfig`, `ip -br address`, `ip route get`, `route -n` e `ip route`.
 2. Realiza las siguientes tareas contra el sevidor:
    - Envía cuatro ecos al servidor.
    - Localiza su MAC en las tablas de vecinos obtenidas mediante `arp -n`, `ip neigh`.
    - Examina los saltos con `traceroute -n` y la PMTU con `tracepath -n`.
    - **Comandos:** `ping -c`, `arp -n`, `ip neigh`.
 3. Inventaría TCP y UDP locales dos veces, con `netstat` y con `ss`.
    - Filtra con cada herramienta el **puerto local 8080**.
        - Fíjate bien al usar las opciones.
        - Prueba primero de modo que el puerto aparezca en formato numérico y luego con el nombre del servicio en su lugar.
    - Haz lo mismo con **8081**, que sirve de contraste.
    - Comprueba además, con `ss -lntp`, si puedes ver el estado y el proceso de cada conexión. Con el usuario alumno no podrás ver el proceso propietario de cada conexión.
 4. DNS:
    - Consulta el registro A con `host`, `dig` y `nslookup`.
    - Usa también `dig` para recuperar el TXT de `lote.aula.test` y compáralo con la referencia que recuperaste del binario.
    - En `nslookup`, identifica por separado el servidor consultado y la respuesta.
    - Consulta el registro de titularidad local con `whois -h 198.18.42.2 archivo.aula.test`. Anota organización y contacto.
 5. Ejecuta `iw dev` e `iwconfig` e interpreta qué radios presenta la VM.
    - Para practicar el caso con wifi usa las dos transcripciones de `evidencias/wifi`: identifica interfaz, SSID y BSSID y contrasta ambas fuentes. Indica qué resultado procede de la VM y cuál procede de las transcripciones simuladas.
 6. Consulta con `curl -I` la URL `http://198.18.42.2:8080/parte`. Sigue la redirección con `curl -IL`. Anota el estado inicial, el destino y el estado final. Descarga el cuerpo con `wget -O` a tu carpeta de trabajo con el nombre de fichero `parte`.

## Sesión 3 · Procesos y cierre

### 7. Procesos

 1. En una misma shell de alumno inicia `sleep 1800 &` y `sleep 1801 &`.
    - Con `jobs -l` relaciona número de trabajo y PID.
    - Contrasta los datos con `ps -ef` y `pgrep -ax sleep`.
    - Para uno de los procesos muestra usuario, PID, PPID, estado y argumentos mediante `ps -p`.
    - Reconstruye sus ascendientes con `pstree -sp` e identifica su shell padre.
 2. Localiza uno de esos procesos en `top` y en `htop`.
    - Anota su estado y explica el bajo consumo de CPU.
    - Suspende el primer proceso con `kill -STOP`, verifica el cambio con `ps` y `jobs`, reanúdalo con `kill -CONT` y finalízalo con `kill -TERM`.
    - Comprueba qué PID sigue presente.
    - Para terminar las instancias de sleep de tu cuenta de prácticas, utiliza `killall -u "$USER" sleep`. Verifica el resultado con `pgrep -u "$USER" -x sleep`.

## Licencias

El código del laboratorio (Vagrantfile, provision.sh y scripts/) se distribuye
bajo la [licencia MIT](LICENSE).

El enunciado «El parte de la puerta de Santiago» y el contenido didáctico
original de las evidencias se distribuyen bajo la licencia
[Creative Commons Reconocimiento-CompartirIgual 4.0 Internacional](https://creativecommons.org/licenses/by-sa/4.0/deed.es).
