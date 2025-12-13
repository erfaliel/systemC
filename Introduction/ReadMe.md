 # Format style Kernel
 `format-kernel.sh` # c'est le plus simple sur macos car clang-format plus efficace, mais n'a pas de version style kernel
 
 # compilation
 ## 2. GCC = Référence système
 `gcc -Wall -Wextra -std=c99 -o exemple_fork exemple_fork.c`
 
 ## les différentes possibilités
 Phases de Compilation GCC (Fondamental)
 GCC transforme ton exemple_fork.c en 4 étapes obligatoires à comprendre :
 
 text
 1. Préprocesseur → .i     : #include, #define → texte expansé
 2. Compilateur   → .s     : C → assembleur  
 3. Assembleur    → .o     : Assembleur → objet
 4. Linker        → binaire: .o + libs → exécutable
 Commande verbose pour voir tout :
 
 ```bash
 gcc -Wall -v -save-temps exemple_fork.c -o exemple_fork
 ls *.i *.s *.o  # Tous les intermédiaires !
 ```
 Options GCC Usuelles (Progression)
 Debug & Apprentissage
 ```bash
 gcc -g -O0 -Wall -Wextra -std=c99 exemple_fork.c -o exemple_fork
 ```
 -g : Debug info (gdb)
 
 -O0 : Pas d'optimisation (debug pur)
 
 Production Système
 ```bash
 gcc -O2 -DNDEBUG -Wall -Wextra -std=c99 exemple_fork.c -o exemple_fork
 ```
 -O2 : Optimisation standard
 
 -DNDEBUG : Désactive assert()
 
 Warnings Maximum (Kernel Style)
 ```bash
 gcc -Wall -Wextra -Werror -Wshadow -Wpointer-arith -std=c99 exemple_fork.c
 ```
 -Werror : Warnings = erreurs (zero tolerance)
 
 Standards C (Évolution)
 Standard	Année	Ton Livre	Usage Système
 C89	1989	✅	Héritage Unix
 C99	1999	✅ Recommandé	// comments, inline
 C11	2011	⚠️	_Atomic pour threads
 C17	2018	❌	Évite pour système
 -std=c99 = parfait équilibre ancien/modernité.
 
 Headers Système (POSIX)
 ```bash
 gcc -Wall -std=c99 -D_POSIX_C_SOURCE=200112L exemple_fork.c
 ```
 -D_POSIX_C_SOURCE=200112L : Active POSIX 2001 (fork, pipes, signaux)
 
 Optimisations Détaillées
 Niveau	Taille	Vitesse	Debug
 -O0	Grande	Lente	✅ Apprentissage
 -O1	Moyenne	Moyenne	⚠️
 -O2	Petite	Rapide	❌
 -O3	Très petite	Très rapide	❌ Danger
 Workflow Pro (Ton Livre)
 bash
 # 1. Développement
 `gcc -g -O0 -Wall -Wextra -std=c99 -D_POSIX_C_SOURCE=200112L exemple_fork.c -o exemple_fork`
 
 # 2. Test/debug
 `gdb ./exemple_fork`
 
 # 3. Production
 `gcc -O2 -DNDEBUG -Wall -std=c99 exemple_fork.c -o exemple_fork.prod`
 
 # 4. Static analysis
 `gcc -fsanitize=address -g exemple_fork.c -o exemple_fork_asan` 
 Vérification Binaires
 ```bash
 # Taille + format
 ls -lh exemple_fork*
 file exemple_fork*
 
 # Symboles debug
 nm exemple_fork | head
 
 # Dépendances
 otool -L exemple_fork  # macOS
 ldd exemple_fork       # Linux
 ```
 Commande Maîtrise (Copie-la)
 ```bash
 alias cgcc='gcc -Wall -Wextra -std=c99 -D_POSIX_C_SOURCE=200112L -g -O0'
 alias cgcc-prod='gcc -Wall -Wextra -std=c99 -O2 -DNDEBUG'
 
 cgcc exemple_fork.c -o exemple_fork  # Dev
 cgcc-prod exemple_fork.c -o exemple_fork.prod  # Prod
 ```
 Ton apprentissage : `-g -O0 -Wall` jusqu'à maîtrise, puis -O2 pour perf.​
