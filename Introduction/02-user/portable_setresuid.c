#include <stdio.h>
#include <unistd.h>
#include <sys/types.h>
#include <errno.h>

/*
 * Change les UID réel, effectif et sauvegardé, de manière portable.
 * Sur Linux → utilise setresuid().
 * Sur macOS / BSD → fallback vers setreuid().
 */
int portable_setuids(uid_t ruid, uid_t euid, uid_t suid)
{
#if defined(__linux__)
    if (setresuid(ruid, euid, suid) == -1) {
        perror("setresuid");
        return -1;
    }
#elif defined(__APPLE__) || defined(__FreeBSD__) || defined(__NetBSD__) || defined(__OpenBSD__)
    /*
     * macOS et BSD : setresuid() n’existe pas.
     * setreuid() modifie le réel et l’effectif,
     * le "saved UID" est géré implicitement.
     */
    if (setreuid(ruid, euid) == -1) {
        perror("setreuid");
        return -1;
    }
#else
#   error "Aucune méthode connue pour changer les UID sur cette plateforme."
#endif
    return 0;
}

int main(void)
{
    uid_t ruid = getuid();
    uid_t euid = geteuid();

    printf("Avant : ruid=%d, euid=%d\n", ruid, euid);

    // Exemple : drop des privilèges effectifs (passage à l’UID réel)
    if (portable_setuids(ruid, ruid, ruid) == -1) {
        return 1;
    }

    printf("Après drop : ruid=%d, euid=%d\n", getuid(), geteuid());

    // Si tu veux restaurer root (sur un binaire setuid root sur Linux)
    // portable_setuids(ruid, 0, 0);

    return 0;
}
