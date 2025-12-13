## Points Clés à Retenir
Ce premier exemple démontre l'utilisation de fork() pour créer un processus fils en dupliquant le processus parent sous Linux, illustrant les bases de la programmation multi-processus système. La boucle do-while avec EAGAIN gère les échecs temporaires de fork() dus à une saturation des ressources, en réessayant jusqu'à succès ou erreur fatale. Les impressions avec getpid() et getppid() montrent les PID distincts du père et du fils, tandis que wait(NULL) permet au père d'attendre la fin du fils avant de terminer.​

## Concepts Introduits
- fork() retourne 0 au fils, le PID du fils au père, ou -1 en cas d'erreur, permettant de distinguer les branches d'exécution dans le même code.​

- Gestion d'erreurs avec errno pour des cas réels comme l'épuisement de processus.​

- Synchronisation basique via wait() pour éviter que le père ne se termine avant le fils.​

## Suite Probable dans le Livre
Cet exemple pose les fondations pour explorer les processus en Linux : variations multiples de fork() (avec échecs, boucles), utilisation d'exec() pour charger de nouveaux programmes dans le fils, pipes pour la communication inter-processus, et signaux pour la gestion d'événements. Le livre avancera vers des cas pratiques comme les shells (où fork() est omniprésent) et la concurrence, en restant focalisé sur les appels système POSIX. Pour Zig, ces concepts se traduiront plus tard via des bindings std.os, mais maîtrisez d'abord C pour comprendre les pièges comme la duplication d'espace mémoire.
