package example_storybook

import "core:fmt"
import "core:math"
import "gui:skald"

box :: proc(ctx: Ctx, w, h: f32, color: skald.Color = {}) -> View {
	c := color if color.a > 0 else ctx.theme.color.primary
	return skald.rect({w, h}, c, ctx.theme.radius.sm)
}

label :: proc(ctx: Ctx, str: string) -> View {
	return skald.text(str, ctx.theme.color.fg, ctx.theme.font.size_md)
}

framed :: proc(ctx: Ctx, w, h: f32, child: View) -> View {
	return skald.col(child, width = w, height = h, bg = ctx.theme.color.surface, cross_align = .Stretch)
}

MAIN_ALIGNS  := []string{"Start", "Center", "End", "Space_Between", "Space_Around"}
CROSS_ALIGNS := []string{"Start", "Center", "End", "Stretch"}
ALIGNS       := []string{"Start", "Center", "End"}

col_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.col(box(ctx, 60, 30), box(ctx, 100, 30), box(ctx, 80, 30),
		width = 360, height = 260, spacing = s.nums[.Spacing], padding = s.nums[.Padding],
		main_align  = skald.Main_Align(s.picks[.Main_Align]),
		cross_align = skald.Cross_Align(s.picks[.Cross_Align]),
		bg = ctx.theme.color.surface, radius = s.nums[.Radius])
}

row_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.row(box(ctx, 60, 30), box(ctx, 60, 60), box(ctx, 60, 45),
		width = 360, height = 160, spacing = s.nums[.Spacing], padding = s.nums[.Padding],
		main_align  = skald.Main_Align(s.picks[.Main_Align]),
		cross_align = skald.Cross_Align(s.picks[.Cross_Align]),
		bg = ctx.theme.color.surface, radius = s.nums[.Radius])
}

stack_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(
		prop_choice(ctx, s, "Main", MAIN_ALIGNS, .Main_Align),
		prop_choice(ctx, s, "Cross", CROSS_ALIGNS, .Cross_Align),
		prop_slider(ctx, s, "Spacing", .Spacing, 0, 40),
		prop_slider(ctx, s, "Padding", .Padding, 0, 40),
		prop_slider(ctx, s, "Corner", .Radius, 0, 60))
}

wrap_row_story :: proc(s: State, ctx: Ctx) -> View {
	items := make([]View, 12, context.temp_allocator)
	for &item, i in items { item = skald.badge(ctx, fmt.tprintf("Item %d", i + 1)) }
	return skald.wrap_row(..items, width = s.nums[.Width], spacing = s.nums[.Spacing],
		line_spacing = s.nums[.Spacing], padding = s.nums[.Padding], bg = ctx.theme.color.surface)
}

wrap_row_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(
		prop_slider(ctx, s, "Width", .Width, 100, 500),
		prop_slider(ctx, s, "Spacing", .Spacing, 0, 40),
		prop_slider(ctx, s, "Padding", .Padding, 0, 40))
}

grid_columns := []f32{100, 0, 60}

grid_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.grid(ctx, grid_columns,
		label(ctx, "Name"), label(ctx, "Ada Lovelace"), skald.badge(ctx, "A"),
		label(ctx, "Role"), label(ctx, "Mathematician"), skald.badge(ctx, "B"),
		label(ctx, "Born"), label(ctx, "1815"), skald.badge(ctx, "C"),
		width = 400, spacing_x = s.nums[.Spacing], spacing_y = s.nums[.Spacing])
}

spacing_props :: proc(s: State, ctx: Ctx) -> View {
	return prop_slider(ctx, s, "Spacing", .Spacing, 0, 40)
}

flex_story :: proc(s: State, ctx: Ctx) -> View {
	th := ctx.theme
	return skald.row(
		box(ctx, 60, 40),
		skald.flex(1, box(ctx, 0, 40, th.color.success)),
		skald.flex(2, box(ctx, 0, 40, th.color.warning)),
		width = 420, spacing = s.nums[.Spacing])
}

divider_story :: proc(s: State, ctx: Ctx) -> View {
	th := s.nums[.Thickness]
	if s.flags[.Vertical] {
		return skald.row(label(ctx, "Left"), skald.spacer(s.nums[.Spacing]),
			skald.divider(ctx, vertical = true, thickness = th),
			skald.spacer(s.nums[.Spacing]), label(ctx, "Right"),
			height = 60, cross_align = .Stretch)
	}
	return skald.col(label(ctx, "Above"), skald.spacer(s.nums[.Spacing]),
		skald.divider(ctx, thickness = th),
		skald.spacer(s.nums[.Spacing]), label(ctx, "Below"),
		width = 300, cross_align = .Stretch)
}

divider_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(
		prop_toggle(ctx, s, "Vertical", .Vertical),
		prop_slider(ctx, s, "Thickness", .Thickness, 1, 12),
		prop_slider(ctx, s, "Spacer", .Spacing, 0, 40))
}

