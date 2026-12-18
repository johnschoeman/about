use leptos::prelude::*;
use std::time::Duration;

const ROW_COUNT: usize = 16;
const COLUMN_COUNT: usize = 16;

const TICK_DURATION: u64 = 1;

const ACTIVE_MODS: [u32; 3] = [3, 5, 11];
const GREEN_MODS: [u32; 1] = [37];
const BLUE_MODS: [u32; 1] = [73];
const PURPLE_MODS: [u32; 1] = [49];

#[derive(Clone)]
pub struct Grid {
    data: Vec<Vec<u32>>,
    rows: usize,
    cols: usize,
}

impl Grid {
    pub fn new(rows: usize, cols: usize) -> Self {
        let data = (0..rows)
            // .map(|_| (0..cols).map(|_| 0).collect())
            .map(|_| (0..cols).map(|_| 1).collect())
            // .map(|_| (0..cols).map(|_| rng.random_range(0..=100)).collect())
            // .map(|_| (0..cols).map(|_| rng.random_range(0..=5)).collect())
            // .map(|_| (0..cols).map(|_| rng.random_range(0..=1)).collect())
            .collect();

        Self { data, rows, cols }
    }

    pub fn get_cell(&self, row: usize, col: usize) -> Option<u32> {
        self.data.get(row)?.get(col).copied()
    }

    pub fn increment_cell(&mut self, row_idx: usize, col_idx: usize) {
        if let Some(cell) = self.data.get_mut(row_idx).and_then(|r| r.get_mut(col_idx)) {
            *cell += 1;
        }
    }

    pub fn get_neighbors(&self, row: usize, col: usize) -> Vec<u32> {
        let mut neighbors = Vec::new();
        let directions = [
            (-1, 0),
            (0, -1),
            (0, 1),
            (1, 0),
            (1, 1),
            (1, -1),
            (-1, 1),
            (-1, -1),
        ];

        for (dr, dc) in directions {
            let new_row = row as i32 + dr;
            let new_col = col as i32 + dc;

            if new_row >= 0
                && new_row < self.rows as i32
                && new_col >= 0
                && new_col < self.cols as i32
            {
                if let Some(value) = self.get_cell(new_row as usize, new_col as usize) {
                    neighbors.push(value);
                }
            }
        }

        neighbors
    }

    pub fn update_cellular_automaton(&mut self) {
        let mut new_data = self.data.clone();

        for row in 0..self.rows {
            for col in 0..self.cols {
                if let Some(current_value) = self.get_cell(row, col) {
                    let neighbors = self.get_neighbors(row, col);
                    let active_neighbor_count = neighbors.iter().filter(|&&n| is_active(n)).count();
                    let inactive_neighbor_count =
                        neighbors.iter().filter(|&&n| !is_active(n)).count();

                    let is_cell_active = is_active(current_value);

                    let should_increment = if is_cell_active {
                        active_neighbor_count == 2
                            || active_neighbor_count == 3
                            || active_neighbor_count == 8
                            || inactive_neighbor_count == 2
                            || inactive_neighbor_count == 4
                            || inactive_neighbor_count == 7
                            || inactive_neighbor_count == 8
                    } else {
                        inactive_neighbor_count == 1
                            || inactive_neighbor_count == 2
                            || inactive_neighbor_count == 3
                            || inactive_neighbor_count == 8
                    };

                    if should_increment {
                        new_data[row][col] = current_value + 1;
                    }
                }
            }
        }

        self.data = new_data;
    }

    pub fn into_rows(self) -> Vec<Vec<u32>> {
        self.data
    }
}

