#!/usr/bin/env ruby

require 'set'

template_file = ARGV[0] || '_pages/repositories.template.md'
output_file = ARGV[1] || '_pages/repositories.md'
bib_file = ARGV[2] || '_bibliography/_papers.bib'

unless File.exist?(template_file)
  warn "Template not found: #{template_file}"
  exit 1
end

unless File.exist?(bib_file)
  warn "BibTeX file not found: #{bib_file}"
  exit 1
end

MONTH_MAP = {
  'jan' => 1, 'january' => 1,
  'feb' => 2, 'february' => 2,
  'mar' => 3, 'march' => 3,
  'apr' => 4, 'april' => 4,
  'may' => 5,
  'jun' => 6, 'june' => 6,
  'jul' => 7, 'july' => 7,
  'aug' => 8, 'august' => 8,
  'sep' => 9, 'sept' => 9, 'september' => 9,
  'oct' => 10, 'october' => 10,
  'nov' => 11, 'november' => 11,
  'dec' => 12, 'december' => 12
}.freeze

def parse_entry_date(entry)
  year_match = entry.match(/\bYEAR\s*=\s*[\{"']?(\d{4})/i)
  year = year_match ? year_match[1].to_i : 0

  month_match = entry.match(/\bMONTH\s*=\s*(?:\{([^}]*)\}|"([^"]*)"|([A-Za-z]+|\d+))/i)
  month_raw = month_match ? (month_match[1] || month_match[2] || month_match[3]).to_s.strip.downcase : ''
  month = MONTH_MAP.fetch(month_raw, month_raw.to_i)

  days_match = entry.match(/\bDAYS\s*=\s*[\{"']?(\d+)/i)
  day = days_match ? days_match[1].to_i : 0

  [year, month, day]
end

template = File.read(template_file)
bib_content = File.read(bib_file)

repo_dates = {}
entries = bib_content.split(/(?=^@[A-Za-z]+\s*\{)/)

entries.each do |entry|
  code_match = entry.match(/\bcode\s*=\s*(?:\{([^}]*)\}|"([^"]*)")/i)
  next unless code_match

  code_value = code_match[1] || code_match[2]
  date_tuple = parse_entry_date(entry)

  code_value.scan(%r{https?://github\.com/([^/\s]+)/([^/\s#?]+)}i) do |owner, repo|
    next if owner.nil? || repo.nil?

    normalized_repo = repo.sub(/\.git\z/i, '')
    next if normalized_repo.empty?

    full_name = "#{owner}/#{normalized_repo}"
    existing = repo_dates[full_name]
    repo_dates[full_name] = date_tuple if existing.nil? || (date_tuple <=> existing) > 0
  end
end

priority_order = { 'aita-lab' => 0, 'taiduc1001' => 1 }

sorted_repos = repo_dates.keys.sort_by do |repo|
  owner = repo.split('/').first.downcase
  year, month, day = repo_dates[repo]
  [priority_order.fetch(owner, 2), -year, -month, -day, repo.downcase]
end

sorted_users = sorted_repos
  .map { |repo| repo.split('/').first }
  .uniq
  .sort_by { |user| [priority_order.fetch(user.downcase, 2), user.downcase] }

users_markup = if sorted_users.empty?
  "  <p>No GitHub Users found from <code>code</code> fields in <code>_papers.bib</code>.</p>"
else
  sorted_users.map { |user| "  {% include repository/repo_user.liquid username='#{user}' %}" }.join("\n")
end

repos_markup = if sorted_repos.empty?
  "  <p>No GitHub repositories found from <code>code</code> fields in <code>_papers.bib</code>.</p>"
else
  sorted_repos.map { |repo| "  {% include repository/repo.liquid repository='#{repo}' %}" }.join("\n")
end

rendered = template
  .gsub('{{AUTO_GITHUB_USERS}}', users_markup)
  .gsub('{{AUTO_GITHUB_REPOS}}', repos_markup)
  .gsub(/^published:\s*false\s*$/i, '')
  .gsub(/\n{3,}/, "\n\n")

if File.exist?(output_file) && File.read(output_file) == rendered
  puts "No changes detected for #{output_file}; repositories page is up to date."
  exit 0
end

File.write(output_file, rendered)
puts "Generated #{output_file} with #{sorted_users.length} GitHub user(s) and #{sorted_repos.length} repository card(s)."
