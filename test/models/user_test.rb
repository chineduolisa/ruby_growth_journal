require "test_helper"

# UNIT TESTS – the rules for a user's bubbles
class UserTest < ActiveSupport::TestCase
  test "a bubble name over 20 characters is too long" do
    alice = users(:alice)
    alice.area_labels = { "Health" => "a" * 21 }
    assert_not alice.valid?
  end

  test "two bubbles can't share a name, even with different capitals" do
    alice = users(:alice)
    alice.area_labels = { "Health" => "Faith", "Work" => "faith" }
    assert_not alice.valid?
  end

  test "you must keep at least one bubble" do
    alice = users(:alice)
    alice.areas = []
    assert_not alice.valid?
  end

  test "reset puts the original bubbles back" do
    alice = users(:alice)
    alice.update!(area_labels: { "Wellbeing" => "Faith" })
    alice.reset_bubbles!
    assert_equal "Wellbeing", alice.label_for("Wellbeing")
  end
end