#[component]
pub fn IncrementDoodle() -> impl IntoView {
    let initial_grid = Grid::new(ROW_COUNT, COLUMN_COUNT);
    let (grid, set_grid) = signal(initial_grid);

    Effect::new(move |_| {
        set_interval(
            move || {
                set_grid.update(|current_grid| {
                    current_grid.update_cellular_automaton();
                });
            },
            Duration::from_secs(TICK_DURATION),
        );
    });

    let handle_cell_click = move |row_idx: usize, col_idx: usize| {
        move |_| {
            set_grid.update(|current_grid| {
                // current_grid.increment_row_and_column(row_idx, col_idx);
                current_grid.increment_cell(row_idx, col_idx);
            });
        }
    };

    view! {
        <div
            class=format!("w-full grid grid-cols-16 gap-0 {}", COLUMN_COUNT)
            >
            {move || {
                grid.get()
                    .into_rows()
                    .into_iter()
                    .enumerate()
                    .flat_map(|(row_idx, row)| {
                        row.into_iter()
                            .enumerate()
                            .map(move |(col_idx, cell_value)| {
                                let color_class = determine_color(cell_value);
                                view! {
                                    <div
                                        class=format!("cursor-pointer aspect-square {} ", color_class)
                                        on:click=handle_cell_click(row_idx, col_idx)
                                    >
                                    // <p class="text-center text-xs">{text}</p>
                                    </div>
                                }
                            })
                    })
                    .collect_view()
            }}
        </div>
    }
}

fn is_active(value: u32) -> bool {
    is_mod_of(value, &ACTIVE_MODS)
}

fn is_green(value: u32) -> bool {
    is_mod_of(value, &GREEN_MODS)
}

fn is_blue(value: u32) -> bool {
    is_mod_of(value, &BLUE_MODS)
}

fn is_purple(value: u32) -> bool {
    is_mod_of(value, &PURPLE_MODS)
}

fn is_mod_of(value: u32, moduli: &[u32]) -> bool {
    moduli.iter().any(|&m| value % m == 0)
}

fn determine_color(value: u32) -> &'static str {
    let white_style = "bg-white hover:bg-gray-100";
    let gray_style = "bg-gray-800 hover:brightness-150";
    let purple_style = "bg-purple-300 hover:brightness-95";
    let blue_style = "bg-blue-300 hover:brightness-95";
    let green_style = "bg-green-300 hover:brightness-95";

    if is_active(value) {
        white_style
    } else if is_green(value) {
        green_style
    } else if is_blue(value) {
        blue_style
    } else if is_purple(value) {
        purple_style
    } else {
        gray_style
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn new_grid_has_requested_size_filled_with_ones() {
        let grid = Grid::new(3, 4);
        assert_eq!(grid.get_cell(2, 3), Some(1));
        assert_eq!(grid.get_cell(3, 0), None);
        assert_eq!(grid.get_cell(0, 4), None);
    }

    #[test]
    fn increment_cell_adds_one_and_ignores_out_of_bounds() {
        let mut grid = Grid::new(2, 2);
        grid.increment_cell(1, 1);
        grid.increment_cell(5, 5);
        assert_eq!(grid.get_cell(1, 1), Some(2));
        assert_eq!(grid.get_cell(0, 0), Some(1));
    }

    #[test]
    fn corner_cell_has_three_neighbors_and_center_has_eight() {
        let grid = Grid::new(3, 3);
        assert_eq!(grid.get_neighbors(0, 0).len(), 3);
        assert_eq!(grid.get_neighbors(1, 1).len(), 8);
    }

    #[test]
    fn automaton_step_leaves_grid_dimensions_unchanged() {
        let mut grid = Grid::new(4, 4);
        grid.update_cellular_automaton();
        assert_eq!(grid.get_cell(3, 3).is_some(), true);
        assert_eq!(grid.get_cell(4, 0), None);
    }

    #[test]
    fn color_follows_modulus_rules() {
        assert_eq!(determine_color(3), "bg-white hover:bg-gray-100");
        assert_eq!(determine_color(37), "bg-green-300 hover:brightness-95");
        assert_eq!(determine_color(73), "bg-blue-300 hover:brightness-95");
        assert_eq!(determine_color(49), "bg-purple-300 hover:brightness-95");
        assert_eq!(determine_color(1), "bg-gray-800 hover:brightness-150");
    }
}
