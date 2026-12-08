# The Assignment

> "Every person has an assignment attached to their life."

A purpose journal built with Ruby on Rails for the Solirius Graduate Academy.

**Live app:** https://the-assignment.onrender.com
**Demo login:** demo@theassignment.app / Compass2026!

## What it does
- Purpose Compass: 5 life-area bubbles; the needle points to your focal point
- Journal entries (text or photo) with star ratings and life-area tags
- Dash Diary: entries grouped by week, with search and tag filters
- Insights: bar chart, donut chart and table
- Gentle "hard day" check-ins and support signposting
- Settings: choose, rename and reset your bubbles

## Built with
Rails 8.1 · Ruby 3.3 · PostgreSQL · Bootstrap 5 · Devise · sentimental · active_storage_db · Render

## Security
Login required · private entries per user (IDOR blocked) · account lockout · session timeout · HTTPS

## Testing
10-test plan (manual + accessibility) · Playwright (Test 5) · RuboCop · Brakeman · CI on GitHub Actions

## Run it locally
bundle install
bin/rails db:prepare db:seed
bin/rails server