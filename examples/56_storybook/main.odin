package example_storybook

import "core:fmt"
import "core:strings"
import "gui:skald"

// Storybook: one widget at a time, with editable props and an event log.
// Where 00_gallery shows everything at once, this is for poking at a single
// widget: change its props, theme or state and see which messages it sends.
//
// To add a story, write a `view` (and optionally `props`) proc and list it in
// stories.odin.

Ctx  :: ^skald.Ctx(Msg)
View :: skald.View

SIDEBAR_W :: 220
PROPS_W   :: 300
LOG_H     :: 150
ROW_H     :: 26

THEMES := []string{"Dark", "Light", "Forest"}

base_theme :: proc(s: State) -> skald.Theme {
	th := skald.theme_light() if s.picks[.Theme] == 1 else skald.theme_dark()
	if s.picks[.Theme] == 2 {
		th.color.bg       = skald.rgb(0x10170f)
		th.color.surface  = skald.rgb(0x182217)
		th.color.elevated = skald.rgb(0x223021)
		th.color.border   = skald.rgb(0x33472f)
		th.color.primary  = skald.rgb(0x3f8f4f)
	}
	return th
}

// The theme of the canvas: the shell keeps its own sizes and stays usable.
story_theme :: proc(s: State) -> skald.Theme {
	th := base_theme(s)
	f := s.nums[.Font_Scale]
	th.font.size_xs      *= f
	th.font.size_sm      *= f
	th.font.size_md      *= f
	th.font.size_lg      *= f
	th.font.size_xl      *= f
	th.font.size_display *= f
	r := s.nums[.Radius_Scale]
	th.radius.sm *= r
	th.radius.md *= r
	th.radius.lg *= r
	th.radius.xl *= r
	return th
}

matches :: proc(s: State, index: int) -> bool {
	needle := strings.to_lower(s.strs[.Filter], context.temp_allocator)
	name   := strings.to_lower(stories[index].name, context.temp_allocator)
	return strings.contains(name, needle)
}

// A sidebar row: a group header when `story` is negative.
Row :: struct { group: string, story: int, selected: bool }

// Rows live in the frame arena: the list builds them during render.
sidebar_rows :: proc(s: State) -> (rows: []Row, reveal: int) {
	out := make([dynamic]Row, 0, len(stories) + 16, context.temp_allocator)
	group := ""
	for story, i in stories {
		if !matches(s, i) { continue }
		if story.group != group {
			group = story.group
			append(&out, Row{group, -1, false})
		}
		if i == s.reveal { reveal = len(out) }
		append(&out, Row{group, i, i == s.selected})
	}
	return out[:], reveal
}

sidebar :: proc(s: State, ctx: Ctx) -> View {
	th := ctx.theme
	rows, reveal := sidebar_rows(s)
	list: View
	if len(rows) == 0 {
		list = skald.text("No stories found", th.color.fg_muted, th.font.size_sm)
	} else {
		list = skald.flex(1, skald.virtual_list(ctx, rows, len(rows), ROW_H, {0, 0},
			proc(ctx: Ctx, rows: []Row, i: int) -> View {
				th := ctx.theme
				row := rows[i]
				if row.story < 0 {
					return skald.col(
						skald.text(row.group, th.color.fg_muted, th.font.size_xs),
						height = ROW_H, main_align = .Center, padding = th.spacing.xs)
				}
				// The list positions rows by ROW_H, so each must be exactly that tall.
				return skald.col(
					skald.button(ctx, stories[row.story].name, Story_Opened(row.story),
						bg         = th.color.primary if row.selected else th.color.surface,
						fg         = th.color.on_primary if row.selected else th.color.fg,
						width      = SIDEBAR_W - 36,
						font_size  = th.font.size_sm,
						padding    = {th.spacing.sm, 4},
						text_align = .Start),
					height = ROW_H, main_align = .Center)
			},
			proc(rows: []Row, i: int) -> u64 {
				// Headers get their own range, stories their index.
				return u64(rows[i].story) if rows[i].story >= 0 else u64(1000 + i)
			},
			id = skald.hash_id("sidebar"), reveal_row = reveal))
	}
	return skald.col(
		skald.search_field(ctx, s.strs[.Filter], prop_text(.Filter),
			proc() -> Msg { return Story_Stepped(1) },
			id = skald.hash_id("filter"), placeholder = "Filter stories", width = SIDEBAR_W - 24),
		list,
		width = SIDEBAR_W, padding = 12, spacing = 8, bg = th.color.surface, cross_align = .Stretch)
}

canvas :: proc(s: State, ctx: Ctx) -> View {
	story := stories[s.selected]
	th := ctx.theme
	header := skald.col(
		skald.text(fmt.tprintf("%s / %s", story.group, story.name), th.color.fg, th.font.size_lg),
		skald.text(story.note, th.color.fg_muted, th.font.size_sm),
		padding = 16, spacing = 4)

	shell := ctx.theme^
	ctx.theme^ = story_theme(s)
	body := skald.opacity(s.nums[.Opacity], story.view(s, ctx))
	ctx.theme^ = shell

	return skald.col(
		header,
		skald.divider(ctx),
		// The scroll clamps to the story, so it keeps one position per story.
		skald.flex(1, skald.scroll(ctx, {0, 0},
			skald.col(body, padding = 24, cross_align = .Start),
			id = skald.hash_id(fmt.tprintf("canvas-%d", s.selected)))),
		cross_align = .Stretch)
}

