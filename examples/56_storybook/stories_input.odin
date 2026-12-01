package example_storybook

import "core:fmt"
import "gui:skald"

PLANETS := []string{"Mercury", "Venus", "Earth", "Mars", "Jupiter", "Saturn", "Uranus", "Neptune"}
SIZES   := []string{"S", "M", "L", "XL"}

button_story :: proc(s: State, ctx: Ctx) -> View {
	th := ctx.theme
	str := s.strs[.Label]
	off := s.flags[.Disabled]
	return skald.col(
		skald.button(ctx, str, Action("Button clicked"), width = s.nums[.Width], radius = s.nums[.Radius],
			text_align = skald.Cross_Align(s.picks[.Align]), disabled = off),
		skald.row(
			skald.button(ctx, "Neutral", Action("Neutral clicked"), bg = th.color.surface, fg = th.color.fg, disabled = off),
			skald.button(ctx, "Danger", Action("Danger clicked"), bg = th.color.danger, fg = th.color.on_primary, disabled = off),
			skald.button(ctx, "Always disabled", Action(""), disabled = true),
			spacing = 8),
		spacing = 16)
}

button_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(
		prop_input(ctx, s, "Label", .Label),
		prop_choice(ctx, s, "Align", ALIGNS, .Align),
		prop_slider(ctx, s, "Width", .Width, 100, 500),
		prop_slider(ctx, s, "Corner", .Radius, 0, 60))
}

label_props :: proc(s: State, ctx: Ctx) -> View {
	return prop_input(ctx, s, "Label", .Label)
}

link_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.link(ctx, s.strs[.Label], Action("Link clicked"), disabled = s.flags[.Disabled])
}

clickable_story :: proc(s: State, ctx: Ctx) -> View {
	th := ctx.theme
	card := skald.col(label(ctx, "A card"), label(ctx, "Left or right click"),
		padding = 16, spacing = 4, bg = th.color.surface, radius = th.radius.md)
	return skald.clickable(ctx, card, Action("Card: left click"), Action("Card: right click"),
		disabled = s.flags[.Disabled])
}

text_input_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.text_input(ctx, s.strs[.Text], set_text(.Text), width = s.nums[.Width],
		placeholder = "Type here", password = s.flags[.Password], clear_button = s.flags[.Clear_Button],
		error = "This value is not allowed" if s.flags[.Invalid] else "", disabled = s.flags[.Disabled])
}

text_input_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(
		prop_toggle(ctx, s, "Password", .Password),
		prop_toggle(ctx, s, "Clear", .Clear_Button),
		prop_toggle(ctx, s, "Error", .Invalid),
		prop_slider(ctx, s, "Width", .Width, 100, 500))
}

text_area_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.text_input(ctx, s.strs[.Area], set_text(.Area), width = s.nums[.Width],
		height = s.nums[.Height], multiline = true, wrap = s.flags[.Wrap], disabled = s.flags[.Disabled])
}

text_area_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(
		prop_toggle(ctx, s, "Wrap", .Wrap),
		prop_slider(ctx, s, "Width", .Width, 100, 500),
		prop_slider(ctx, s, "Height", .Height, 60, 300))
}

search_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.search_field(ctx, s.strs[.Search], set_text(.Search),
		proc() -> Msg { return Action("Search submitted") }, width = 260, disabled = s.flags[.Disabled])
}

chat_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.chat_input(ctx, s.strs[.Chat], set_text(.Chat),
		proc(v: string) -> Msg { return Action(fmt.tprintf("Sent: %q", v)) },
		placeholder = "Message", width = 320, disabled = s.flags[.Disabled])
}

number_story :: proc(s: State, ctx: Ctx) -> View {
	step := f64(s.nums[.Step]) if s.nums[.Step] > 0 else 1
	return skald.number_input(ctx, f64(s.nums[.Number]),
		proc(v: f64) -> Msg { return Num_Set{key = .Number, value = f32(v)} },
		step = step, min_value = 0, max_value = 100, decimals = 2, disabled = s.flags[.Disabled])
}

number_props :: proc(s: State, ctx: Ctx) -> View {
	return prop_slider(ctx, s, "Step", .Step, 0, 10, 0.25)
}

checkbox_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.checkbox(ctx, s.flags[.Checkbox], s.strs[.Label], set_flag(.Checkbox), disabled = s.flags[.Disabled])
}

radio_story :: proc(s: State, ctx: Ctx) -> View {
	off := s.flags[.Disabled]
	return skald.col(
		skald.radio(ctx, s.picks[.Radio] == 0, "Small", proc() -> Msg { return Pick_Set{key = .Radio, value = 0} }, disabled = off),
		skald.radio(ctx, s.picks[.Radio] == 1, "Medium", proc() -> Msg { return Pick_Set{key = .Radio, value = 1} }, disabled = off),
		skald.radio(ctx, s.picks[.Radio] == 2, "Large", proc() -> Msg { return Pick_Set{key = .Radio, value = 2} }, disabled = off),
		spacing = 8)
}

