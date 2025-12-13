#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>

int
main(void)
{
	pid_t		pid_fils;

	do {
		pid_fils = fork();
	} while ((pid_fils == -1) && (errno == EAGAIN));

	if (pid_fils == -1) {
		fprintf(stderr, "fork() impossible, errno=%d\n", errno);
		return (1);
	}
	if (pid_fils == 0) {
		fprintf(stdout, "Fils: PID=%d, PPID=%d\n", getpid(), getppid());
		return (0);
	} else {
		fprintf(
		  stdout, "Père : PID=%d, PPID:%d\n", getpid(), getppid());
		wait(NULL);
		return (0);
	}
}