props :: proc(s: State, ctx: Ctx) -> View {
	th := ctx.theme
	story := stories[s.selected]
	rows := make([dynamic]View, 0, 16, context.temp_allocator)
	append(&rows,
		skald.section_header(ctx, "Globals"),
		prop_choice(ctx, s, "Theme", THEMES, .Theme),
		prop_slider(ctx, s, "Font", .Font_Scale, 0.5, 2),
		prop_slider(ctx, s, "Radius", .Radius_Scale, 0, 3),
		prop_slider(ctx, s, "Opacity", .Opacity, 0, 1),
		prop_toggle(ctx, s, "Disabled", .Disabled),
		skald.button(ctx, "Reset all", Reset{}, bg = th.color.elevated, fg = th.color.fg),
		skald.section_header(ctx, "Props"))
	if story.props != nil {
		append(&rows, story.props(s, ctx))
	} else {
		append(&rows, skald.text("This story has no props", th.color.fg_muted, th.font.size_sm))
	}
	return skald.col(
		skald.flex(1, skald.scroll(ctx, {0, 0},
			skald.col(..rows[:], padding = 16, spacing = 10, cross_align = .Stretch),
			id = skald.hash_id("props"))),
		width = PROPS_W, bg = th.color.surface, cross_align = .Stretch)
}

log_panel :: proc(s: State, ctx: Ctx) -> View {
	th := ctx.theme
	lines := make([dynamic]View, 0, len(s.log) + 1, context.temp_allocator)
	#reverse for line in s.log {
		append(&lines, skald.text(line, th.color.fg, th.font.size_sm, max_width = 2000, overflow = .Clip))
	}
	if len(s.log) == 0 {
		append(&lines, skald.text("Interact with the story to see its messages", th.color.fg_muted, th.font.size_sm))
	}
	return skald.col(
		skald.row(
			skald.text("Actions", th.color.fg_muted, th.font.size_sm),
			skald.flex(1, skald.spacer(0)),
			skald.link(ctx, "Clear", Log_Cleared{}, font_size = th.font.size_sm),
			cross_align = .Center),
		skald.flex(1, skald.scroll(ctx, {0, 0},
			skald.col(..lines[:], spacing = 4, cross_align = .Stretch),
			id = skald.hash_id("log"))),
		height = LOG_H, padding = 12, spacing = 8, cross_align = .Stretch)
}

view :: proc(s: State, ctx: Ctx) -> View {
	ctx.theme^ = base_theme(s)
	skald.shortcut(ctx, {.Down, {.Alt}}, Story_Stepped(1))
	skald.shortcut(ctx, {.Up, {.Alt}}, Story_Stepped(-1))

	// Auto ids are positional: without a scope the widgets of one story would
	// inherit the state of another.
	side := sidebar(s, ctx)
	log  := log_panel(s, ctx)
	saved := skald.widget_scope_push(ctx, u64(s.selected + 1))
	mid   := canvas(s, ctx)
	right := props(s, ctx)
	skald.widget_scope_pop(ctx, saved)

	th := ctx.theme
	return skald.col(
		skald.flex(1, skald.row(
			side,
			skald.divider(ctx, vertical = true),
			skald.flex(1, skald.col(
				skald.flex(1, mid),
				skald.divider(ctx),
				log,
				cross_align = .Stretch)),
			skald.divider(ctx, vertical = true),
			right,
			cross_align = .Stretch)),
		skald.divider(ctx),
		skald.row(
			skald.text(fmt.tprintf("Story %d of %d  ·  Alt+Up / Alt+Down: switch story",
				s.selected + 1, len(stories)), th.color.fg_muted, th.font.size_xs),
			padding = 6),
		cross_align = .Stretch)
}

main :: proc() {
	skald.run(skald.App(State, Msg){
		title  = "Skald — Storybook",
		size   = {1280, 820},
		theme  = skald.theme_dark(),
		labels = skald.labels_en(),
		init   = init,
		update = update,
		view   = view,
	})
}

// Widgets of the props panel.

prop_row :: proc(ctx: Ctx, label: string, control: View) -> View {
	th := ctx.theme
	return skald.row(
		skald.col(skald.text(label, th.color.fg_muted, th.font.size_sm), width = 84),
		control,
		spacing = 8, cross_align = .Center)
}

prop_toggle :: proc(ctx: Ctx, s: State, label: string, $K: Flag) -> View {
	return prop_row(ctx, label, skald.toggle(ctx, s.flags[K], "", prop_flag(K)))
}

prop_slider :: proc(ctx: Ctx, s: State, label: string, $K: Num, lo, hi: f32, step: f32 = 0) -> View {
	th := ctx.theme
	return prop_row(ctx, label, skald.row(
		skald.slider(ctx, s.nums[K], prop_num(K), min_value = lo, max_value = hi, step = step, width = 120),
		skald.text(fmt.tprintf("%.2f" if hi <= 10 else "%.0f", s.nums[K]), th.color.fg_muted, th.font.size_sm),
		spacing = 8, cross_align = .Center))
}

prop_choice :: proc(ctx: Ctx, s: State, label: string, options: []string, $K: Pick) -> View {
	if len(options) <= 3 {
		return prop_row(ctx, label, skald.segmented(ctx, options, s.picks[K], prop_pick(K)))
	}
	return prop_row(ctx, label, skald.radio_group(ctx, options, s.picks[K], prop_pick(K), spacing = 4))
}

prop_input :: proc(ctx: Ctx, s: State, label: string, $K: Str) -> View {
	return prop_row(ctx, label, skald.text_input(ctx, s.strs[K], prop_text(K), width = 170))
}

props_col :: proc(children: ..View) -> View {
	return skald.col(..children, spacing = 10, cross_align = .Stretch)
}
