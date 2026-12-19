# rattle_tui_calendar

Style a calendar with ordinary [Jiff](../../datetime/README.md) civil dates.

```rattle
#![dialect(Rust)]
use rattle_tui::prelude::*;
use rattle_tui_calendar::{CalendarEventStore, Date, Monthly};

fn main() {
    let day = Date::new(2024, 2, 29).unwrap();
    let mut events = CalendarEventStore::default();
    events.add(day, Color::Green);
    let month = Monthly::new(day, &events).show_month_header(Color::Blue);
    let mut screen = Buffer::empty(Rect::new(0, 0, month.width(), month.height()));
    month.render(screen.area, &mut screen);
    assert_eq!(screen.lines()[0].trim(), "February 2024");
    assert_eq!(screen[(13, 5)].fg, Color::Green);
}
```

Add `//lib/tui/calendar:rattle_tui_calendar`, `//lib/tui:rattle_tui` and `@rattle//library/std` to `deps`. Test with `bazelisk test //lib/tui/calendar:all`.

## Highlight a date range across two months

When dates come from a schedule, compute their style as the widget asks for each day. Here a maintenance window starts on February 28 and runs through March 1. `show_surrounding` keeps the first days of March visible and `DateStyler` applies the highlight over that muted style.

```rattle
#![dialect(Rust)]
use rattle_tui::prelude::*;
use rattle_tui_calendar::{Date, DateStyler, Monthly};

struct Maintenance {
    start: Date,
    end: Date,
}

impl DateStyler for Maintenance {
    fn get_style(&self, day: Date) -> Style {
        if self.start <= day && day <= self.end {
            Style::new().fg(Color::Yellow).bold()
        } else {
            Style::new()
        }
    }
}

fn main() {
    let window = Maintenance {
        start: Date::new(2024, 2, 28).unwrap(),
        end: Date::new(2024, 3, 1).unwrap(),
    };
    let month = Monthly::new(window.start, window)
        .show_weekdays_header(Color::Blue)
        .show_surrounding(Color::DarkGray);
    let mut screen = Buffer::empty(Rect::new(0, 0, month.width(), month.height()));
    month.render(screen.area, &mut screen);
    assert_eq!(screen.lines()[5], " 25 26 27 28 29  1  2");
    assert_eq!(screen[(17, 5)].fg, Color::Yellow);
    assert_eq!(screen[(20, 5)].fg, Color::DarkGray);
}
```

Use `month.width()` and `month.height()` when sizing a [layout](../README.md#layout-and-text). The calendar needs four to six date rows. Both headings and a surrounding `Block` contribute to the requested size.

## Caveats / Unsupported

The calendar uses Sunday-first weeks, English labels and Gregorian dates. Supply the display date in the desired time zone. A cell outside Jiff's supported range stays blank. There is no input or scheduling logic. Adapted from Ratatui under the [MIT license](../LICENSE).
