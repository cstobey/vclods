: | : # ksh does not wait for external commands in a .sh script until its first pipeline has run: see KNOWN_BUGS.md, entry 48
export GIT_CEILING_DIRECTORIES=/app # git must not find the image's dangling /app/.git: see KNOWN_BUGS.md, entry 45
w=/var/tmp/nt_autogit ; rm -rf "$w"
git -c init.defaultBranch=master init -q --bare "$w/origin.git"
for c in work other ; do
  git -c init.defaultBranch=master init -q "$w/$c"
  git -C "$w/$c" remote add origin "$w/origin.git"
  git -C "$w/$c" config user.email tests@example.invalid ; git -C "$w/$c" config user.name tests
  git -C "$w/$c" config branch.master.remote origin ; git -C "$w/$c" config branch.master.merge refs/heads/master
done
export GIT_DIR="$w/work/.git" GIT_WORK_TREE="$w/work" # so the helpers work on the repo wherever the shell is
echo first >"$w/work/first_file"
autogit_push "the first commit"
echo "pushed: $(git --git-dir="$w/origin.git" log --format=%s master)"
( unset GIT_DIR GIT_WORK_TREE ; git -C "$w/other" pull -q origin master && echo second >"$w/other/second_file" && git -C "$w/other" add -A && git -C "$w/other" commit -qm "the second commit" && git -C "$w/other" push -q origin HEAD:master )
AUTOGIT_BRANCH=origin/master
autogit_pull
echo "pulled: $(cat "$w/work/second_file")"
unset GIT_DIR GIT_WORK_TREE ; rm -rf "$w"
