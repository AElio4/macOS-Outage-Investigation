#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
extern char **environ;
static volatile pid_t child;
static void stop(int s) { if (child > 0) kill(child, s); }
int main(void) {
  char path[1024]; const char *home = getenv("HOME"); int st;
  if (home == NULL) return 1;
  snprintf(path, sizeof path, "%s/Library/Application Support/AlwaysUp/qwen.sh", home);
  char *args[] = {"/bin/bash", path, NULL}; pid_t p;
  if (posix_spawn(&p, args[0], NULL, NULL, args, environ)) return 1;
  child = p; signal(SIGTERM, stop); signal(SIGINT, stop);
  while (waitpid(p, &st, 0) < 0) ;
  return WIFEXITED(st) ? WEXITSTATUS(st) : 1;
}
