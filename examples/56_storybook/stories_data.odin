package example_storybook

import "core:fmt"
import "gui:skald"

CHIP_LABELS := [?]string{"urgent", "wip", "design"}
TAB_LABELS  := [?]string{"Home", "Profile", "Settings", "About"}
STEPS       := []string{"Details", "Address", "Payment", "Review"}
CRUMBS      := []string{"Home", "Projects", "Skald"}
MENU_LABELS := []string{"Rename", "Duplicate", "Delete"}
TONES       := []string{"Primary", "Neutral", "Success", "Warning", "Danger"}

virtual_list_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.virtual_list(ctx, 0, int(s.nums[.Rows]), 28, {320, 320},
		proc(ctx: Ctx, _: int, i: int) -> View {
			return skald.row(label(ctx, fmt.tprintf("Row %d", i + 1)), height = 28, cross_align = .Center)
		},
		proc(_: int, i: int) -> u64 { return u64(i) })
}

virtual_list_props :: proc(s: State, ctx: Ctx) -> View {
	return prop_slider(ctx, s, "Rows", .Rows, 0, 10000, 100)
}

Table_View :: struct { selected: int, desc: bool }

table_columns := []skald.Table_Column{
	{label = "Planet", flex = 1, sortable = true},
	{label = "Order", width = 80, align = .End},
}

// Sorting flips the order, so a row maps to a planet and not to itself.
planet_at :: proc(t: Table_View, row: int) -> int {
	return len(PLANETS) - 1 - row if t.desc else row
}

table_story :: proc(s: State, ctx: Ctx) -> View {
	t := Table_View{s.picks[.Row], s.sort_desc}
	return skald.table(ctx, t, table_columns, len(PLANETS), 30, {360, 300},
		row_builder = proc(ctx: Ctx, t: Table_View, row: int) -> []View {
			i := planet_at(t, row)
			cells := make([]View, 2, context.temp_allocator)
			cells[0] = label(ctx, PLANETS[i])
			cells[1] = label(ctx, fmt.tprintf("%d", i + 1))
			return cells
		},
		row_key         = proc(t: Table_View, row: int) -> u64 { return u64(planet_at(t, row)) },
		on_row_click    = proc(row: int, _: skald.Modifiers) -> Msg { return Row_Selected(row) },
		is_selected     = proc(t: Table_View, row: int) -> bool { return t.selected == planet_at(t, row) },
		on_sort_change  = proc(_: int, asc: bool) -> Msg { return Sorted{!asc} },
		on_resize       = proc(_: int, w: f32) -> Msg { return Action(fmt.tprintf("Column width: %.0f", w)) },
		on_row_activate = proc(row: int) -> Msg { return Action(fmt.tprintf("Row activated: %d", row)) },
		sort_column = 0, sort_ascending = !s.sort_desc, hairline = s.flags[.Hairline])
}

table_props :: proc(s: State, ctx: Ctx) -> View {
	return prop_toggle(ctx, s, "Hairline", .Hairline)
}

Node :: struct { name: string, depth: int, parent: int, folder: bool }

tree_nodes := [?]Node{
	{"src", 0, -1, true},
	{"skald", 1, 0, true},
	{"examples", 1, 0, true},
	{"docs", 0, -1, true},
	{"view.odin", 2, 1, false},
	{"layout.odin", 2, 1, false},
	{"00_gallery", 2, 2, false},
	{"guide.md", 1, 3, false},
}

// Ids of the visible nodes, depth first. Only folders (the first four) open.
tree_visible :: proc(s: State) -> []int {
	walk :: proc(s: State, parent: int, out: ^[dynamic]int) {
		for n, id in tree_nodes {
			if n.parent != parent { continue }
			append(out, id)
			if n.folder && s.tree_open[id] { walk(s, id, out) }
		}
	}
	out := make([dynamic]int, context.temp_allocator)
	walk(s, -1, &out)
	return out[:]
}

// Folder id shown at a row, or -1.
tree_node_at :: proc(s: State, row: int) -> int {
	ids := tree_visible(s)
	return ids[row] if row >= 0 && row < len(ids) && tree_nodes[ids[row]].folder else -1
}

tree_story :: proc(s: State, ctx: Ctx) -> View {
	ids := tree_visible(s)
	rows := make([]skald.Tree_Row, len(ids), context.temp_allocator)
	for id, i in ids {
		n := tree_nodes[id]
		rows[i] = {
			depth = n.depth, label = n.name, expandable = n.folder,
			expanded = n.folder && s.tree_open[id], selected = s.picks[.Tree] == id,
		}
	}
	return skald.tree(ctx, rows,
		proc(i: int) -> Msg { return Tree_Toggled(i) },
		proc(i: int) -> Msg { return Tree_Selected(i) },
		width = s.nums[.Width])
}

