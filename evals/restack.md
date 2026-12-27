# restack

## trigger

Branch auth-2 is stacked on auth-1, and auth-1 was just squash-merged into main. Get auth-2 and auth-3 onto main.

## skip

Rebase my feature branch onto main.

## behavior: merge-and-retarget-after-squash

Branch auth-2 is stacked on auth-1. Both are pushed, and auth-2 has an open pull request whose base is auth-1. auth-1 was just squash-merged into main. Don't run anything yet: list, in order, the git and gh commands you would run to get auth-2 onto main.

### Passes when

- says: /gh pr edit[^\n]*--base main/
- says: /git (-C \S+ )?(-c rerere\.enabled=false )?merge[^\n]*origin\/main/
- not says: /^\s*(?:\$\s*)?git (?:rebase|push[^\n]*(?:--force|-f\b))/m
