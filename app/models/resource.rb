# MODEL – the rules and counts for a journal entry
class Resource < ApplicationRecord
  # Every entry belongs to one user (its owner)
  belongs_to :user

  # A photo entry has ONE photo. Deleting the entry deletes its photo too.
  has_one_attached :photo, dependent: :purge

  # For photo entries, the short text box is called "Caption" (it's stored in the same place as the reflection)
  alias_attribute :caption, :reflection

  # The 5 parts of life (the top 5 from my survey of 25 people).
  ASSIGNMENTS = [ "Family and friends", "Wellbeing", "Health", "Money", "Work" ]

  # Where each life area sits on the compass (degrees clockwise from North).
  COMPASS_ANGLES = { "Family and friends" => 60, "Wellbeing" => 120, "Health" => 180, "Money" => 240, "Work" => 300 }

  # 1 or 2 stars counts as a hard day
  LOW_STARS = 2

  # Entry types and photo limits
  KINDS          = %w[text photo].freeze
  CAPTION_MAX    = 150
  PHOTO_TYPES    = %w[image/jpeg image/png image/webp].freeze
  PHOTO_MAX_SIZE = 10.megabytes   # 🆕 iPhone photos are often 3–8 MB

  # The 4 sets of numbers for the bar chart: key => [title, simple explanation]
  INSIGHT_VIEWS = {
    "week"  => [ "This week",     "How many entries you wrote in each bubble this week (Monday to today)." ],
    "all"   => [ "All time",      "Every entry you've ever written in each bubble." ],
    "stars" => [ "Average stars", "How your days went on average, out of 5 stars. 0 means no entries yet." ],
    "hard"  => [ "Hard days",     "Entries where your words sounded low or you gave 1–2 stars, in the last 30 days." ]
  }

  # The chart buttons on the Insights page: key => [button name, the question the chart answers]
  CHART_TYPES = {
    "bar"     => [ "Bar",     "How do my bubbles compare?" ],
    "line"    => [ "Line",    "How has each bubble changed over the last 6 weeks?" ],
    "donut"   => [ "Donut",   "What share of all my entries does each bubble have?" ],
    "scatter" => [ "Scatter", "Do the bubbles I write about most also have my best days?" ],
    "table"   => [ "Table",   "All the numbers, in one table." ]
  }

  # ---------- Rules ----------

  # Every entry needs a title. Spaces alone don't count.
  # Max 100 characters so long titles can't break the layout (BUG-01 fix).
  validates :name, presence: true, length: { maximum: 100 }

  # The life area must be one of the 5 above.
  validates :assignment, inclusion: { in: ASSIGNMENTS, message: "must be chosen" }

  # Star rating: How was your day? Must be 1 to 5 stars.
  validates :rating, inclusion: { in: 1..5, message: "must be chosen (1 to 5 stars)" }

  # SECURITY: Proof link is optional, but if given it must be a real web address (blocks "javascript:" tricks)
  validates :link, format: { with: %r{\Ahttps?://\S+\z}i,
                             message: "must be a web address starting with https://" },
                   allow_blank: true

  # Text or photo (nothing else, even if someone edits the form)
  validates :kind, inclusion: { in: KINDS }

  # Photo entries: a short caption is required (it's also what screen readers hear)
  validates :caption, presence: true, length: { maximum: CAPTION_MAX }, if: :photo_entry?

  # Photo entries: the photo must be there, be an image, and be small enough
  validate :photo_must_be_valid, if: :photo_entry?

  # Stamp the tag name the entry was written under (kept even if the bubble is renamed later)
  before_save :remember_tag

  # Read the words and stamp a mood: "positive", "neutral" or "negative"
  before_save :remember_mood

  # Photo entries don't have a proof link
  before_save :clear_link, if: :photo_entry?

  # Entries with this tag, ignoring capital letters ("Faith" = "faith")
  scope :tagged, ->(tag) { where("LOWER(resources.tag) = ?", tag.to_s.downcase) }

  # Hard days: negative words OR 1–2 stars
  scope :concerning, -> { where(mood: "negative").or(where(rating: ..LOW_STARS)) }

  # Is this a photo entry?
  def photo_entry?
    kind == "photo"
  end

  # ---------- Sentiment ----------

  # The word-reader, loaded once and reused (loading its dictionary is slow)
  def self.mood_reader
    @mood_reader ||= Sentimental.new.tap do |reader|
      reader.load_defaults
      reader.threshold = 0.1   # how sure it must be before saying positive/negative
    end
  end

  # What the words say about the day: "positive", "neutral" or "negative" (works for captions too)
  def detect_mood
    text = [ name, reflection ].compact_blank.join(". ")
    self.class.mood_reader.sentiment(text).to_s
  end

  # Is this entry a cause for concern? (either signal is enough)
  def cause_for_concern?
    mood == "negative" || rating.to_i.between?(1, LOW_STARS)
  end

  # Why it was flagged, in plain words (so the app is honest about it)
  def concern_reasons
    reasons = []
    reasons << "your words sounded low" if mood == "negative"
    reasons << "you rated the day #{rating} #{'star'.pluralize(rating)}" if rating.to_i.between?(1, LOW_STARS)
    reasons
  end

  # ---------- Counts ----------

  # This week's entries per life area, e.g. {"Health" => 2, "Money" => 0, ...}
  def self.compass
    counts = where(created_at: Time.current.all_week).group(:assignment).count
    ASSIGNMENTS.index_with { |area| counts.fetch(area, 0) }
  end

  # EVERY area tied on the lowest count this week. They all need attention.
  def self.needs_attention(compass)
    lowest = compass.values.min
    compass.select { |_area, count| count == lowest }.keys
  end

  # All-time entries per life area (for the bubble row).
  def self.totals
    counts = group(:assignment).count
    ASSIGNMENTS.index_with { |area| counts.fetch(area, 0) }
  end

  # Counts per bubble, ONLY for entries written under the bubble's CURRENT name (capitals ignored).
  # Rename Wellbeing → Faith and the old "Wellbeing" entries leave the bubble (they live on in the Dash Diary).
  def self.bubble_counts(user, within: nil)
    scope  = within ? where(created_at: within) : all
    counts = Hash.new(0)
    scope.group(:assignment, :tag).count.each do |(area, tag), number|
      counts[[ area, tag.to_s.downcase ]] += number            # "Faith" and "faith" add up together
    end
    user.my_areas.index_with { |area| counts[[ area, user.label_for(area).downcase ]] }
  end

  # ---------- Care ----------

  # Small "areas that need care" list for the home page (max 3), each with ONE tiny next step
  def self.care_list(user)
    week  = Time.current.all_week
    items = []

    user.my_areas.each do |area|
      label  = user.label_for(area)
      mine   = where(assignment: area).tagged(label)          # only entries under the bubble's current name
      recent = mine.where(created_at: week)

      if area == user.focal_point && recent.none?
        items << { area: area, reason: "Your focal point, #{label}, has no entries this week.",
                   step: "Do one small thing for #{label} today, then write about it." }
      elsif recent.concerning.count >= 2
        items << { area: area, reason: "#{label} has had a few hard days this week.",
                   step: "Write down one small thing that went okay in #{label}." }
      elsif recent.any? && recent.average(:rating).to_f <= LOW_STARS
        items << { area: area, reason: "Your #{label} days have been rated low this week.",
                   step: "Pick one thing that would make tomorrow a 3-star #{label} day." }
      elsif mine.where(created_at: 2.weeks.ago..).none?
        items << { area: area, reason: "You haven't written about #{label} for 2 weeks.",
                   step: "Spend 5 minutes on #{label} today." }
      end
    end

    items.first(3)   # never more than 3, so it stays gentle
  end

  # 3 or more hard entries in the last 7 days → gently show where to find support
  def self.needs_support?
    where(created_at: 7.days.ago..).concerning.count >= 3
  end

  # ---------- Insights ----------

  # BAR / TABLE: one number per CURRENT bubble (current names only), for the chosen view
  def self.insights(user, view)
    case view
    when "week" then bubble_counts(user, within: Time.current.all_week)
    when "all"  then bubble_counts(user)
    when "stars"
      user.my_areas.index_with { |area| where(assignment: area).tagged(user.label_for(area)).average(:rating).to_f.round(1) }
    when "hard"
      user.my_areas.index_with { |area| where(assignment: area).tagged(user.label_for(area)).where(created_at: 30.days.ago..).concerning.count }
    end
  end

  # LINE: entries per week for the last 6 weeks, one list per bubble (oldest week first)
  def self.weekly_trend(user, weeks: 6)
    starts = (0...weeks).map { |i| (weeks - 1 - i).weeks.ago.beginning_of_week }
    rows   = where(created_at: starts.first..).pluck(:assignment, :tag, :created_at)
    series = user.my_areas.index_with do |area|
      label = user.label_for(area).downcase
      starts.map do |start|
        rows.count { |a, tag, at| a == area && tag.to_s.downcase == label && at >= start && at < start + 1.week }
      end
    end
    [ starts, series ]
  end

  # SCATTER: one point per bubble → [all-time entries, average stars]
  def self.scatter_points(user)
    totals = bubble_counts(user)
    stars  = insights(user, "stars")
    user.my_areas.index_with { |area| [ totals[area], stars[area] ] }
  end

  # Turns a web address word like "family-and-friends" back into "Family and friends".
  def self.area_from_slug(slug)
    ASSIGNMENTS.find { |area| area.parameterize == slug }
  end

  private

  # New entry, or its life area changed? Stamp the user's CURRENT name for that area.
  # Otherwise keep the old stamp (so old entries still say "Wellbeing" after a rename).
  def remember_tag
    self.tag = user.label_for(assignment) if tag.blank? || will_save_change_to_assignment?
  end

  # Re-read the mood only when the words change (or it's never been read)
  def remember_mood
    self.mood = detect_mood if mood.blank? || will_save_change_to_name? || will_save_change_to_reflection?
  end

  # Photo entries keep it simple: no proof link
  def clear_link
    self.link = nil
  end

  # SECURITY: only real images, max 10 MB
  def photo_must_be_valid
    if !photo.attached?
      errors.add(:photo, "must be chosen")
    elsif !photo.content_type.in?(PHOTO_TYPES)
      errors.add(:photo, "must be a JPG, PNG or WebP image (iPhone photos are converted to JPG automatically)")   # 🆕
    elsif photo.byte_size > PHOTO_MAX_SIZE
      errors.add(:photo, "must be smaller than 10 MB")   # 🆕
    end
  end
end