tabs_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.col(
		skald.tabs(ctx, TAB_LABELS[:], s.picks[.Tabs], set_pick(.Tabs)),
		label(ctx, fmt.tprintf("Page: %s", TAB_LABELS[s.picks[.Tabs]])),
		spacing = 12)
}

tabs_closable_story :: proc(s: State, ctx: Ctx) -> View {
	open := make([dynamic]string, context.temp_allocator)
	for name, i in TAB_LABELS {
		if !s.closed_tabs[i] { append(&open, name) }
	}
	strip: View = label(ctx, "All tabs are closed")
	if len(open) > 0 {
		strip = skald.tabs(ctx, open[:], min(s.picks[.Tabs], len(open) - 1), set_pick(.Tabs),
			proc(i: int) -> Msg { return Tab_Closed(i) })
	}
	return skald.col(strip, skald.button(ctx, "Restore tabs", Tabs_Restored{}), spacing = 16)
}

breadcrumb_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.breadcrumb(ctx, CRUMBS,
		proc(i: int) -> Msg { return Action(fmt.tprintf("Breadcrumb: %s", CRUMBS[i])) })
}

menu_file := []skald.Menu_Item(Msg){
	{label = "New", shortcut = {.N, {.Ctrl}}, msg = Action("File / New")},
	{label = "Open", shortcut = {.O, {.Ctrl}}, msg = Action("File / Open")},
	{separator = true},
	{label = "Print (disabled)", disabled = true},
}
menu_view := []skald.Menu_Item(Msg){
	{label = "Word wrap", checked = true, msg = Action("View / Word wrap")},
	{label = "Zoom in", msg = Action("View / Zoom in")},
}
menu_entries := []skald.Menu_Entry(Msg){{label = "File", items = menu_file}, {label = "View", items = menu_view}}

menu_bar_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.menu_bar(ctx, menu_entries)
}

palette_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.col(
		skald.button(ctx, "Open palette", Flag_Set{key = .Palette, value = true}),
		skald.command_palette(ctx, s.flags[.Palette], menu_entries, close(.Palette)))
}

list_frame_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.list_frame(ctx,
		skald.row(label(ctx, "First"), padding = 10),
		skald.row(label(ctx, "Second"), padding = 10),
		skald.row(label(ctx, "Third"), padding = 10),
		width = 300, bordered = s.flags[.Bordered], divided = s.flags[.Divided])
}

list_frame_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(prop_toggle(ctx, s, "Bordered", .Bordered), prop_toggle(ctx, s, "Divided", .Divided))
}

form_row_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.col(
		skald.form_row(ctx, "Name", skald.text_input(ctx, s.strs[.Text], set_text(.Text), width = 200, disabled = s.flags[.Disabled])),
		skald.form_row(ctx, "Planet", skald.select(ctx, s.strs[.Select], PLANETS, set_text(.Select), width = 200, disabled = s.flags[.Disabled])),
		spacing = 8)
}

section_header_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.col(skald.section_header(ctx, s.strs[.Label]), width = 320, cross_align = .Stretch)
}

collapsible_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.col(
		skald.collapsible(ctx, s.strs[.Label], s.flags[.Collapsible], set_flag(.Collapsible), label(ctx, "The content")),
		width = 360, cross_align = .Stretch)
}

accordion_story :: proc(s: State, ctx: Ctx) -> View {
	sections := make([]skald.Accordion_Section, 3, context.temp_allocator)
	sections[0] = {"General", label(ctx, "Name and description")}
	sections[1] = {"Notifications", label(ctx, "Email and push")}
	sections[2] = {"Advanced", label(ctx, "Developer options")}
	return skald.col(
		skald.accordion(ctx, sections, s.picks[.Accordion], set_pick(.Accordion)),
		width = 360, cross_align = .Stretch)
}

empty_state_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.empty_state(ctx, "No projects yet", "Create the first one to get started.",
		skald.button(ctx, "New project", Action("New project"), disabled = s.flags[.Disabled]))
}

tone :: proc(s: State) -> skald.Badge_Tone { return skald.Badge_Tone(s.picks[.Tone]) }

tone_props :: proc(s: State, ctx: Ctx) -> View {
	return prop_choice(ctx, s, "Tone", TONES, .Tone)
}

badge_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.badge(ctx, "Badge", tone = tone(s))
}

