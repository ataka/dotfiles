#!/usr/bin/env bash
set -uo pipefail
trap '' HUP   # ワークスペースが閉じても最後まで実行する

herdr=${HERDR_BIN_PATH:-herdr}
ws=${HERDR_ACTIVE_WORKSPACE_ID:?}
cwd=${HERDR_ACTIVE_PANE_CWD:?}

die() { echo "$1"; read -rp "Enter で閉じる"; exit 1; }
ask() { local a; read -rp "$1 [y/N] " a; [[ $a == y ]]; }

cd ~/project/worktrees # 消えるディレクトリの外に出る
root=$(git -C "$cwd" rev-parse --show-toplevel) || die "git 管理外です"
gitdir=$(git -C "$cwd" rev-parse --absolute-git-dir)
common=$(git -C "$cwd" rev-parse --path-format=absolute --git-common-dir)
branch=$(git -C "$cwd" branch --show-current)

[[ $gitdir != "$common" ]] || die "メインの worktree なので中止します"

echo "workspace: $ws"
echo "worktree : $root"
echo "branch   : ${branch:-(なし)}"
git -C "$root" status --short
ask "削除しますか?" || exit 0

if ! "$herdr" worktree remove --workspace "$ws"; then
  ask "変更を破棄して強制削除しますか?" || exit 1
  "$herdr" worktree remove --workspace "$ws" --force || die "削除に失敗しました"
fi

# 表示した worktree が本当に消えたときだけ branch を消す
[[ ! -e $root ]] || die "$root が残っているため、branch は消しません"

if [[ -n $branch ]] && ! git --git-dir="$common" branch -d "$branch"; then
  ask "未マージの可能性があります。branch を強制削除しますか?" &&
    git --git-dir="$common" branch -D "$branch"
fi
