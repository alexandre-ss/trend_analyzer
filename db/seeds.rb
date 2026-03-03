# db/seeds.rb — Development seed data
# Creates a fake snapshot with sample repos so you can run the app without hitting the API

puts "Seeding development data..."

snapshot = TrendSnapshot.create!(
  captured_at: Time.current,
  period: "weekly"
)

sample_repos = [
  { full_name: "freeCodeCamp/freeCodeCamp", description: "freeCodeCamp.org's open-source codebase and curriculum", stars: 402847, forks: 37421, language: "JavaScript", topics: ["education", "javascript", "web"] },
  { full_name: "tensorflow/tensorflow",      description: "An Open Source Machine Learning Framework",             stars: 186432, forks: 74102, language: "Python",     topics: ["machine-learning", "ai", "deep-learning"] },
  { full_name: "microsoft/vscode",           description: "Visual Studio Code",                                   stars: 162891, forks: 28543, language: "TypeScript", topics: ["editor", "ide", "typescript"] },
  { full_name: "torvalds/linux",             description: "Linux kernel source tree",                             stars: 182347, forks: 54782, language: "C",          topics: ["kernel", "os", "linux"] },
  { full_name: "rails/rails",                description: "Ruby on Rails — full-stack web framework",             stars: 55982,  forks: 21634, language: "Ruby",       topics: ["rails", "ruby", "mvc", "web"] },
  { full_name: "rust-lang/rust",             description: "Empowering everyone to build reliable software",       stars: 98234,  forks: 12847, language: "Rust",       topics: ["rust", "systems", "programming-language"] },
  { full_name: "golang/go",                  description: "The Go programming language",                          stars: 122541, forks: 17382, language: "Go",         topics: ["golang", "programming-language"] },
  { full_name: "vuejs/vue",                  description: "The Progressive JavaScript Framework",                 stars: 207832, forks: 33672, language: "TypeScript", topics: ["javascript", "vue", "framework"] },
  { full_name: "facebook/react",             description: "The library for web and native user interfaces",       stars: 226341, forks: 45921, language: "JavaScript", topics: ["javascript", "react", "ui", "frontend"] },
  { full_name: "openai/whisper",             description: "Robust Speech Recognition via Large-Scale Supervision",stars: 72341,  forks: 8234,  language: "Python",     topics: ["ai", "speech", "llm", "machine-learning"] },
]

sample_repos.each_with_index do |r, i|
  repo = Repository.create!(
    trend_snapshot: snapshot,
    github_id:         1000 + i,
    full_name:         r[:full_name],
    description:       r[:description],
    url:               "https://github.com/#{r[:full_name]}",
    stars_count:       r[:stars],
    forks_count:       r[:forks],
    watchers_count:    r[:stars],
    open_issues_count: rand(100..5000),
    primary_language:  r[:language],
    topics:            r[:topics],
    pushed_at:         rand(1..7).days.ago
  )

  # Generate fake commit activity
  52.times do |w|
    CommitActivity.create!(
      repository:     repo,
      week_timestamp: (52 - w).weeks.ago.beginning_of_week.to_i,
      commit_count:   rand(5..200),
      fetched_at:     Time.current
    )
  end
end

Stats::LanguageAggregator.new.call(snapshot: snapshot)
Stats::TopicAggregator.new.call(snapshot: snapshot)

puts "✓ Created snapshot ##{snapshot.id} with #{sample_repos.count} repos, language stats, and topic trends."
puts "  Run: rails server"