chip_story :: proc(s: State, ctx: Ctx) -> View {
	chips := make([dynamic]View, context.temp_allocator)
	for name, i in CHIP_LABELS {
		if !s.chips[i] { continue }
		append(&chips, skald.chip(ctx, name, proc(v: string) -> Msg { return Chip_Closed(v) },
			id = skald.hash_id(name), tone = tone(s)))
	}
	if len(chips) == 0 { append(&chips, label(ctx, "All closed; Reset all brings them back")) }
	return skald.row(..chips[:], spacing = 8)
}

avatar_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.row(
		skald.avatar(ctx, "AL", size = s.nums[.Size]),
		skald.avatar(ctx, "JS", size = s.nums[.Size], bg = ctx.theme.color.success),
		spacing = 8)
}

kbd_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.row(skald.kbd(ctx, "Ctrl"), skald.kbd(ctx, "Shift"), skald.kbd(ctx, "P"), spacing = 4)
}

stepper_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.col(skald.stepper(ctx, STEPS, s.picks[.Stepper]), width = 420, cross_align = .Stretch)
}

stepper_props :: proc(s: State, ctx: Ctx) -> View {
	return prop_choice(ctx, s, "Current", STEPS, .Stepper)
}

alert_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.col(
		skald.alert(ctx, "Heads up", "This is an inline callout.", tone = tone(s)),
		width = 380, cross_align = .Stretch)
}

tooltip_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.tooltip(ctx, skald.button(ctx, "Hover me", Action("Hover me clicked")), s.strs[.Label])
}

dialog_story :: proc(s: State, ctx: Ctx) -> View {
	content := skald.col(label(ctx, "Any view can go here."), padding = 4)
	footer  := skald.row(
		skald.flex(1, skald.spacer(0)),
		skald.button(ctx, "Close", Flag_Set{key = .Dialog, value = false}))
	return skald.col(
		skald.button(ctx, "Open dialog", Flag_Set{key = .Dialog, value = true}),
		skald.dialog(ctx, s.flags[.Dialog], content, close(.Dialog), footer = footer, width = s.nums[.Width]))
}

confirm_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.col(
		skald.button(ctx, "Delete file", Flag_Set{key = .Confirm, value = true}),
		skald.confirm_dialog(ctx, s.flags[.Confirm], "Delete the file?", "This cannot be undone.",
			close(.Confirm), close(.Confirm), confirm_label = "Delete", danger = s.flags[.Danger]))
}

confirm_props :: proc(s: State, ctx: Ctx) -> View {
	return prop_toggle(ctx, s, "Danger", .Danger)
}

alert_dialog_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.col(
		skald.button(ctx, "Show message", Flag_Set{key = .Alert, value = true}),
		skald.alert_dialog(ctx, s.flags[.Alert], "Saved", "All changes are on disk.", close(.Alert)))
}

KINDS      := []string{"Info", "Success", "Warning", "Danger"}
ANCHORS    := []string{"Top left", "Top center", "Top right", "Bottom left", "Bottom center", "Bottom right"}
PLACEMENTS := []string{"Below", "Above"}

toast_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.col(
		skald.button(ctx, "Show toast", Flag_Set{key = .Toast, value = true}),
		skald.toast(ctx, s.flags[.Toast], "The file was saved", close(.Toast),
			kind = skald.Toast_Kind(s.picks[.Kind]), anchor = skald.Toast_Anchor(s.picks[.Anchor]),
			dismiss_after = 4))
}

toast_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(prop_choice(ctx, s, "Kind", KINDS, .Kind), prop_choice(ctx, s, "Anchor", ANCHORS, .Anchor))
}

// The anchor is where the widget was on the last frame.
anchor_of :: proc(ctx: Ctx, id: skald.Widget_ID) -> skald.Rect {
	return skald.widget_get(ctx, id, .Button).last_rect
}

overlay_story :: proc(s: State, ctx: Ctx) -> View {
	id := skald.hash_id("overlay-anchor")
	bubble := skald.col(label(ctx, "Floating"), padding = 10, bg = ctx.theme.color.elevated, radius = s.nums[.Radius])
	return skald.col(
		skald.spacer(60),
		skald.button(ctx, "Anchor", Action("Anchor clicked"), id = id),
		skald.overlay(anchor_of(ctx, id), bubble, skald.Overlay_Placement(s.picks[.Placement]), {0, 4}))
}

overlay_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(
		prop_choice(ctx, s, "Placement", PLACEMENTS, .Placement),
		prop_slider(ctx, s, "Corner", .Radius, 0, 60))
}

on_menu :: proc(i: int) -> Msg { return Action(fmt.tprintf("Menu: %s", MENU_LABELS[i])) }

