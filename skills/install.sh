#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

if [[ "${TRACE-0}" == "1" ]]; then
  set -o xtrace
fi

cd "$(dirname "$0")"

# source utils
source "../utils.sh"

# Clean existing skills before installing
clean_skills() {
  local dir
  for dir in ~/.pi/agent/skills ~/.claude/skills ~/.agents/skills; do
    if [ -d "$dir" ]; then
      rm -r "$dir"
      info "Cleaned $dir"
    fi
  done
  rm -f ~/.agents/.skill-lock.json
}

# Install Agent Skills
install_skills() {
  clean_skills

  install "skills"

  skills add https://github.com/mattpocock/skills --global --yes \
    --skill setup-matt-pocock-skills \
    --skill grill-me \
    --skill grill-with-docs \
    --skill grilling \
    --skill triage \
    --skill improve-codebase-architecture \
    --skill to-spec \
    --skill to-tickets \
    --skill implement \
    --skill implement-spec \
    --skill wayfinder \
    --skill retro \
    --skill prototype \
    --skill diagnosing-bugs \
    --skill research \
    --skill tdd \
    --skill domain-modeling \
    --skill codebase-design \
    --skill code-review \
    --skill pr \
    --skill wizard \
    --skill handoff \
    --skill teach \
    --skill to-questionnaire \
    --skill wait-what \
    --skill writing-for-agents \
    --agent claude-code \
    --agent opencode \
    --agent pi

  skills add https://github.com/dietrichgebert/ponytail --global --yes \
    --skill ponytail \
    --agent claude-code \
    --agent opencode \
    --agent pi

  skills add https://github.com/humanlayer/skills --global --yes \
    --skill show-me \
    --agent claude-code \
    --agent opencode \
    --agent pi

  skills add https://github.com/pbakaus/impeccable --global --yes \
    --agent claude-code \
    --agent opencode \
    --agent pi

  skills add emilkowalski/skills --global --yes \
    --skill emil-design-eng \
    --skill animate \
    --skill review-animations \
    --skill improve-animations \
    --skill find-animation-opportunities \
    --skill animation-vocabulary \
    --skill apple-design \
    --skill write-swift \
    --agent claude-code \
    --agent opencode \
    --agent pi

  skills add https://github.com/vercel-labs/agent-browser --global --yes \
    --skill agent-browser \
    --skill electron \
    --agent claude-code \
    --agent opencode \
    --agent pi

  skills add https://github.com/vercel-labs/agent-desktop --global --yes \
    --skill agent-desktop \
    --agent claude-code \
    --agent opencode \
    --agent pi

  skills add https://github.com/garrytan/gstack --global --yes \
    --skill gstack \
    --agent claude-code \
    --agent opencode \
    --agent pi

  skills ls -g

  ok "skills"
}

install_skills
