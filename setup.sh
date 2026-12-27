#!/usr/bin/env bash
# One-time setup of a testers repo (run it from your own copy): ./setup.sh [app], the folder of apps/ to test (default: myapp)
#  1. creates the key pair that encrypts results (private half stays on this machine)
#  2. sets the ARTIFACT_PASSPHRASE secret
#  3. asks for your Claude token (subscription) or API key and stores it as a secret
#  4. asks for the GitHub token that reads the app's code, when that repository is private
#  5. commits and pushes the public key and the app's settings
set -euo pipefail
command -v gh >/dev/null || { echo "Install the GitHub CLI first: https://cli.github.com"; exit 1; }
command -v openssl >/dev/null || { echo "openssl is required"; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "Run: gh auth login"; exit 1; }
APP=${1:-myapp}; FILE="apps/$APP/app.json"
SOURCE=$(sed -n 's/.*"source_repo" *: *"\([^"]*\)".*/\1/p' "$FILE" 2>/dev/null || true)
if [ "$SOURCE" = your-name/your-app ]; then echo "First write your app in $FILE: source_repo and app_id"; exit 1; fi
REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)
echo "Setting up agent testers for $REPO"
if [ "$(gh repo view --json visibility -q .visibility 2>/dev/null)" = PRIVATE ]; then
  echo "Note: $REPO is private. GitHub's runners are only free for public repos: here each macOS minute counts ten times against your Actions minutes."
fi

KEYDIR="$HOME/.mobile-agent-testers"; mkdir -p "$KEYDIR"; chmod 700 "$KEYDIR"
PRIV="$KEYDIR/${REPO//\//_}.pem"
if [ ! -f "$PRIV" ]; then
  openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:4096 -out "$PRIV" 2>/dev/null
  chmod 600 "$PRIV"
  echo "Private key created: $PRIV (keep it safe, never commit it)"
fi
openssl pkey -in "$PRIV" -pubout -out results_public.pem

SECRETS=$(gh secret list --json name -q '.[].name' 2>/dev/null || true)
if ! grep -qx ARTIFACT_PASSPHRASE <<<"$SECRETS"; then
  openssl rand -hex 32 | gh secret set ARTIFACT_PASSPHRASE
  echo "Secret ARTIFACT_PASSPHRASE set"
fi
if ! grep -qxE 'CLAUDE_CODE_OAUTH_TOKEN|ANTHROPIC_API_KEY' <<<"$SECRETS"; then
  echo
  echo "Claude access. Either:"
  echo "  1) a Claude Pro/Max subscription: run 'claude setup-token' in another terminal and paste the token"
  echo "  2) an Anthropic API key (pay per token)"
  CHOICE=""
  while [ "$CHOICE" != 1 ] && [ "$CHOICE" != 2 ]; do read -rp "Choose 1 or 2: " CHOICE; done
  if [ "$CHOICE" = 1 ]; then
    NAME=CLAUDE_CODE_OAUTH_TOKEN PREFIX=sk-ant-oat KIND="token from claude setup-token"
    command -v claude >/dev/null || echo "Claude Code is not installed here: npm install -g @anthropic-ai/claude-code, then claude setup-token"
  else
    NAME=ANTHROPIC_API_KEY PREFIX=sk-ant-api KIND="Anthropic API key"
  fi
  while :; do
    read -rsp "Paste it (hidden): " VALUE; echo
    VALUE=$(printf '%s' "$VALUE" | tr -d '[:space:]')
    if [ -z "$VALUE" ]; then echo "Nothing pasted, try again."; continue; fi
    case "$VALUE" in "$PREFIX"*) ;; *) echo "Warning: it does not start with $PREFIX, like a $KIND does." ;; esac
    if [ "$CHOICE" = 2 ] && command -v curl >/dev/null; then
      # free endpoint, no tokens used; the key goes through stdin, not the command line
      STATUS=$(printf 'x-api-key: %s\nanthropic-version: 2023-06-01\n' "$VALUE" |
        curl -s -m 15 -o /dev/null -w '%{http_code}' -H @- https://api.anthropic.com/v1/models || true)
      if [ "$STATUS" = 401 ] || [ "$STATUS" = 403 ]; then echo "Anthropic refused this key ($STATUS): paste another one."; continue; fi
      [ "$STATUS" = 200 ] && echo "Key checked with Anthropic."
    fi
    break
  done
  printf '%s' "$VALUE" | gh secret set "$NAME"
  unset VALUE
  echo "Secret $NAME set"
fi

# The app's code is in another repository: when it is private, the run needs a token that only reads it
if [ -n "$SOURCE" ] && [ "$SOURCE" != "$REPO" ] && ! grep -qx SOURCE_REPO_TOKEN <<<"$SECRETS" &&
   [ "$(gh repo view "$SOURCE" --json visibility -q .visibility 2>/dev/null)" != PUBLIC ]; then
  echo
  echo "Access to the code of $SOURCE (private). Create a token that only reads it:"
  echo "  1) open https://github.com/settings/personal-access-tokens/new"
  echo "  2) Repository access: Only select repositories, then $SOURCE"
  echo "  3) Permissions: add Contents, Read-only. Nothing else. Then Generate token"
  while :; do
    read -rsp "Paste it (hidden): " VALUE; echo
    VALUE=$(printf '%s' "$VALUE" | tr -d '[:space:]')
    if [ -z "$VALUE" ]; then echo "Nothing pasted, try again."; continue; fi
    # one read of the code with this token alone, so that a wrong one does not cost a run
    STATUS=$(printf 'Authorization: Bearer %s\n' "$VALUE" |
      curl -s -m 15 -o /dev/null -w '%{http_code}' -H @- "https://api.github.com/repos/$SOURCE/contents/" || true)
    [ "$STATUS" = 200 ] && break
    echo "This token cannot read the code of $SOURCE: check steps 2 and 3, then paste it again."
  done
  printf '%s' "$VALUE" | gh secret set SOURCE_REPO_TOKEN
  unset VALUE
  echo "Secret SOURCE_REPO_TOKEN set"
fi

git add results_public.pem
if [ -f "$FILE" ]; then git add "$FILE"; fi
if ! git diff --cached --quiet; then
  git commit -qm "Set up the testers" && git push -q
  echo "Public key and app settings committed and pushed"
fi
RUN="gh workflow run agent-testers.yml"; [ "$APP" = myapp ] || RUN="$RUN -f app=$APP"
cat <<MSG

Done. Nothing has run yet. This starts two testers, on your Claude plan or key:
  $RUN
Follow it:
  gh run watch
Then download and decrypt the reports:
  bash scripts/collect.sh \$(gh run list --workflow agent-testers.yml -L 1 --json databaseId -q '.[0].databaseId')
MSG