clip_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.clip({s.nums[.Width], s.nums[.Height]},
		skald.col(box(ctx, 400, 60), box(ctx, 400, 60, ctx.theme.color.success),
			box(ctx, 400, 60, ctx.theme.color.warning), box(ctx, 400, 60, ctx.theme.color.danger)))
}

box_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(
		prop_slider(ctx, s, "Width", .Width, 20, 500),
		prop_slider(ctx, s, "Height", .Height, 20, 300),
		prop_slider(ctx, s, "Corner", .Radius, 0, 60))
}

width_props :: proc(s: State, ctx: Ctx) -> View {
	return prop_slider(ctx, s, "Width", .Width, 100, 500)
}

size_props :: proc(s: State, ctx: Ctx) -> View {
	return prop_slider(ctx, s, "Size", .Size, 8, 96)
}

scroll_story :: proc(s: State, ctx: Ctx) -> View {
	rows := make([]View, 20, context.temp_allocator)
	for &row, i in rows {
		row = skald.text(fmt.tprintf("Row %d: a line that is wider than the viewport", i + 1),
			ctx.theme.color.fg, ctx.theme.font.size_md)
	}
	content := skald.col(..rows, spacing = 6, padding = 8)
	return framed(ctx, s.nums[.Width], s.nums[.Height], skald.scroll(ctx,
		{s.nums[.Width], s.nums[.Height]}, content, horizontal = s.flags[.Horizontal]))
}

scroll_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(
		prop_toggle(ctx, s, "Horizontal", .Horizontal),
		prop_slider(ctx, s, "Width", .Width, 100, 500),
		prop_slider(ctx, s, "Height", .Height, 60, 400))
}

split_story :: proc(s: State, ctx: Ctx) -> View {
	th := ctx.theme
	first  := skald.col(label(ctx, "First"), padding = 12, bg = th.color.surface)
	second := skald.col(label(ctx, "Second"), padding = 12, bg = th.color.elevated)
	return skald.col(
		skald.flex(1, skald.split(ctx, first, second, s.nums[.Split], set_num(.Split),
			direction = .Column if s.flags[.Vertical] else .Row)),
		width = 420, height = 280, cross_align = .Stretch)
}

split_props :: proc(s: State, ctx: Ctx) -> View {
	return prop_toggle(ctx, s, "Vertical", .Vertical)
}

// `responsive` builds during render and needs data that outlives the view.
responsive_data: int

responsive_story :: proc(s: State, ctx: Ctx) -> View {
	narrow :: proc(ctx: Ctx, _: ^int) -> View {
		return skald.col(label(ctx, "Narrow:"), label(ctx, "a column"), padding = 12)
	}
	wide :: proc(ctx: Ctx, _: ^int) -> View {
		return skald.row(label(ctx, "Wide:"), label(ctx, "a row"), padding = 12, spacing = 8)
	}
	return framed(ctx, s.nums[.Width], 100,
		skald.flex(1, skald.responsive(ctx, &responsive_data, 240, narrow, wide)))
}

OVERFLOWS := []string{"Visible", "Clip", "Ellipsis"}

text_story :: proc(s: State, ctx: Ctx) -> View {
	return framed(ctx, s.nums[.Width], 0, skald.text(
		"The quick brown fox jumps over the lazy dog.",
		ctx.theme.color.fg, s.nums[.Size], max_width = s.nums[.Width],
		overflow = skald.Text_Overflow(s.picks[.Overflow]),
		align    = skald.Cross_Align(s.picks[.Align])))
}

text_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(
		prop_choice(ctx, s, "Overflow", OVERFLOWS, .Overflow),
		prop_choice(ctx, s, "Align", ALIGNS, .Align),
		prop_slider(ctx, s, "Size", .Size, 8, 96),
		prop_slider(ctx, s, "Width", .Width, 100, 500))
}

text_selectable_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.text_selectable(ctx, "Drag over this text to select it, then press Ctrl+C to copy it.",
		ctx.theme.color.fg, ctx.theme.font.size_md, max_width = 320)
}

// Spans outlive the view: rich text is laid out during render.
rich_spans := []skald.Text_Span{
	{str = "Runs can be "}, {str = "bold", weight = .Bold}, {str = ", "},
	{str = "italic", italic = true}, {str = ", "},
	{str = "underlined", underline = true}, {str = " or "}, {str = "struck", strike = true},
	{str = ", and wrap together as a single paragraph."},
}
link_spans := []skald.Text_Span{
	{str = "Read the "}, {str = "guide", link = "guide", underline = true},
	{str = " or the "}, {str = "cookbook", link = "cookbook", underline = true}, {str = "."},
}

rich_text_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.rich_text(ctx, rich_spans, ctx.theme.color.fg, ctx.theme.font.size_md, max_width = 340)
}

rich_text_links_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.rich_text_links(ctx, link_spans, ctx.theme.color.fg,
		proc(link: string) -> Msg { return Action(fmt.tprintf("Link: %s", link)) },
		ctx.theme.font.size_md, max_width = 340)
}

