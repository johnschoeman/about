use pulldown_cmark::{Parser, html};

pub struct BlogPost {
    pub slug: &'static str,
    pub title: &'static str,
    pub date: &'static str,
    pub tags: Vec<&'static str>,
    pub markdown: &'static str,
}

impl BlogPost {
    fn parse(slug: &'static str, raw: &'static str) -> BlogPost {
        let raw = raw
            .strip_prefix("---\n")
            .expect("missing front matter opening ---");
        let (front, markdown) = raw
            .split_once("\n---\n")
            .expect("missing front matter closing ---");

        let mut title = "";
        let mut date = "";
        let mut tags = Vec::new();

        for line in front.lines() {
            if let Some(val) = line.strip_prefix("title:") {
                title = val.trim();
            } else if let Some(val) = line.strip_prefix("date:") {
                date = val.trim();
            } else if let Some(val) = line.strip_prefix("tags:") {
                tags = val.split(',').map(|t| t.trim()).collect();
            }
        }

        BlogPost {
            slug,
            title,
            date,
            tags,
            markdown,
        }
    }

    pub fn render_html(&self) -> String {
        let parser = Parser::new(self.markdown);
        let mut output = String::new();
        html::push_html(&mut output, parser);
        output
    }
}

pub fn all_posts() -> Vec<BlogPost> {
    let mut posts = vec![
        BlogPost::parse(
            "hello-world",
            include_str!("../../../../content/blog/hello-world.md"),
        ),
        BlogPost::parse(
            "claude-sessions-waybar",
            include_str!("../../../../content/blog/claude-sessions-waybar.md"),
        ),
    ];
    posts.sort_by(|a, b| b.date.cmp(&a.date));
    posts
}

pub fn find_post(slug: &str) -> Option<BlogPost> {
    all_posts().into_iter().find(|p| p.slug == slug)
}
