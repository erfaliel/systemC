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

=> définis dans unistd.h
```zsh
 sudo chown root:wheel setuid
 sudo chmod u+s setuid
 ls -ln setuid
 -rwsr-xr-x@ 1 0  0  33896 Dec 13 16:10 setuid
 ./setuid
  UID-R = 501, UID-E = 0
  setuid (501) = 0
  UID-R = 501, UID-E = 501
```
```plaintext
1. UID-R = 501, UID-E = 0     # setuid actif (propriétaire root)
2. setuid(501) = 0 → UID-R=501, UID-E=501  # Drop réussi (privilégié)
3. setuid(0) = -1 → RIEN NE CHANGE        # ÉCHEC : non privilégié !
```
Pourquoi le 3ème échoue
Après le premier setuid(501), le processus devient non privilégié (euid=501). La règle : un non-root ne peut appeler setuid(id) que si id = UID réel OU sauvé actuel. Ici 0 n'est ni l'un ni l'autre → échec.

**Solution1: utiliser setreuid()**
> la commande ne fonctionnent plus comme dans le livre en 2000
```zsh
gcc -g -O0 -Wall -Wextra -std=c99 setreuid.c -o setreuid

sudo chown root:wheel setreuid

sudo chmod u+s setreuid

ls -ln setreuid*
-rwsr-xr-x@ 1 0    0   33896 Dec 13 17:16 setreuid
-rw-r--r--@ 1 501  20    731 Dec 13 16:43 setreuid copy.c
-rw-r--r--@ 1 501  20    774 Dec 13 17:15 setreuid.c

setreuid.dSYM:
total 0
drwxr-xr-x@ 4 501  20  128 Dec 13 16:44 Contents
./setreuid
 UID-R = 501, UID-E = 0
 setreuid (0, 0) = 0
 UID-R = 0, UID-E = 0
 setreuid (501, 0) = 0
 UID-R = 501, UID-E = 0
 setreuid (0, 501) = 0
 UID-R = 0, UID-E = 501
 ```
 
 **Solution 2: utiliser setresuid()**
 y a t'il une différence d'utilisation avec setresuid ? en particulier sur macos ?
 Excellente question — et oui, il y a une différence notable entre setreuid() et setresuid(), surtout sur macOS, où les deux ne sont pas équivalentes ni disponibles dans toutes les configurations.
 
 🧩 1. Différence conceptuelle
 Fonction	Paramètres	Disponibilité POSIX	Particularités
 setreuid(ruid, euid)	Change uniquement UID réel et effectif.	POSIX (ancienne)	Implémentation traditionnelle. Ne permet pas de manipuler l’UID “sauvegardé”.
 setresuid(ruid, euid, suid)	Change UID réel, effectif et sauvegardé.	Non POSIX (Linux, BSD)	Plus fine et plus sûre : contrôle complet des UID.
 Le UID sauvegardé (suid) permet à un programme setuid de désactiver temporairement ses privilèges root, puis de les récupérer sans relancer le binaire.
 
 ⚙️ 2. Différences pratiques
 Sur Linux, tu peux utiliser setresuid() sans problème. C’est la version moderne et préférable.
 
 Sur macOS, c’est plus compliqué :
 
 setresuid() n’existe pas dans la libc Darwin standard.
 
 À la place, on doit utiliser setreuid() ou seteuid() pour un effet similaire.
 
 macOS gère aussi un saved UID, mais son accès est implicite via setreuid().
 
 Autrement dit :
 
 Sur macOS, setreuid() peut suffire à obtenir le comportement de setresuid() dans la plupart des cas, mais tu n’as pas un contrôle explicite sur le saved UID.
 
 🔒 Exemple illustratif
 Sur Linux :
 c
 setresuid(getuid(), getuid(), getuid());  // Drop complet de privilèges
 Portabilité macOS :
 c
 setreuid(getuid(), getuid());  // Même intention, comportement similaire
 Mais la différence, c’est que sur macOS, tu ne peux pas restaurer un euid root précédent si tu l’as perdu — tandis que sur Linux, avec setresuid(), tu peux le faire si tu l’as sauvegardé.
 
 ✅ Résumé

 | Aspect                         | setreuid()       | setresuid()                  |
 | ------------------------------ | ---------------- | ---------------------------- |
 | Support macOS                  | ✔️ Oui           | ❌ Non                        |
 | Support Linux                  | ✔️ Oui           | ✔️ Oui                       |
 | UID sauvegardé manipulable     | Implicitement    | Explicite                    |
 | Meilleure portabilité          | 🟡 (vieux POSIX) | 🔴 (non portable, Linux/BSD) |
 | Meilleure sécurité/granularité | 🔴 Non           | 🟢 Oui                       |
 exemple:
 portable_setresuid.c
**Solution portable**
```zsh
gcc -g -O0 -Wall -Wextra -std=c99 portable_setresuid.c -o portable_setresuid
portable_setresuid.c:11:52: warning: unused parameter 'suid' [-Wunused-parameter]
   11 | int portable_setuids(uid_t ruid, uid_t euid, uid_t suid)
      |                                                    ^
1 warning generated.
sudo chown root:wheel portable_setresuid
Password:
sudo chmod u+s portable_setresuid
ls -ln portable_setresuid
-rwsr-xr-x@ 1 0  0  34032 Dec 13 17:27 portable_setresuid
./portable_setresuid
Avant : ruid=501, euid=0
Après drop : ruid=501, euid=501
``` 
> ⚠️ Gros avantage du setresuid de Linux: 
> 
> Syntaxe setresuid()
> c
> int setresuid(uid_t ruid, uid_t euid, uid_t suid);
> 
> ruid = -1 : garde l'UID réel actuel
>
> euid = 501 : définit l'UID effectif à 501
> 
>suid = -1 : garde l'UID sauvé actuel (essentiel !)

### Exemple concret (ton cas SUID)
```c
// Au départ : RUID=501, EUID=0, SUID=0
setresuid(-1, 501, -1);  // → RUID=501, EUID=501, SUID=0 (drop safe)
setresuid(-1, 0, -1);    // → RUID=501, EUID=0, SUID=0 (récupération !)
```
Sans -1 sur suid, tu perdais la trace de l'UID root sauvé.​

### Comparaison avec setuid()
| Appel                | Change      | UID sauvé préservé ?               |
| -------------------- | ----------- | ---------------------------------- |
| setuid(501)          | RUID + EUID | NON (perdu !) shtroumbiniouf.free​ |
| setresuid(-1,501,-1) | EUID seul   | OUI (root récupérable)             |
