# getuid programme

## Compilation
`gcc -g -o0 -Wall -Wextra -std=c99 getuid.c -o getuid` 

## UID/GUID
Dans ls -ln, l’option -n demande d’afficher les UID/GID numériques au lieu des noms d’utilisateur et de groupe.​

Détail du comportement
ls -l affiche les infos détaillées avec les noms du propriétaire et du groupe (par ex. alice alice).​

ls -ln affiche la même chose mais avec les identifiants numériques (par ex. 1000 1000), ce qui est utile en admin/scripting ou quand la résolution des noms n’est pas possible.

```zsh
ls -ln getuid*
-rwxr-xr-x@ 1 501  20  33848 Dec  7 17:06 getuid
-rw-r--r--@ 1 501  20    166 Dec  7 17:05 getuid.c

./getuid
 UID réel = 501, UID effectif = 501
```
=> On retrouve bien les UID
 ### Différence avec le livre
 Pourquoi le livre montre 500/500
 Historiquement, beaucoup de systèmes Unix/Linux utilisaient 500 comme premier UID “normal”, et créaient un groupe primaire avec le même ID que l’utilisateur (donc UID 500, GID 500).​
 
 C’est ce que ton livre illustre : un système où le premier user normal est 500 et son groupe primaire est aussi 500, d’où 500 500 dans ls -ln.​
 
 Ce que fait macOS maintenant
 Sur macOS, le premier utilisateur local est par convention UID 501, et son groupe primaire par défaut est le groupe staff, qui a le GID 20.​
 
 Du coup, ls -ln te donne logiquement 501 20 (user 501, groupe 20) au lieu de 500 500, mais le principe montré par le livre reste le même : première colonne = UID numérique, deuxième = GID numérique.​
 
 => fRappel des définitions
 getuid() retourne l’UID réel du processus : l’utilisateur qui a lancé le programme (toi, UID 501).​
 
 geteuid() retourne l’UID effectif, celui que le noyau utilise pour les contrôles de permissions.​
 
 Sur un exécutable classique (pas setuid), l’UID effectif est simplement copié depuis l’UID réel, donc tu obtiens : réel = 501, effectif = 501.​
 
 Quand ils seraient différents
 Ils ne divergent que si tu joues avec les bits setuid/setgid ou des appels comme setuid/seteuid, par exemple un binaire setuid root où : réel = 501 (toi), effectif = 0 (root). Dans ton exemple de livre, 500/500 vient juste d’un système plus ancien où le premier user avait l’UID 500, mais la logique est la même.

## démonstration d'utilisation

```zsh
❯ ./getuid
 UID réel = 501, UID effectif = 501
❯ sudo su
Password:
sh-3.2# ls -ln getuid
-rwxr-xr-x@ 1 0  0  33848 Dec  7 17:06 getuid
sh-3.2# chmod +s getuid
sh-3.2# ls -ln getuid
-rwsr-sr-x@ 1 0  0  33848 Dec  7 17:06 getuid
sh-3.2# ./getuid
 UID réel = 0, UID effectif = 0
sh-3.2# exit
exit
❯ ./getuid
 UID réel = 501, UID effectif = 0
 ```
Cette leçon démontre le fonctionnement du bit setuid (SUID) sur Linux, qui permet à un exécutable de s'exécuter avec les privilèges de son propriétaire (ici root) plutôt que ceux de l'utilisateur qui le lance.​

Concepts clés
Le programme affiche l'UID réel (via getuid()) et l'UID effectif (via geteuid()). L'UID réel identifie l'utilisateur appelant, tandis que l'UID effectif détermine les permissions effectives pour les opérations système.​

Étapes observées
Sans setuid : UID réel = 501, UID effectif = 501 (privilèges normaux de l'utilisateur).​

Avec sudo su et setuid activé (chmod +s) : Les deux UIDs = 0 (root), car le processus hérite pleinement des privilèges root.​

Après sortie de root : UID réel = 501 (utilisateur), UID effectif = 0 (privilèges root conservés grâce au setuid).​

Utilité pratique
Ce mécanisme est essentiel pour des commandes comme passwd, qui doit modifier /etc/shadow (accessible seulement en root) tout en étant lancé par un utilisateur normal. Le bit setuid (visible par le 's' dans ls -l) pose des risques de sécurité s'il est mal utilisé.

# setuid.c
## histoire de setuid
setuid(uid)
Définit l'UID effectif (et souvent réel/sauvegardé si root). Pour un processus privilégié (euid=0), il met à jour tous les UIDs ; sinon, seul l'euid change (si autorisé vers ruid/suid). Historiquement ambigu entre systèmes POSIX.​

seteuid(euid)
Modifie uniquement l'UID effectif. Les non-privilégiés ne peuvent le changer que vers ruid, euid ou suid actuels. Implémenté via setresuid(-1, euid, -1) en glibc moderne, sans toucher l'UID sauvé.​

setreuid(ruid, euid)
Change UID réel et/ou effectif (utiliser -1 pour garder l'actuel). Plus flexible ; non-privilégiés limités à ruid/euid vers valeurs actuelles. Met à jour suid si ruid change ou euid ≠ ancien ruid.​

setresuid(ruid, euid, suid)
Linux-spécifique, le plus précis : définit explicitement réel, effectif et sauvé (signature setresuid(uid_t ruid, uid_t euid, uid_t suid)). Privilégié si euid=0, sinon chaque paramètre doit matcher un UID actuel. Idéal pour un contrôle fin post-setuid.
