#!/usr/bin/env rails runner

# Script para criar snapshots históricos com dados variados para testes

puts "Creating historical snapshots for testing growth metrics..."

# Simula crescimento de stars ao longo do tempo
repo_stars_timeline = {
  "freeCodeCamp/freeCodeCamp"      => [400000, 401000, 402847],  # +2847 stars em 30 dias
  "tensorflow/tensorflow"           => [184000, 185000, 186432],  # +2432
  "microsoft/vscode"               => [160000, 161000, 162891],  # +2891
  "torvalds/linux"                 => [180000, 181000, 182347],  # +2347
  "rails/rails"                    => [55000, 55500, 55982],      # +982
  "rust-lang/rust"                 => [96000, 97000, 98234],      # +2234
  "golang/go"                      => [120000, 121000, 122541],   # +2541
  "vuejs/vue"                      => [205000, 206000, 207832],   # +2832
  "facebook/react"                 => [223000, 224000, 226341],   # +3341
  "openai/whisper"                 => [70000, 71000, 72341],      # +2341
}

# Sample repos data (needed for other attributes)
sample_repos = {
  "freeCodeCamp/freeCodeCamp" => { description: "freeCodeCamp.org's open-source codebase and curriculum", language: "JavaScript", topics: ["education", "javascript", "web"] },
  "tensorflow/tensorflow" => { description: "An Open Source Machine Learning Framework", language: "Python", topics: ["machine-learning", "ai", "deep-learning"] },
  "microsoft/vscode" => { description: "Visual Studio Code", language: "TypeScript", topics: ["editor", "ide", "typescript"] },
  "torvalds/linux" => { description: "Linux kernel source tree", language: "C", topics: ["kernel", "os", "linux"] },
  "rails/rails" => { description: "Ruby on Rails — full-stack web framework", language: "Ruby", topics: ["rails", "ruby", "mvc", "web"] },
  "rust-lang/rust" => { description: "Empowering everyone to build reliable software", language: "Rust", topics: ["rust", "systems", "programming-language"] },
  "golang/go" => { description: "The Go programming language", language: "Go", topics: ["golang", "programming-language"] },
  "vuejs/vue" => { description: "The Progressive JavaScript Framework", language: "TypeScript", topics: ["javascript", "vue", "framework"] },
  "facebook/react" => { description: "The library for web and native user interfaces", language: "JavaScript", topics: ["javascript", "react", "ui", "frontend"] },
  "openai/whisper" => { description: "Robust Speech Recognition via Large-Scale Supervision", language: "Python", topics: ["ai", "speech", "llm", "machine-learning"] },
}

# Create snapshots for 30 days ago, 7 days ago, and today
periods = [
  { name: "30 days ago", days_ago: 30, index: 0 },
  { name: "7 days ago", days_ago: 7, index: 1 },
  { name: "today", days_ago: 0, index: 2 }
]

periods.each do |period_info|
  %w[daily weekly monthly].each do |period_type|
    snapshot = TrendSnapshot.create!(
      captured_at: period_info[:days_ago].days.ago.beginning_of_day + 14.hours,
      period: period_type
    )

    puts "Created #{period_type} snapshot ##{snapshot.id} for #{period_info[:name]}"

    # Create repositories with varying star counts
    repo_stars_timeline.each_with_index do |(full_name, stars_array), i|
      repo_data = sample_repos[full_name]
      Repository.create!(
        trend_snapshot: snapshot,
        github_id: 1000 + i,
        full_name: full_name,
        description: repo_data[:description],
        url: "https://github.com/#{full_name}",
        stars_count: stars_array[period_info[:index]],
        forks_count: rand(1000..50000),
        watchers_count: stars_array[period_info[:index]],
        open_issues_count: rand(100..5000),
        primary_language: repo_data[:language],
        topics: repo_data[:topics],
        pushed_at: rand(1..7).days.ago
      )
    end
  end
end

puts "\n✓ Historical snapshots created!"
puts "Now you should see different trending repos for daily/weekly/monthly periods based on growth."
