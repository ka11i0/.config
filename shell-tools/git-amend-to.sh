#!/bin/bash
set -e

TARGET_COMMIT=$1
if [ -z "$TARGET_COMMIT" ]; then
    echo " Error: Provide a commit reference (e.g., HEAD~2)."
    exit 1
fi

# 1. Resolve Target
TARGET_HASH=$(git rev-parse "$TARGET_COMMIT")
echo "--------------------------------------------------"
echo " Amending STAGED changes into:"
git log -1 --format="%C(auto)%h %s" "$TARGET_HASH"
echo "--------------------------------------------------"

# 2. Verify Staged Changes
if git diff --cached --quiet; then
    echo " No staged changes. Use 'git add' first."
    exit 1
fi

# 3. Handle Unstaged Changes (The Stash)
HAS_UNSTAGED=false
if ! git diff --quiet; then
    echo " Saving unstaged changes to temporary stash..."
    git stash push --keep-index -m "temp_unstaged_save"
    HAS_UNSTAGED=true
fi

# 4. Confirmation (After stashing, so the diff is clean)
read -p "Proceed with rebase? (y/n): " confirm
if [[ $confirm != [yY]* ]]; then
    echo " Aborting."
    [ "$HAS_UNSTAGED" = true ] && git stash pop
    exit 0
fi

# 5. Create Fixup and Rebase
echo " Creating fixup and squashing..."
git commit --fixup "$TARGET_HASH" --no-verify

# Perform rebase; if it fails, we don't pop the stash yet
if GIT_SEQUENCE_EDITOR=true git rebase -i --autosquash "${TARGET_HASH}~1"; then
    echo " Rebase successful!"
    
    # 6. Restore Unstaged Work
    if [ "$HAS_UNSTAGED" = true ]; then
        echo " Restoring unstaged changes..."
        git stash pop
    fi
else
    echo "Rebase failed or hit conflicts."
    echo "Your unstaged changes are safe in 'git stash'."
    echo "Fix conflicts, then run 'git rebase --continue' and 'git stash pop'."
    exit 1
fi
