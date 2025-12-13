#include <stdio.h>
#include <unistd.h>
#include <sys/types.h>

int
main (void)
{
    uid_t uid_reel;
    uid_t uid_eff;

    uid_reel = getuid ();
    uid_eff = geteuid();
    fprintf(stdout, " UID-R = %u, UID-E = %u\n", getuid (), geteuid ());
    fprintf(stdout, " setreuid (%d, %d) = %d\n", uid_eff, uid_eff, setreuid(uid_eff, uid_eff));
    fprintf(stdout, " UID-R = %u, UID-E = %u\n", getuid (), geteuid ());
    fprintf(stdout, " setreuid (%d, %d) = %d\n", uid_reel, uid_eff, setreuid(uid_reel, uid_eff));
    fprintf(stdout, " UID-R = %u, UID-E = %u\n", getuid (), geteuid ());
    fprintf(stdout, " setreuid (%d, %d) = %d\n", uid_eff, uid_reel, setreuid(uid_eff, uid_reel));
    fprintf(stdout, " UID-R = %u, UID-E = %u\n", getuid (), geteuid ());
    return (0);
}
