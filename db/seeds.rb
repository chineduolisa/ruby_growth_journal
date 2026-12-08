# SEEDS – a ready-made DEMO account with realistic entries, so the presentation never starts empty.
# Run with: bin/rails db:seed   (safe to run again: it only resets the demo account, never real users)

DEMO_EMAIL    = "demo@theassignment.app"
DEMO_PASSWORD = ENV.fetch("DEMO_PASSWORD", "Compass2026!")   # set DEMO_PASSWORD on Render for the live site

demo = User.find_or_initialize_by(email: DEMO_EMAIL)
demo.update!(name: "Chinedu", password: DEMO_PASSWORD, password_confirmation: DEMO_PASSWORD,
             areas: Resource::ASSIGNMENTS, area_labels: {}, focal_point: "Health", set_up: true)
demo.resources.destroy_all   # start fresh every time

# Helper: make one entry on a given day (weeks_ago 0 = this week, day 0 = Monday)
make = lambda do |weeks_ago, day, area, rating, name, reflection, link = nil|
  at = Time.current.beginning_of_week - weeks_ago.weeks + day.days + 19.hours
  at = [ at, 1.hour.ago ].min                                   # never in the future
  demo.resources.create!(name: name, reflection: reflection, assignment: area, rating: rating,
                         link: link, kind: "text", created_at: at, updated_at: at)
end

# ---- OLDER WEEKS: written under the ORIGINAL bubble names (so "Wellbeing" shows in the Dash Diary) ----
make.(5, 1, "Work",               4, "First week at Solirius",          "Met my team and set up my laptop. Excited to start.")
make.(5, 3, "Health",             5, "Morning run in Fryent Park",      "Ran 5k before work. Felt great all day.")
make.(4, 0, "Money",              3, "Set a monthly budget",            "Wrote down what comes in and what goes out.")
make.(4, 2, "Wellbeing",          4, "Quiet evening reading",           "Read for an hour with my phone away. Felt calm.")
make.(4, 5, "Family and friends", 5, "Sunday dinner with family",       "Cooked together and laughed a lot.")
make.(3, 1, "Work",               2, "Stressful deadline",              "Felt overwhelmed and tired by the deadline.")
make.(3, 4, "Wellbeing",          3, "Journaled before bed",            "Wrote down three things I am grateful for.")
make.(2, 0, "Health",             4, "Gym session",                     "Leg day. Proud I showed up.")
make.(2, 2, "Money",              4, "Saved my first £100",             "Moved money into savings on payday.")
make.(2, 3, "Work",               5, "Finished my first Rails feature", "The compass page works. Great feeling.",
      "https://github.com/chineduolisa/ruby_growth_journal")
make.(1, 1, "Family and friends", 4, "Called my mum",                   "Long catch-up call. Needed that.")
make.(1, 3, "Health",             3, "Walked instead of the bus",       "Short walk home in the cold.")

# ---- RENAME: Wellbeing becomes "Faith" (old entries keep their "Wellbeing" tag) ----
demo.update!(area_labels: { "Wellbeing" => "Faith" })

# ---- THIS WEEK: Health (focal point) has no entries yet, Work has 2 hard days ----
# "Wellbeing" is the slot; it shows as "Faith" because of the rename above
make.(0, 0, "Work",               2, "Long day of bugs",                "Stressful and frustrating. Nothing worked.")
make.(0, 0, "Wellbeing",          5, "Prayed before work",              "Started the day peaceful and focused.")
make.(0, 1, "Work",               2, "Tired and behind",                "Felt stressed and anxious about the presentation.")
make.(0, 1, "Family and friends", 4, "Lunch with a friend",             "Good conversation and a walk.")
make.(0, 1, "Money",              3, "Checked my spending",             "Spent a bit much on food this week.")

puts "Demo account ready: #{DEMO_EMAIL} / #{DEMO_PASSWORD} (#{demo.resources.count} entries)"