radio_group_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.radio_group(ctx, SIZES, s.picks[.Radio_Group], set_pick(.Radio_Group),
		direction = .Row if s.flags[.Horizontal] else .Column, disabled = s.flags[.Disabled])
}

radio_group_props :: proc(s: State, ctx: Ctx) -> View {
	return prop_toggle(ctx, s, "Horizontal", .Horizontal)
}

toggle_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.toggle(ctx, s.flags[.Toggle], s.strs[.Label], set_flag(.Toggle), disabled = s.flags[.Disabled])
}

select_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.select(ctx, s.strs[.Select], PLANETS, set_text(.Select), width = s.nums[.Width], disabled = s.flags[.Disabled])
}

combobox_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.combobox(ctx, s.strs[.Combo], PLANETS, set_text(.Combo), width = s.nums[.Width],
		filter = s.flags[.Filter], free_form = s.flags[.Free_Form], disabled = s.flags[.Disabled])
}

combobox_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(
		prop_toggle(ctx, s, "Filter", .Filter),
		prop_toggle(ctx, s, "Free form", .Free_Form),
		prop_slider(ctx, s, "Width", .Width, 100, 500))
}

segmented_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.segmented(ctx, SIZES, s.picks[.Segmented], set_pick(.Segmented), disabled = s.flags[.Disabled])
}

slider_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.col(
		skald.slider(ctx, s.nums[.Slider], set_num(.Slider), step = s.nums[.Step], width = s.nums[.Width], disabled = s.flags[.Disabled]),
		label(ctx, fmt.tprintf("value = %.2f", s.nums[.Slider])),
		spacing = 8)
}

slider_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(
		prop_slider(ctx, s, "Step", .Step, 0, 0.5, 0.05),
		prop_slider(ctx, s, "Width", .Width, 100, 500))
}

progress_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.progress(ctx, s.nums[.Gauge], width = s.nums[.Width], height = s.nums[.Thickness] * 3,
		indeterminate = s.flags[.Indeterminate])
}

progress_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(
		prop_slider(ctx, s, "Value", .Gauge, 0, 1),
		prop_toggle(ctx, s, "Endless", .Indeterminate),
		prop_slider(ctx, s, "Thickness", .Thickness, 1, 12),
		prop_slider(ctx, s, "Width", .Width, 100, 500))
}

spinner_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.spinner(ctx, size = s.nums[.Size])
}

rating_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.rating(ctx, s.picks[.Rating], set_pick(.Rating), size = s.nums[.Size], disabled = s.flags[.Disabled])
}

date_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.date_picker(ctx, s.date, proc(v: skald.Date) -> Msg { return Date_Set(v) },
		width = s.nums[.Width], disabled = s.flags[.Disabled])
}

time_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.time_picker(ctx, s.time, proc(v: skald.Time) -> Msg { return Time_Set(v) },
		width = s.nums[.Width], minute_step = 5, second_step = 15 if s.flags[.Seconds] else 0,
		disabled = s.flags[.Disabled])
}

time_props :: proc(s: State, ctx: Ctx) -> View {
	return props_col(prop_toggle(ctx, s, "Seconds", .Seconds), width_props(s, ctx))
}

color_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.color_picker(ctx, s.color, proc(v: skald.Color) -> Msg { return Color_Set(v) },
		width = s.nums[.Width], disabled = s.flags[.Disabled])
}

emoji_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.row(
		skald.emoji_picker(ctx, set_text(.Emoji), disabled = s.flags[.Disabled]),
		skald.text(s.strs[.Emoji], ctx.theme.color.fg, ctx.theme.font.size_display),
		spacing = 16, cross_align = .Center)
}

cyrillic_story :: proc(s: State, ctx: Ctx) -> View {
	return skald.col(
		label(ctx, "АБВГҐДЕЄЖЗИІЇЙКЛМНОПРСТУФХЦЧШЩЬЮЯ"),
		label(ctx, "абвгґдеєжзиіїйклмнопрстуфхцчшщьюя"),
		label(ctx, "«Лапки», „лапки“ — тире, об’єкт, № 5, 100 ₴, 20 €, 36,6°…"),
		skald.button(ctx, "Зберегти", Action("Кнопка: Зберегти"), disabled = s.flags[.Disabled]),
		skald.text_input(ctx, s.strs[.Cyrillic], set_text(.Cyrillic), width = 320, disabled = s.flags[.Disabled]),
		spacing = 12)
}
