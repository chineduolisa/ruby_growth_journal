require "test_helper"

# UNIT TESTS – the rules for a journal entry
class ResourceTest < ActiveSupport::TestCase
  # A good entry. Each test changes ONE thing to see what happens.
  def entry(**changes)
    Resource.new({
      user: users(:alice), name: "Good day", assignment: "Health",
      rating: 3, reflection: "Went for a run.", kind: "text"
    }.merge(changes))
  end

  # --- Happy path ---
  test "a normal entry is valid" do
    assert entry.valid?
  end

  # --- Title boundaries (boundary value analysis) ---
  test "title can't be empty" do
    assert_not entry(name: "").valid?
  end

  test "title can't be only spaces" do
    assert_not entry(name: "   ").valid?
  end

  test "title of 100 characters is allowed (top edge)" do
    assert entry(name: "a" * 100).valid?
  end

  test "title of 101 characters is too long (just over the edge)" do
    assert_not entry(name: "a" * 101).valid?
  end

  # --- Star boundaries ---
  test "0 stars is not allowed" do
    assert_not entry(rating: 0).valid?
  end

  test "1 star and 5 stars are allowed (both edges)" do
    assert entry(rating: 1).valid?
    assert entry(rating: 5).valid?
  end

  test "6 stars is not allowed" do
    assert_not entry(rating: 6).valid?
  end

  # --- Life area (equivalence partitioning: valid area vs made-up area) ---
  test "a made-up life area is not allowed" do
    assert_not entry(assignment: "Banana").valid?
  end

  # --- Security: unsafe links (Test 5) ---
  test "a javascript: link is blocked" do
    assert_not entry(link: "javascript:alert(1)").valid?
  end

  test "a normal https link is allowed" do
    assert entry(link: "https://www.gov.uk").valid?
  end

  # --- Photo entries ---
  test "a photo entry needs a caption" do
    photo = entry(kind: "photo", caption: "")
    photo.valid?
    assert photo.errors[:caption].any?
  end

  test "a photo caption over 150 characters is too long" do
    photo = entry(kind: "photo", caption: "a" * 151)
    photo.valid?
    assert photo.errors[:caption].any?
  end

  # --- Gentle check-in (sentiment) ---
  test "a 2 star entry is flagged as a hard day" do
    assert entry(rating: 2).cause_for_concern?
  end

  # --- Privacy (IDOR) ---
  test "Bob can't see Alice's entry" do
    assert_not users(:bob).resources.include?(resources(:alice_entry))
    assert users(:alice).resources.include?(resources(:alice_entry))
  end
end
