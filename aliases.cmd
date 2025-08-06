@echo off
doskey ls=dir
doskey ll=dir /B
doskey which=where $*
doskey edit=emacs -nw $*
doskey gs=git status