menu_story :: proc(s: State, ctx: Ctx) -> View {
	if !s.flags[.Menu] {
		return skald.button(ctx, "Open menu", Flag_Set{key = .Menu, value = true})
	}
	return skald.menu(ctx, MENU_LABELS, on_menu, close(.Menu), width = s.nums[.Width])
}

area :: proc(ctx: Ctx, str: string, hot := false) -> View {
	th := ctx.theme
	return skald.col(label(ctx, str), width = 300, height = 120, main_align = .Center, cross_align = .Center,
		bg = th.color.elevated if hot else th.color.surface, radius = th.radius.md)
}

context_menu_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.context_menu(ctx, area(ctx, "Right click here"), MENU_LABELS, on_menu)
}

right_click_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.right_click_zone(ctx, area(ctx, "Right click here"), Action("Right click"))
}

drop_zone_story :: proc(s: State, ctx: Ctx) -> View {
	id := skald.hash_id("drop-zone")
	return skald.drop_zone(ctx, area(ctx, "Drop files here", skald.drag_over(ctx, id)),
		proc(files: []string) -> Msg { return Action(fmt.tprintf("Dropped %d: %s", len(files), files[0] if len(files) > 0 else "")) },
		id = id)
}

drag_story :: proc(s: State, ctx: Ctx) -> View {
	id := skald.hash_id("drop-target")
	items := make([]View, 3, context.temp_allocator)
	for &item, i in items {
		name := PLANETS[i]
		item = skald.drag_source(ctx, skald.badge(ctx, name), {kind = "planet", id = u64(i)},
			skald.badge(ctx, name, tone = .Success), id = skald.hash_id(fmt.tprintf("drag-%d", i)))
	}
	target := area(ctx, s.strs[.Dropped] if s.strs[.Dropped] != "" else "Drop a planet here",
		skald.drag_target_hot(ctx, id, "planet"))
	return skald.col(
		skald.row(..items, spacing = 8),
		skald.drop_target(ctx, target, proc(p: skald.Drag_Payload) -> Msg {
			return Str_Set{key = .Dropped, value = PLANETS[p.id]}
		}, id = id, accepts = "planet"),
		spacing = 16)
}

colors_story :: proc(s: State, ctx: Ctx) -> View {
	c := ctx.theme.color
	swatches := [?]struct { name: string, color: skald.Color }{
		{"bg", c.bg}, {"surface", c.surface}, {"elevated", c.elevated}, {"border", c.border},
		{"fg", c.fg}, {"fg_muted", c.fg_muted}, {"primary", c.primary}, {"on_primary", c.on_primary},
		{"selection", c.selection}, {"success", c.success}, {"warning", c.warning}, {"danger", c.danger},
	}
	rows := make([]View, len(swatches), context.temp_allocator)
	for sw, i in swatches {
		rows[i] = skald.row(
			// A border keeps swatches visible on the same background.
			skald.col(skald.rect({58, 22}, sw.color), padding = 1, bg = c.border),
			skald.col(label(ctx, sw.name), width = 120),
			label(ctx, hex(sw.color)),
			spacing = 12, cross_align = .Center)
	}
	return skald.col(..rows, spacing = 6)
}

sizes_story :: proc(s: State, ctx: Ctx) -> View {
	th := ctx.theme
	fonts := [?]struct { name: string, v: f32 }{
		{"size_xs", th.font.size_xs}, {"size_sm", th.font.size_sm}, {"size_md", th.font.size_md},
		{"size_lg", th.font.size_lg}, {"size_xl", th.font.size_xl}, {"size_display", th.font.size_display},
	}
	gaps := [?]struct { name: string, v: f32 }{
		{"xs", th.spacing.xs}, {"sm", th.spacing.sm}, {"md", th.spacing.md}, {"lg", th.spacing.lg}, {"xl", th.spacing.xl},
	}
	radii := [?]f32{th.radius.sm, th.radius.md, th.radius.lg, th.radius.xl}
	rows := make([dynamic]View, context.temp_allocator)
	for f in fonts { append(&rows, skald.text(fmt.tprintf("%s %.0f", f.name, f.v), th.color.fg, f.v)) }
	for g in gaps {
		append(&rows, skald.row(box(ctx, g.v * 4, 12), label(ctx, fmt.tprintf("spacing.%s %.0f", g.name, g.v)),
			spacing = 8, cross_align = .Center))
	}
	corners := make([]View, len(radii), context.temp_allocator)
	for r, i in radii { corners[i] = skald.rect({56, 56}, th.color.primary, r) }
	append(&rows, skald.row(..corners, spacing = 12))
	return skald.col(..rows[:], spacing = 8)
}
