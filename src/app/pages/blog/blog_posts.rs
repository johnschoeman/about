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
        BlogPost::parse(
            "rolling-out-ai-coding-tools",
            include_str!("../../../../content/blog/rolling-out-ai-coding-tools.md"),
        ),
    ];
    posts.sort_by(|a, b| b.date.cmp(&a.date));
    posts
}

pub fn find_post(slug: &str) -> Option<BlogPost> {
    all_posts().into_iter().find(|p| p.slug == slug)
}

#[cfg(test)]
mod tests {
    use super::*;

    const RAW: &str = "---\ntitle: Hi\ndate: 2026-01-02\ntags: a, b\n---\n# Heading\n";

    #[test]
    fn parse_reads_front_matter_fields() {
        let post = BlogPost::parse("hi", RAW);
        assert_eq!(post.title, "Hi");
        assert_eq!(post.date, "2026-01-02");
        assert_eq!(post.tags, vec!["a", "b"]);
        assert_eq!(post.markdown, "# Heading\n");
    }

    #[test]
    fn render_html_converts_markdown() {
        let post = BlogPost::parse("hi", RAW);
        assert!(post.render_html().contains("<h1>Heading</h1>"));
    }

    #[test]
    #[should_panic(expected = "missing front matter opening")]
    fn parse_panics_without_front_matter() {
        BlogPost::parse("x", "no front matter");
    }

    #[test]
    fn every_blog_post_file_is_registered_in_all_posts() {
        let dir = concat!(env!("CARGO_MANIFEST_DIR"), "/content/blog");
        let slugs: Vec<&str> = all_posts().iter().map(|p| p.slug).collect();

        let unregistered: Vec<String> = std::fs::read_dir(dir)
            .expect("content/blog should be readable")
            .map(|entry| entry.expect("dir entry").path())
            .filter(|path| path.extension().is_some_and(|ext| ext == "md"))
            .filter(|path| path.file_name().is_some_and(|name| name != "README.md"))
            .filter_map(|path| path.file_stem().map(|s| s.to_string_lossy().into_owned()))
            .filter(|slug| !slugs.contains(&slug.as_str()))
            .collect();

        assert!(
            unregistered.is_empty(),
            "blog posts missing from all_posts(): {unregistered:?}"
        );
    }

    #[test]
    fn all_posts_are_sorted_newest_first_and_findable() {
        let posts = all_posts();
        assert!(posts.windows(2).all(|w| w[0].date >= w[1].date));
        assert!(find_post(posts[0].slug).is_some());
        assert!(find_post("does-not-exist").is_none());
    }
}
