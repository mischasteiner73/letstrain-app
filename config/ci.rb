# frozen_string_literal: true

# Run using bin/ci

CI.run do
  step 'Setup', 'bin/setup --skip-server'

  step 'Security: Brakeman', 'bundle exec brakeman --no-pager --quiet --exit-on-warn'
  step 'Security: Bundler Audit', 'bundle exec bundle-audit check --update'
  step 'Security: npm audit', 'npm audit --audit-level=high'

  # Optional: set a green GitHub commit status to unblock PR merge.
  # Requires the `gh` CLI and `gh extension install basecamp/gh-signoff`.
  # if success?
  #   step "Signoff: All systems go. Ready for merge and deploy.", "gh signoff"
  # else
  #   failure "Signoff: CI failed. Do not merge or deploy.", "Fix the issues and try again."
  # end
end