rect_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.rect({s.nums[.Width], s.nums[.Height]}, s.color, s.nums[.Radius])
}

rect_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(
		box_props(s, ctx),
		prop_row(ctx, "Color", skald.color_picker(ctx, s.color,
			proc(c: skald.Color) -> Msg { return Color_Set(c) }, width = 150)))
}

corners_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.rect({s.nums[.Width], s.nums[.Height]}, ctx.theme.color.primary,
		corners = {s.nums[.Radius], 0, s.nums[.Radius], 0})
}

opacity_story :: proc(s: State, ctx: Ctx) -> View {
	out := make([]View, 4, context.temp_allocator)
	for &v, i in out {
		f := f32(i + 1) / 4
		v = skald.col(skald.opacity(f, box(ctx, 80, 80)), label(ctx, fmt.tprintf("%.2f", f)),
			spacing = 6, cross_align = .Center)
	}
	return skald.row(..out, spacing = 12)
}

IMAGE :: "storybook://gradient"
image_ready: bool
FITS := []string{"Fill", "Contain", "Cover", "None"}

image_story :: proc(s: State, ctx: Ctx) -> View {
	if !image_ready && ctx.renderer != nil {
		W, H :: 160, 100
		px := make([]u8, W * H * 4, context.temp_allocator)
		for y in 0 ..< H {
			for x in 0 ..< W {
				check := u8(40) if (x / 10 + y / 10) % 2 == 0 else 0
				px[(y * W + x) * 4 + 0] = u8(x * 215 / W) + check
				px[(y * W + x) * 4 + 1] = 90 + check
				px[(y * W + x) * 4 + 2] = u8(y * 215 / H) + check
				px[(y * W + x) * 4 + 3] = 255
			}
		}
		image_ready = skald.image_load_pixels(ctx.renderer, IMAGE, W, H, px)
	}
	return skald.image(ctx, IMAGE, width = s.nums[.Width], height = s.nums[.Height],
		fit = skald.Image_Fit(s.picks[.Fit]), radius = s.nums[.Radius])
}

image_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(prop_choice(ctx, s, "Fit", FITS, .Fit), box_props(s, ctx))
}

Drawing :: struct { color, track: skald.Color, thickness: f32 }

canvas_story :: proc(s: State, ctx: Ctx) -> View {
	// The painter runs during render: frame arena, not the stack.
	d := new(Drawing, context.temp_allocator)
	d^ = {ctx.theme.color.primary, ctx.theme.color.border, s.nums[.Thickness]}
	return skald.canvas(ctx, d, proc(d: ^Drawing, p: skald.Canvas_Painter) {
		c := [2]f32{p.bounds.x + p.bounds.w / 2, p.bounds.y + p.bounds.h / 2}
		skald.draw_ring(p.r, c, 110, d.thickness, d.track, true)
		for i in 0 ..< 12 {
			a := f32(i) * math.PI / 6
			dir := [2]f32{math.cos(a), math.sin(a)}
			skald.draw_line(p.r, c + dir * 30, c + dir * 100, d.thickness, d.color, true)
		}
		skald.draw_circle(p.r, c, 14, d.color, true)
	}, width = 320, height = 240)
}

canvas_props :: proc(s: State, ctx: Ctx) -> View {
	return prop_slider(ctx, s, "Thickness", .Thickness, 1, 12)
}

wave :: proc(phase: f32) -> []f32 {
	out := make([]f32, 48, context.temp_allocator)
	for &v, i in out { v = 50 + 35 * math.sin(f32(i) * 0.3 + phase) }
	return out
}

sparkline_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.sparkline(ctx, wave(0), s.nums[.Width], s.nums[.Height], 0, 100,
		fill = 0.2, grid = s.flags[.Grid], y_unit = "%")
}

sparkline_multi_story :: proc(s: State, ctx: Ctx) -> View {
	traces := make([]skald.Trace, 2, context.temp_allocator)
	traces[0] = {values = wave(0), color = ctx.theme.color.primary}
	traces[1] = {values = wave(1.5), color = ctx.theme.color.success}
	return skald.sparkline_multi(ctx, traces, s.nums[.Width], s.nums[.Height], 0, 100, grid = s.flags[.Grid])
}

bar_chart_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.bar_chart(ctx, wave(0), s.nums[.Width], s.nums[.Height], 0, 100, grid = s.flags[.Grid])
}

chart_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(
		prop_toggle(ctx, s, "Grid", .Grid),
		prop_slider(ctx, s, "Width", .Width, 100, 500),
		prop_slider(ctx, s, "Height", .Height, 40, 300))
}

gauge_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.gauge(ctx, s.nums[.Gauge], s.nums[.Size] * 3, s.nums[.Thickness] * 3)
}

gauge_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(
		prop_slider(ctx, s, "Value", .Gauge, 0, 1),
		prop_slider(ctx, s, "Size", .Size, 16, 96),
		prop_slider(ctx, s, "Thickness", .Thickness, 1, 12))
}
