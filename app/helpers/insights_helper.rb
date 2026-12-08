# HELPERS for the Insights charts
module InsightsHelper
  # Every bubble keeps the SAME shape and line style on every chart (so colour is never the only clue)
  SHAPES = %w[circle square triangle diamond cross].freeze
  DASHES = [ "", "8 4", "2 4", "12 4 2 4", "4 2" ].freeze   # solid, dashed, dotted, dash-dot, short dash

  def chart_shape(area) = SHAPES[Resource::ASSIGNMENTS.index(area).to_i]
  def chart_dash(area)  = DASHES[Resource::ASSIGNMENTS.index(area).to_i]

  # Draws a small marker shape at (x, y) in the bubble's colour, with a white edge so it stands out
  def chart_marker(shape, x, y, size: 6)
    x = x.round(1)
    y = y.round(1)
    s = size
    edge = { fill: "currentColor", stroke: "#FFFFFF", "stroke-width": 1.5 }
    case shape
    when "square"   then tag.rect(x: x - s, y: y - s, width: s * 2, height: s * 2, **edge)
    when "triangle" then tag.polygon(points: "#{x},#{y - s - 1} #{x + s + 1},#{y + s} #{x - s - 1},#{y + s}", **edge)
    when "diamond"  then tag.polygon(points: "#{x},#{y - s - 2} #{x + s + 2},#{y} #{x},#{y + s + 2} #{x - s - 2},#{y}", **edge)
    when "cross"    then tag.path(d: "M#{x - s},#{y - s} L#{x + s},#{y + s} M#{x + s},#{y - s} L#{x - s},#{y + s}", stroke: "currentColor", "stroke-width": 3.5)
    else                 tag.circle(cx: x, cy: y, r: s, **edge)
    end
  end
end
